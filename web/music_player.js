globalThis.DanceMusicPlayer = class DanceMusicPlayer {
  constructor(onState, onLevels) {
    this.audio = new Audio();
    this.onState = onState;
    this.onLevels = onLevels;
    this.request = 0;
    this.audio.addEventListener('ended', () => {
      if (this.audio.ended) this.stopMeter('ended');
    });
    this.audio.addEventListener('error', () => {
      if (this.audio.error && this.url) this.stopMeter('error');
    });
  }

  connectAnalyser() {
    if (this.context) return;
    this.context = new AudioContext();
    this.analyser = this.context.createAnalyser();
    this.analyser.fftSize = 2048;
    this.analyser.smoothingTimeConstant = 0.65;
    this.analyser.minDecibels = -80;
    this.analyser.maxDecibels = -15;

    const source = this.context.createMediaElementSource(this.audio);
    source.connect(this.analyser);
    this.analyser.connect(this.context.destination);

    this.bins = new Uint8Array(this.analyser.frequencyBinCount);
    const binWidth = this.context.sampleRate / this.analyser.fftSize;
    // Low, mid and high bands in Hz.
    this.bands = [[20, 250], [250, 2000], [2000, 12000]].map(
      ([low, high]) => [
        Math.ceil(low / binWidth),
        Math.min(this.bins.length, Math.ceil(high / binWidth)),
      ],
    );
  }

  async toggle(url, autoplay = false) {
    const request = ++this.request;
    if (url === this.url && !this.audio.paused) {
      this.audio.pause();
      this.stopMeter('paused');
      return;
    }

    if (url !== this.url || this.audio.error) {
      this.url = url;
      this.audio.src = url;
    }
    this.stopMeter('loading');
    try {
      this.connectAnalyser();
      await Promise.all([this.context.resume(), this.audio.play()]);
      if (request !== this.request) return;
      this.onState('playing');
      this.timer = setInterval(() => this.updateMeter(), 40);
    } catch (error) {
      if (request !== this.request) return;
      this.audio.pause();
      this.stopMeter(autoplay && error.name === 'NotAllowedError' ? 'paused' : 'error');
    }
  }

  updateMeter() {
    this.analyser.getByteFrequencyData(this.bins);
    const levels = this.bands.map(([start, end]) => {
      let energy = 0;
      for (let bin = start; bin < end; bin++) {
        energy += (this.bins[bin] / 255) ** 2;
      }
      return end > start ? Math.sqrt(energy / (end - start)) : 0;
    });
    this.onLevels(...levels);
  }

  stopMeter(status) {
    clearInterval(this.timer);
    this.onLevels(0, 0, 0);
    this.onState(status);
  }

  dispose() {
    this.request++;
    clearInterval(this.timer);
    this.url = null;
    this.audio.pause();
    this.audio.removeAttribute('src');
    this.audio.load();
    this.context?.close();
  }
};

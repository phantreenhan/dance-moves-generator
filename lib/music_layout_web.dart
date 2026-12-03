import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _accent = Color(0xFFF5F382);
const _musicFolder = 'assets/music/';
const _silence = [0.0, 0.0, 0.0];
final _audioExtension = RegExp(
  r'\.(m4a|mp3|aac|wav|ogg|oga|opus|flac|webm|mp4)$',
  caseSensitive: false,
);

@JS('DanceMusicPlayer')
extension type _BrowserPlayer._(JSObject _) implements JSObject {
  external _BrowserPlayer(JSFunction onState, JSFunction onLevels);
  external void toggle(JSString url, JSBoolean autoplay);
  external void dispose();
}

class MusicLayout extends StatefulWidget {
  const MusicLayout({super.key, required this.body});

  final Widget body;

  @override
  State<MusicLayout> createState() => _MusicLayoutState();
}

class _MusicLayoutState extends State<MusicLayout> {
  late final Future<List<String>> _tracks;
  final _levels = ValueNotifier<List<double>>(_silence);
  _BrowserPlayer? _player;
  String? _selected;
  String _status = 'paused';
  bool _sidebarExpanded = true;

  @override
  void initState() {
    super.initState();
    _tracks = _loadTracks();
    _tracks.then<void>(
      (tracks) {
        if (!mounted || _selected != null || tracks.isEmpty) return;
        final firstTrack = tracks.firstWhere(
          (path) => _trackTitle(path) == 'Bài 1',
          orElse: () => tracks.first,
        );
        _toggle(firstTrack, autoplay: true);
      },
      onError: (Object _, StackTrace _) {
        // The sidebar displays manifest errors through its FutureBuilder.
      },
    );
  }

  String _trackTitle(String path) =>
      path.split('/').last.replaceFirst(_audioExtension, '');

  Future<List<String>> _loadTracks() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    return manifest.listAssets().where((path) {
      return path.startsWith(_musicFolder) && _audioExtension.hasMatch(path);
    }).toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  Future<void> _advanceQueue(String? finishedTrack) async {
    final tracks = await _tracks;
    if (!mounted || _status != 'ended' || _selected != finishedTrack) return;
    final index = finishedTrack == null ? -1 : tracks.indexOf(finishedTrack);
    if (index >= 0 && index + 1 < tracks.length) {
      _toggle(tracks[index + 1]);
    }
  }

  void _toggle(String path, {bool autoplay = false}) {
    final player = _player ??= _BrowserPlayer(
      ((JSString status) {
        if (!mounted) return;
        setState(() => _status = status.toDart);
        if (_status == 'ended') _advanceQueue(_selected);
      }).toJS,
      ((JSNumber low, JSNumber mid, JSNumber high) {
        if (mounted) {
          _levels.value = [
            low.toDartDouble,
            mid.toDartDouble,
            high.toDartDouble,
          ];
        }
      }).toJS,
    );
    _selected = path;
    // Flutter web writes URI-encoded asset names to the bundle. Encode those
    // names again when constructing the URL so the server opens the right file.
    final url = Uri(
      pathSegments: [
        'assets',
        ...Uri(path: path).toString().split('/'),
      ],
    );
    player.toggle(url.toString().toJS, autoplay.toJS);
  }

  @override
  void dispose() {
    _player?.dispose();
    _levels.dispose();
    super.dispose();
  }

  void _toggleSidebar() {
    setState(() => _sidebarExpanded = !_sidebarExpanded);
  }

  Widget _sidebar({required VoidCallback onClose}) {
    return Material(
      color: const Color(0xFF211D22),
      child: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.library_music_outlined, color: _accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Nhạc',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Thu gọn danh sách nhạc',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: onClose,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<String>>(
                future: _tracks,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final tracks = snapshot.data;
                  if (tracks == null || tracks.isEmpty) {
                    return Center(
                      child: Text(
                        tracks == null
                            ? 'Không tải được danh sách nhạc.'
                            : 'Chưa có bài nhạc.',
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: tracks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final track = tracks[index];
                      final title = _trackTitle(track);
                      final selected = track == _selected;
                      final playing = selected && _status == 'playing';
                      final loading = selected && _status == 'loading';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        selected: selected,
                        selectedColor: _accent,
                        onTap: () => _toggle(track),
                        leading: IconButton.filled(
                          tooltip: playing || loading
                              ? 'Tạm dừng $title'
                              : 'Phát $title',
                          onPressed: () => _toggle(track),
                          iconSize: 32,
                          style: IconButton.styleFrom(
                            fixedSize: const Size.square(52),
                            shape: const CircleBorder(),
                            backgroundColor: _accent,
                            foregroundColor: const Color(0xFF211D22),
                          ),
                          icon: Icon(
                            playing || loading
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                        ),
                        title: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: selected && _status == 'error'
                            ? const Text('Không phát được bài này.')
                            : null,
                        trailing: playing
                            ? _FrequencyBars(levels: _levels)
                            : null,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return Scaffold(
      appBar: wide
          ? null
          : AppBar(
              toolbarHeight: 48,
              actions: [
                Builder(
                  builder: (context) {
                    return IconButton(
                      tooltip: 'Mở danh sách nhạc',
                      icon: const Icon(Icons.library_music_outlined),
                      onPressed: () => Scaffold.of(context).openEndDrawer(),
                    );
                  },
                ),
              ],
            ),
      endDrawer: wide
          ? null
          : Drawer(
              child: Builder(
                builder: (context) => _sidebar(
                  onClose: () => Scaffold.of(context).closeEndDrawer(),
                ),
              ),
            ),
      body: Row(
        children: [
          if (wide)
            if (_sidebarExpanded)
              SizedBox(width: 280, child: _sidebar(onClose: _toggleSidebar))
            else
              ColoredBox(
                color: const Color(0xFF211D22),
                child: SizedBox(
                  width: 56,
                  height: double.infinity,
                  child: SafeArea(
                    minimum: const EdgeInsets.only(top: 16),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: IconButton(
                        tooltip: 'Mở rộng danh sách nhạc',
                        color: _accent,
                        icon: const Icon(Icons.library_music_outlined),
                        onPressed: _toggleSidebar,
                      ),
                    ),
                  ),
                ),
              ),
          Expanded(child: widget.body),
        ],
      ),
    );
  }
}

class _FrequencyBars extends StatelessWidget {
  const _FrequencyBars({required this.levels});

  final ValueListenable<List<double>> levels;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Đang phát',
      child: ValueListenableBuilder<List<double>>(
        valueListenable: levels,
        builder: (context, values, child) {
          return SizedBox(
            height: 24,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final value in values)
                  Container(
                    width: 4,
                    height: 3 + value * 21,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: _accent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

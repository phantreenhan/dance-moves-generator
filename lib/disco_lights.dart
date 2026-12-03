import 'package:flutter/material.dart';

class DiscoLights extends StatefulWidget {
  const DiscoLights({required this.child, super.key});

  final Widget child;

  @override
  State<DiscoLights> createState() => _DiscoLightsState();
}

class _DiscoLightsState extends State<DiscoLights>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _sweep.stop();
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: MediaQuery.disableAnimationsOf(context)
          ? null
          : _DiscoBeamPainter(_sweep),
      child: RepaintBoundary(child: widget.child),
    );
  }
}

class _DiscoBeamPainter extends CustomPainter {
  _DiscoBeamPainter(this.sweep) : super(repaint: sweep);

  final Animation<double> sweep;

  static const _colors = [
    Color(0xFFFF55AD),
    Color(0xFF38E8FF),
    Color(0xFFC28AFF),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final halfWidth = size.width * .18;
    final slant = size.width * .24;
    final margin = halfWidth + slant;

    for (var index = 0; index < _colors.length; index++) {
      final phase = (sweep.value + index / _colors.length) % 1;
      final x = phase * (size.width + margin * 2) - margin;
      final direction = index.isEven ? slant : -slant;
      final tint = _colors[index];
      final bounds = Rect.fromLTWH(
        x - halfWidth,
        0,
        halfWidth * 2,
        size.height,
      );
      final paint = Paint()
        ..shader = LinearGradient(
          colors: [
            tint.withValues(alpha: 0),
            tint.withValues(alpha: .32),
            tint.withValues(alpha: 0),
          ],
        ).createShader(bounds);
      canvas.save();
      canvas.skew(direction / size.height, 0);
      canvas.drawRect(bounds, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_DiscoBeamPainter oldDelegate) =>
      oldDelegate.sweep != sweep;
}

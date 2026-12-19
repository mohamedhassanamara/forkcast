import 'dart:math' as math;

import 'package:forkcast/core/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Animated calorie ring: consumed vs target, with the ±band marked.
class CalorieRing extends StatelessWidget {
  const CalorieRing({required this.consumed, required this.target, required this.bandLo, required this.bandHi, super.key, this.size = 190, this.child});
  final double consumed;
  final double target;
  final double bandLo;
  final double bandHi;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: consumed),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RingPainter(value: v, target: target, lo: bandLo, hi: bandHi, track: scheme.surfaceContainerHighest, color: scheme.primary),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.value, required this.target, required this.lo, required this.hi, required this.track, required this.color});
  final double value;
  final double target;
  final double lo;
  final double hi;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.085;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    const start = -math.pi / 2;
    final scale = math.max(target, 1) * 1.0;
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    // Band marker.
    final bandPaint = Paint()
      ..color = FcColors.win.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * 0.35;
    final inner = rect.deflate(stroke * 0.85);
    final a0 = start + 2 * math.pi * (lo / scale).clamp(0, 1.5);
    final a1 = start + 2 * math.pi * (hi / scale).clamp(0, 1.5);
    canvas.drawArc(inner, a0, a1 - a0, false, bandPaint);

    final frac = value / scale;
    final main = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        colors: [color.withValues(alpha: 0.7), color],
        transform: const GradientRotation(start),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, 2 * math.pi * frac.clamp(0, 1), false, main);
    if (frac > 1) {
      final over = Paint()
        ..color = FcColors.loss
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, start, 2 * math.pi * (frac - 1).clamp(0, 1), false, over);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.value != value || old.target != target || old.lo != lo || old.hi != hi || old.color != color;
}

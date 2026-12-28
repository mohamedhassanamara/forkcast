import 'package:forkcast/core/design/art/food_art.dart';
import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:material_ui/material_ui.dart';

/// Lid metals: none, bronze, silver, gold.
const jarLids = <(Color, Color)>[
  (Color(0x00000000), Color(0x00000000)),
  (Color(0xFFCF8A4C), Color(0xFF9A5B2E)),
  (Color(0xFFD9DEE8), Color(0xFF9AA2B1)),
  (Color(0xFFFFCB52), Color(0xFFDB9320)),
];

/// A nutrient as a jar. Its fill is today's share of the target, its lid the
/// Codex tier. A dashed jar with a question mark means the foods eaten did not
/// say: unknown is never drawn as empty.
class NutrientJar extends StatelessWidget {
  const NutrientJar({required this.color, required this.ratio, super.key, this.known = 1, this.tier = 0, this.width = 58, this.bg});
  final Color color;
  final double ratio;

  /// Share of the day's foods that reported this nutrient (0–1).
  final double known;
  final int tier;
  final double width;
  final Color? bg;

  /// Below this share of reporting foods the jar counts as unknown.
  static const unknownBelow = .5;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: ratio.clamp(0.0, 1.0)),
      duration: Motion.reduced(context) ? Duration.zero : Motion.pour,
      curve: Motion.emphasized,
      builder: (_, v, _) => CustomPaint(size: Size(width, width * 1.28), painter: _JarPainter(c, color, v, known, tier)),
    );
  }
}

class _JarPainter extends CustomPainter {
  _JarPainter(this.c, this.color, this.v, this.known, this.tier);
  final ForkcastColors c;
  final Color color;
  final double v;
  final double known;
  final int tier;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100);
    final body = Path()
      ..moveTo(24, 26)
      ..lineTo(76, 26)
      ..cubicTo(80, 34, 92, 36, 92, 52)
      ..lineTo(92, 108)
      ..quadraticBezierTo(92, 124, 76, 124)
      ..lineTo(24, 124)
      ..quadraticBezierTo(8, 124, 8, 108)
      ..lineTo(8, 52)
      ..cubicTo(8, 36, 20, 34, 24, 26)
      ..close();
    final unknown = known < NutrientJar.unknownBelow;
    canvas.drawPath(body, Paint()..color = unknown ? c.surface1 : c.surface2);
    if (v > 0) {
      canvas
        ..save()
        ..clipPath(body);
      final top = 120 - 84 * v;
      final liquid = Path()
        ..moveTo(0, top)
        ..quadraticBezierTo(25, top - 5, 50, top)
        ..quadraticBezierTo(75, top + 5, 100, top)
        ..lineTo(100, 130)
        ..lineTo(0, 130)
        ..close();
      canvas
        ..drawPath(liquid, Paint()..color = color.withValues(alpha: unknown ? .38 : 1))
        ..clipPath(liquid)
        ..drawRect(Rect.fromLTRB(76, top - 6, 100, 130), Paint()..color = FoodInk.ink.withValues(alpha: unknown ? .05 : .12))
        ..restore();
    }
    if (unknown) {
      final dash = Paint()
        ..color = c.textTertiary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      for (final m in body.computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 17) {
          canvas.drawPath(m.extractPath(d, d + 8), dash);
        }
      }
      canvas
        ..drawPath(Path()..moveTo(39, 68)..cubicTo(39, 52, 62, 52, 61, 67)..cubicTo(60, 77, 50, 76, 50, 88), dash..strokeWidth = 7..color = c.textPrimary)
        ..drawCircle(const Offset(50, 101), 4.4, Paint()..color = c.textPrimary);
    } else {
      canvas.drawLine(const Offset(20, 56), const Offset(20, 96), Paint()
        ..color = FoodInk.white.withValues(alpha: .38)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round);
      if (v >= .999) {
        canvas.drawPath(Path()..moveTo(34, 82)..lineTo(46, 94)..lineTo(68, 68), Paint()
          ..color = c.bg
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 9);
      }
    }
    if (tier > 0) {
      final (a, b) = jarLids[tier.clamp(0, 3)];
      canvas
        ..drawRRect(RRect.fromLTRBR(16, 6, 84, 28, const Radius.circular(8)), Paint()..color = b)
        ..drawRRect(RRect.fromLTRBR(16, 6, 84, 21, const Radius.circular(8)), Paint()..color = a);
      for (var i = 0; i < tier; i++) {
        canvas.drawCircle(Offset(50 + (i - (tier - 1) / 2) * 13, 14), 3.6, Paint()..color = b);
      }
    } else {
      canvas.drawRRect(RRect.fromLTRBR(20, 18, 80, 28, const Radius.circular(5)), Paint()..color = c.border);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_JarPainter o) => o.v != v || o.color != color || o.known != known || o.tier != tier || o.c != c;
}

import 'dart:math' as math;

import 'package:forkcast/core/design/art/food_art.dart';
import 'package:forkcast/core/design/colors.dart';
import 'package:material_ui/material_ui.dart';

/// The silver dome over the day's result. Driven by one 0–1 [t]:
/// 0–.22 rattles, .22–.45 lifts away, then steam and light settle.
class ClochePainter extends CustomPainter {
  ClochePainter({required this.t, required this.c, required this.glow, this.still = false});
  final double t;
  final ForkcastColors c;

  /// Colour of the light behind the result; null for calm results.
  final Color? glow;

  /// Reduce Motion: no rays or steam travel.
  final bool still;

  static const lift = .22;
  static const open = .45;

  double _s(double a, double b, [Curve k = Curves.linear]) => k.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas
      ..save()
      ..scale(w / 300);
    const base = Offset(150, 232);
    final up = _s(lift, open, Curves.easeInOutCubic);
    // Rays.
    final ray = glow;
    if (ray != null && up > 0) {
      final grow = _s(lift, .6, Curves.easeOutCubic);
      final spin = still ? 0.0 : t * .5;
      for (var i = 0; i < 10; i++) {
        final a = spin + i * math.pi / 5;
        final r = (i.isEven ? 168.0 : 138.0) * grow;
        canvas.drawPath(
            Path()
              ..moveTo(150, 140)
              ..lineTo(150 + r * math.cos(a - .15), 140 + r * math.sin(a - .15))
              ..arcToPoint(Offset(150 + r * math.cos(a + .15), 140 + r * math.sin(a + .15)), radius: Radius.circular(r))
              ..close(),
            Paint()..color = ray.withValues(alpha: (i.isEven ? .5 : .3) * (1 - _s(.62, 1))));
      }
    }
    // Tray.
    canvas
      ..drawOval(Rect.fromCenter(center: base + const Offset(0, 14), width: 270, height: 40), Paint()..color = c.isDark ? const Color(0xFF9AA2B1) : const Color(0xFFB4BBC8))
      ..drawOval(Rect.fromCenter(center: base + const Offset(0, 8), width: 270, height: 40), Paint()..color = const Color(0xFFE6EAF1))
      ..drawOval(Rect.fromCenter(center: base + const Offset(0, 7), width: 226, height: 28), Paint()..color = const Color(0xFFCBD1DC));
    canvas.restore();
  }

  /// Drawn over the result.
  void paintDome(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 300);
    final up = _s(lift, open, Curves.easeInOutCubic);
    if (up < 1) {
      final anticipate = _s(0, lift);
      final rattle = still ? 0.0 : math.sin(anticipate * math.pi * 9) * anticipate * .035;
      canvas
        ..save()
        ..translate(150, 236)
        ..rotate(rattle + up * .35)
        ..translate(-150 + up * 60, -236 - up * 330 + 7 * _s(lift - .06, lift) * (1 - up));
      final dome = Path()
        ..moveTo(42, 236)
        ..cubicTo(42, 120, 90, 84, 150, 84)
        ..cubicTo(210, 84, 258, 120, 258, 236)
        ..close();
      canvas
        ..drawCircle(const Offset(150, 72), 13, Paint()..color = const Color(0xFFB4BBC8))
        ..drawCircle(const Offset(147, 69), 9, Paint()..color = const Color(0xFFF7F9FC))
        ..drawPath(dome, Paint()..color = const Color(0xFFAEB6C4))
        ..save()
        ..clipPath(dome)
        ..drawPath(dome.shift(const Offset(-26, -8)), Paint()..color = const Color(0xFFD9DEE8))
        ..drawPath(
            Path()
              ..moveTo(76, 210)
              ..cubicTo(76, 150, 98, 122, 124, 112),
            Paint()
              ..color = FoodInk.white
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = 13)
        ..restore()
        ..drawRRect(RRect.fromLTRBR(34, 228, 266, 242, const Radius.circular(7)), Paint()..color = const Color(0xFFF1F4F9))
        ..restore();
    }
    // Steam rolls out as the dome leaves.
    if (!still) {
      final st = _s(lift, .95);
      if (st > 0 && st < 1) {
        for (var i = 0; i < 9; i++) {
          final side = i.isEven ? 1.0 : -1.0;
          final k = (st * 1.25 - i * .03).clamp(0.0, 1.0);
          final e = Curves.easeOutCubic.transform(k);
          final o = Offset(150 + side * (30 + i * 9 + 96 * e), 226 - 14 * e - (i % 3) * 22 * e);
          // Solid little clouds that shrink away, like cut paper.
          final r = (9 + (i % 3) * 5) * math.sin(math.pi * math.pow(k, .6)).clamp(0.0, 1.0);
          canvas.drawCircle(o, r, Paint()..color = i % 3 == 0 ? const Color(0xFFE6EAF1) : const Color(0xFFF7F3EC));
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ClochePainter old) => old.t != t || old.c != c || old.glow != glow;
}

class ClocheDome extends CustomPainter {
  ClocheDome(this.inner);
  final ClochePainter inner;
  @override
  void paint(Canvas canvas, Size size) => inner.paintDome(canvas, size);
  @override
  bool shouldRepaint(ClocheDome old) => old.inner.t != inner.t || old.inner.c != inner.c;
}

/// The closed cloche, standing on the table.
class ClocheView extends StatelessWidget {
  const ClocheView({super.key, this.size = 110});
  final double size;

  @override
  Widget build(BuildContext context) {
    final inner = ClochePainter(t: 0, c: context.fc, glow: null, still: true);
    return ExcludeSemantics(
      child: ClipRect(
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: .78,
          child: CustomPaint(size: Size.square(size), painter: inner, foregroundPainter: ClocheDome(inner)),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:forkcast/core/design/art/fig.dart';
import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:forkcast/core/design/typography.dart';
import 'package:material_ui/material_ui.dart';

enum EmptyArt { plate, scale, trophy, chart, search, fig, pot }

/// Simple custom illustration, one line, one action.
class EmptyState extends StatelessWidget {
  const EmptyState({required this.art, required this.title, super.key, this.message, this.action, this.compact = false});
  final EmptyArt art;
  final String title;
  final String? message;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final size = compact ? Space.x10 * 2 : Space.x10 * 3;
    return Padding(
      padding: Insets.hv(Space.x6, compact ? Space.x4 : Space.x8),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ExcludeSemantics(child: art == EmptyArt.fig ? FigView(mood: FigMood.curious, size: size) : SizedBox.square(dimension: size, child: CustomPaint(painter: EmptyArtPainter(art, c)))),
        Gap.v16,
        Text(title, style: FcType.headline.tint(c.textPrimary), textAlign: TextAlign.center),
        if (message != null) ...[
          Gap.v4,
          Text(message!, style: FcType.subhead.tint(c.textSecondary), textAlign: TextAlign.center),
        ],
        if (action != null) ...[Gap.v20, action!],
      ]),
    );
  }
}

/// Line illustrations on a soft disc: neutral strokes, one accent detail.
class EmptyArtPainter extends CustomPainter {
  EmptyArtPainter(this.art, this.c);
  final EmptyArt art;
  final ForkcastColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final o = Offset(s / 2, s / 2);
    canvas.drawCircle(o, s * 0.46, Paint()..color = c.surface2);
    final line = Paint()
      ..color = c.textTertiary
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.03
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final accent = Paint()
      ..color = c.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.035
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fillAccent = Paint()..color = c.accent;
    switch (art) {
      case EmptyArt.plate:
        canvas.drawCircle(o, s * 0.24, line);
        canvas.drawCircle(o, s * 0.15, line..color = c.border);
        // Fork whose tines rise like a trend (the brand mark).
        final fx = s * 0.5;
        canvas.drawLine(Offset(fx - s * 0.06, s * 0.46), Offset(fx - s * 0.06, s * 0.38), accent);
        canvas.drawLine(Offset(fx, s * 0.46), Offset(fx, s * 0.34), accent);
        canvas.drawLine(Offset(fx + s * 0.06, s * 0.46), Offset(fx + s * 0.06, s * 0.30), accent);
        canvas.drawLine(Offset(fx - s * 0.06, s * 0.46), Offset(fx + s * 0.06, s * 0.46), accent);
        canvas.drawLine(Offset(fx, s * 0.46), Offset(fx, s * 0.66), accent);
      case EmptyArt.scale:
        final r = RRect.fromRectAndRadius(Rect.fromCenter(center: o.translate(0, s * 0.04), width: s * 0.5, height: s * 0.42), Radius.circular(s * 0.1));
        canvas.drawRRect(r, line);
        canvas.drawArc(Rect.fromCircle(center: o.translate(0, -s * 0.02), radius: s * 0.1), math.pi * 1.15, math.pi * 0.7, false, line);
        canvas.drawLine(o.translate(0, -s * 0.02), o.translate(s * 0.05, -s * 0.09), accent);
      case EmptyArt.trophy:
        final cup = Path()
          ..moveTo(s * 0.36, s * 0.28)
          ..lineTo(s * 0.64, s * 0.28)
          ..quadraticBezierTo(s * 0.64, s * 0.56, s * 0.5, s * 0.58)
          ..quadraticBezierTo(s * 0.36, s * 0.56, s * 0.36, s * 0.28);
        canvas.drawPath(cup, line);
        canvas.drawLine(Offset(s * 0.5, s * 0.58), Offset(s * 0.5, s * 0.68), line);
        canvas.drawLine(Offset(s * 0.4, s * 0.7), Offset(s * 0.6, s * 0.7), line);
        _star(canvas, Offset(s * 0.5, s * 0.4), s * 0.06, fillAccent);
      case EmptyArt.chart:
        canvas.drawLine(Offset(s * 0.26, s * 0.68), Offset(s * 0.74, s * 0.68), line);
        final p = Path()
          ..moveTo(s * 0.28, s * 0.58)
          ..cubicTo(s * 0.4, s * 0.4, s * 0.5, s * 0.62, s * 0.72, s * 0.34);
        canvas.drawPath(p, accent);
        canvas.drawCircle(Offset(s * 0.72, s * 0.34), s * 0.03, fillAccent);
      case EmptyArt.search:
        canvas.drawCircle(o.translate(-s * 0.05, -s * 0.05), s * 0.15, line);
        canvas.drawLine(o.translate(s * 0.06, s * 0.06), o.translate(s * 0.17, s * 0.17), accent);
      case EmptyArt.fig:
        break; // drawn by FigView
      case EmptyArt.pot:
        final body = RRect.fromRectAndRadius(Rect.fromCenter(center: o.translate(0, s * 0.06), width: s * 0.46, height: s * 0.28), Radius.circular(s * 0.08));
        canvas.drawRRect(body, line);
        canvas.drawLine(Offset(s * 0.22, s * 0.48), Offset(s * 0.78, s * 0.48), line);
        for (final dx in [-0.08, 0.0, 0.08]) {
          final x = s * (0.5 + dx);
          final steam = Path()
            ..moveTo(x, s * 0.4)
            ..quadraticBezierTo(x - s * 0.03, s * 0.34, x, s * 0.28);
          canvas.drawPath(steam, accent);
        }
    }
  }

  static void _star(Canvas canvas, Offset o, double r, Paint p) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 2;
      final rr = i.isEven ? r : r * 0.38;
      final pt = o + Offset(math.cos(a) * rr, math.sin(a) * rr);
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(path..close(), p);
  }

  @override
  bool shouldRepaint(covariant EmptyArtPainter old) => old.art != art || old.c != c;
}

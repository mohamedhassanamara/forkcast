import 'package:forkcast/core/design/colors.dart';
import 'package:material_ui/material_ui.dart';

/// Launch screen colours: must match ios/Runner/Base.lproj/LaunchScreen.storyboard.
abstract final class LaunchColors {
  static const background = Color(0xFFEC5F30);
}

/// The Forkcast mark: a fork whose four tines step up like a rising trend.
/// Geometry mirrors tool/icon_glyph.py (1024 grid, glyph shifted up 24).
class ForkcastMarkPainter extends CustomPainter {
  const ForkcastMarkPainter({this.color = RankGradients.glyph});
  final Color color;

  static const tines = [(362.0, 500.0), (462.0, 420.0), (562.0, 340.0), (662.0, 260.0)];
  static const double tineWidth = 52;

  /// Filled head, neck and handle on the 1024 grid.
  static Path body() => Path()
    ..addRRect(RRect.fromLTRBR(336, 572, 688, 644, const Radius.circular(36)))
    ..moveTo(380, 620)
    ..lineTo(644, 620)
    ..cubicTo(620, 692, 568, 706, 548, 720)
    ..lineTo(476, 720)
    ..cubicTo(456, 706, 404, 692, 380, 620)
    ..close()
    ..addRRect(RRect.fromLTRBR(476, 680, 548, 848, const Radius.circular(36)));

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 1024)
      ..translate(0, -24);
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = tineWidth
      ..strokeCap = StrokeCap.round;
    for (final (x, top) in tines) {
      canvas.drawLine(Offset(x, top), Offset(x, 600), stroke);
    }
    canvas.drawPath(body(), fill);
  }

  @override
  bool shouldRepaint(covariant ForkcastMarkPainter old) => old.color != color;
}

/// The mark at launch-screen size (matches the storyboard image: 120 pt).
class LaunchGlyph extends StatelessWidget {
  const LaunchGlyph({super.key, this.size = 120, this.color = RankGradients.glyph});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Forkcast',
        child: SizedBox.square(dimension: size, child: CustomPaint(painter: ForkcastMarkPainter(color: color))),
      );
}

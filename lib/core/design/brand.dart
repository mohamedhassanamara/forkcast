import 'package:forkcast/core/design/colors.dart';
import 'package:material_ui/material_ui.dart';

/// Launch screen colours: must match ios/Runner/Base.lproj/LaunchScreen.storyboard.
abstract final class LaunchColors {
  static const background = Color(0xFFEC5F30);
}

/// The Forkcast mark: a fork whose three tines rise like a trend line.
/// Geometry is shared with assets/icon/icon.svg (1024 grid).
class ForkcastMarkPainter extends CustomPainter {
  const ForkcastMarkPainter({this.color = RankGradients.glyph});
  final Color color;

  /// Mark path on a 1024 × 1024 grid (stroked, round caps, width [stroke]).
  static Path path() => Path()
    ..moveTo(392, 420)
    ..lineTo(392, 540)
    ..quadraticBezierTo(392, 624, 512, 624)
    ..quadraticBezierTo(632, 624, 632, 540)
    ..lineTo(632, 268)
    ..moveTo(512, 352)
    ..lineTo(512, 624)
    ..lineTo(512, 792);

  static const double stroke = 76;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 1024;
    canvas.scale(s);
    canvas.drawPath(
      path(),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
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

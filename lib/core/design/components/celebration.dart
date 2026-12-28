import 'dart:math' as math;

import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:material_ui/material_ui.dart';

/// One burst of cut-paper leaves, seeds and strips thrown up from [origin],
/// tumbling back down. Renders nothing under Reduce Motion.
class Confetti extends StatefulWidget {
  const Confetti({super.key, this.count = 70, this.colors, this.origin = const Alignment(0, .1)});
  final Alignment origin;
  final int count;
  final List<Color>? colors;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.celebrate * 2.6);
  late final List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final r = math.Random(7);
    _pieces = [
      for (var i = 0; i < widget.count; i++)
        _Piece(
          angle: -math.pi / 2 + (r.nextDouble() - .5) * 2.1,
          speed: .55 + r.nextDouble() * .75,
          spin: (r.nextDouble() - 0.5) * 16,
          size: 7 + r.nextDouble() * 7,
          color: i,
          delay: r.nextDouble() * 0.05,
        ),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!Motion.reduced(context) && !_c.isAnimating && _c.value == 0) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return const SizedBox.shrink();
    final c = context.fc;
    final colors = widget.colors ?? [c.accent, c.win, c.carbs, c.protein, c.fat];
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => CustomPaint(size: Size.infinite, painter: _ConfettiPainter(_pieces, _c.value, colors, widget.origin)),
        ),
      ),
    );
  }
}

class _Piece {
  _Piece({required this.angle, required this.speed, required this.spin, required this.size, required this.color, required this.delay});
  final double angle;
  final double speed;
  final double spin;
  final double size;
  final int color;
  final double delay;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t, this.colors, this.origin);
  final Alignment origin;
  final List<_Piece> pieces;
  final double t;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final o = origin.alongSize(size);
    final reach = size.shortestSide;
    for (final p in pieces) {
      final lt = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (lt <= 0) continue;
      // Air slows the throw, then paper drifts down.
      final out = (1 - math.exp(-5 * lt)) * p.speed * reach * .8;
      final x = o.dx + math.cos(p.angle) * out + math.sin(lt * 7 + p.color) * 9 * lt;
      final y = o.dy + math.sin(p.angle) * out + reach * 1.15 * lt * lt;
      final fade = lt > 0.75 ? (1 - lt) / 0.25 : 1.0;
      final flip = math.cos(p.spin * lt * 1.4).abs() * .8 + .2;
      final paint = Paint()..color = colors[p.color % colors.length].withValues(alpha: fade);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(p.spin * lt * .5)
        ..scale(1, flip);
      final w = p.size;
      switch (p.color % 3) {
        case 0: // leaf
          canvas.drawPath(
            Path()
              ..moveTo(-w, 0)
              ..quadraticBezierTo(0, -w * .9, w, 0)
              ..quadraticBezierTo(0, w * .9, -w, 0),
            paint,
          );
        case 1: // seed
          canvas.drawCircle(Offset.zero, w * .42, paint);
        case _:
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w * 1.5, height: w * .55), Radius.circular(w * .2)), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}

/// Radial particle burst around a badge (rank-up). Hidden under Reduce Motion.
class ParticleBurst extends StatefulWidget {
  const ParticleBurst({required this.color, super.key, this.size = 280, this.count = 28});
  final Color color;
  final double size;
  final int count;

  @override
  State<ParticleBurst> createState() => _ParticleBurstState();
}

class _ParticleBurstState extends State<ParticleBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.celebrate * 1.4);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!Motion.reduced(context) && _c.value == 0) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return SizedBox.square(dimension: widget.size);
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => CustomPaint(size: Size.square(widget.size), painter: _BurstPainter(_c.value, widget.color, widget.count)),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t, this.color, this.count);
  final double t;
  final Color color;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero);
    final e = Motion.standard.transform(t);
    final r = math.Random(3);
    for (var i = 0; i < count; i++) {
      final a = i * 2 * math.pi / count + r.nextDouble() * 0.3;
      final dist = size.width * (0.22 + 0.28 * e * (0.7 + r.nextDouble() * 0.5));
      final p = o + Offset(math.cos(a) * dist, math.sin(a) * dist);
      final rad = (1 - e) * (2 + r.nextDouble() * 3);
      canvas.drawCircle(p, rad, Paint()..color = (i.isEven ? color : Colors.white).withValues(alpha: (1 - t).clamp(0, 1)));
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.t != t;
}

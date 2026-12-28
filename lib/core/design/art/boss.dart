import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:forkcast/core/design/art/food_art.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:material_ui/material_ui.dart';

/// Old Crust, the Plateau Boss: a flat-topped mountain of stale bread that
/// will not budge. Every hit opens cracks; when it falls, something grows.
class BossView extends StatefulWidget {
  const BossView({required this.hp, super.key, this.size = 240, this.defeated = false});

  /// 0–1.
  final double hp;
  final double size;
  final bool defeated;

  @override
  State<BossView> createState() => _BossViewState();
}

class _BossViewState extends State<BossView> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier<int>(0);
  Duration _last = Duration.zero;
  double t = 0;
  double hit = 0;
  late double hp = widget.hp;
  late double fall = widget.defeated ? 1 : 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      if (_ticker.isActive) _ticker.stop();
      hp = widget.hp;
      fall = widget.defeated ? 1 : 0;
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(BossView old) {
    super.didUpdateWidget(old);
    if (widget.hp < old.hp) hit = 1;
    if (!_ticker.isActive) {
      hp = widget.hp;
      fall = widget.defeated ? 1 : 0;
      _frame.value++;
    }
  }

  void _tick(Duration now) {
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 1 / 20);
    _last = now;
    t += dt;
    hit = math.max(0, hit - dt * 1.6);
    hp += (widget.hp - hp) * (1 - math.exp(-dt * 4));
    fall += ((widget.defeated ? 1 : 0) - fall) * (1 - math.exp(-dt * 2.6));
    _frame.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: widget.defeated ? 'Old Crust, the Plateau Boss, defeated' : 'Old Crust, the Plateau Boss, ${(widget.hp * 100).round()} percent strength',
        image: true,
        excludeSemantics: true,
        child: RepaintBoundary(child: CustomPaint(size: Size(widget.size, widget.size * .8), painter: _BossPainter(this, _frame))),
      );
}

class _BossPainter extends CustomPainter {
  _BossPainter(this.s, Listenable repaint) : super(repaint: repaint);
  final _BossViewState s;

  static Paint _f(Color c) => Paint()..color = c;
  static Paint _st(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = w;

  @override
  void paint(Canvas c, Size size) {
    c
      ..save()
      ..scale(size.width / 200);
    final t = s.t;
    final shake = s.hit * math.sin(t * 60) * 4;
    final breath = math.sin(t * 1.7) * .012 * (1 - s.fall);
    c.drawOval(Rect.fromCenter(center: const Offset(100, 149), width: 176, height: 13), _f(FoodInk.ink.withValues(alpha: .2)));
    c
      ..save()
      ..translate(100 + shake, 148)
      ..scale(1 - breath + .10 * s.fall, (1 + breath) * (1 - .52 * s.fall))
      ..translate(-100, -148);

    final body = Path()
      ..moveTo(14, 148)
      ..cubicTo(20, 112, 34, 96, 40, 58)
      ..cubicTo(42, 40, 56, 34, 70, 36)
      ..cubicTo(88, 30, 112, 32, 132, 34)
      ..cubicTo(150, 32, 160, 42, 162, 58)
      ..cubicTo(167, 96, 180, 112, 186, 148)
      ..close();
    c
      ..drawPath(body, _f(FoodInk.crustDark))
      ..save()
      ..clipPath(body)
      ..drawPath(body.shift(const Offset(-12, -5)), _f(FoodInk.crust));
    // Bread scored across the flat top.
    final top = Path()
      ..moveTo(38, 64)
      ..cubicTo(42, 38, 60, 36, 72, 38)
      ..cubicTo(100, 32, 150, 30, 162, 60)
      ..cubicTo(140, 70, 120, 58, 100, 66)
      ..cubicTo(80, 74, 58, 60, 38, 64)
      ..close();
    c.drawPath(top, _f(FoodInk.crumb));
    for (final x in const [66.0, 94.0, 122.0]) {
      c.drawLine(Offset(x, 43), Offset(x + 12, 56), _st(FoodInk.crust, 4.5));
    }
    for (final (x, y) in const [(36.0, 118.0), (52.0, 134.0), (150.0, 122.0), (166.0, 138.0), (142.0, 78.0), (60.0, 84.0)]) {
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 9, height: 5), _f(FoodInk.crustDark.withValues(alpha: .6)));
    }
    // Cracks open as strength falls.
    final damage = 1 - s.hp;
    final cracks = [
      Path()..moveTo(124, 60)..lineTo(134, 78)..lineTo(128, 92)..lineTo(142, 112),
      Path()..moveTo(46, 90)..lineTo(58, 104)..lineTo(50, 120)..lineTo(62, 140),
      Path()..moveTo(156, 84)..lineTo(148, 100)..lineTo(160, 118)..lineTo(152, 146),
      Path()..moveTo(84, 118)..lineTo(92, 130)..lineTo(86, 148),
    ];
    for (final (i, k) in cracks.indexed) {
      final open = ((damage - i * .2) / .25).clamp(0.0, 1.0);
      if (open <= 0) continue;
      for (final m in k.computeMetrics()) {
        c.drawPath(m.extractPath(0, m.length * open), _st(FoodInk.cocoaDark, 3 + open * 1.6));
      }
    }
    c.restore();

    // Face: grumpy, a little less sure of itself with every hit.
    final worry = Curves.easeIn.transform(damage.clamp(0, 1));
    if (s.fall < .6) {
      for (final (x, d) in const [(80.0, 1.0), (120.0, -1.0)]) {
        final e = Offset(x, 90);
        final blink = (t % 4.6) < .14 ? .15 : 1.0;
        c
          ..drawOval(Rect.fromCenter(center: e, width: 19, height: 18 * blink), _f(FoodInk.cream))
          ..drawCircle(e + Offset(3 * math.sin(t * .8), 2 + 2 * worry), 5 * blink, _f(FoodInk.ink))
          ..drawLine(e + Offset(-12 * d, -15 + 5 * worry), e + Offset(11 * d, -8 - 9 * worry), _st(FoodInk.cocoaDark, 6.5));
      }
      final m = Path()..moveTo(86, 116);
      s.hit > .1 ? m.quadraticBezierTo(100, 106, 114, 116) : m.quadraticBezierTo(100, 110 - 3 * worry, 114, 117);
      c.drawPath(m, _st(FoodInk.cocoaDark, 5));
      if (s.hit > .1) c.drawOval(Rect.fromCenter(center: const Offset(100, 117), width: 16, height: 12), _f(FoodInk.cocoaDark));
    } else {
      for (final x in const [80.0, 120.0]) {
        c.drawArc(Rect.fromCenter(center: Offset(x, 92), width: 18, height: 14), .2, math.pi - .4, false, _st(FoodInk.cocoaDark, 5));
      }
      c.drawPath(Path()..moveTo(90, 114)..quadraticBezierTo(100, 124, 110, 114), _st(FoodInk.cocoaDark, 5));
    }
    c.restore();

    // Crumbs fly on a hit.
    if (s.hit > 0) {
      final k = 1 - s.hit;
      for (var i = 0; i < 10; i++) {
        final a = -math.pi * (.1 + .8 * i / 9);
        final d = 30 + 60 * k;
        final o = Offset(100 + d * math.cos(a) * 1.2, 80 + d * math.sin(a) * .9 + 70 * k * k);
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(i + k * 6)
          ..drawRect(Rect.fromCenter(center: Offset.zero, width: 7.0 - i % 3, height: 5), _f((i.isEven ? FoodInk.crumb : FoodInk.crust).withValues(alpha: s.hit.clamp(0, 1))))
          ..restore();
      }
    }
    // A sprout on the fallen loaf.
    if (s.fall > .5) {
      final g = ((s.fall - .5) / .5).clamp(0.0, 1.0);
      c
        ..save()
        ..translate(100, 94)
        ..scale(g)
        ..drawLine(Offset.zero, const Offset(0, -24), _st(FoodInk.leafDark, 5));
      for (final d in const [-1.0, 1.0]) {
        c.drawPath(
            Path()
              ..moveTo(0, -20)
              ..cubicTo(d * 8, -40, d * 26, -40, d * 30, -32)
              ..cubicTo(d * 24, -18, d * 10, -16, 0, -20)
              ..close(),
            _f(d < 0 ? FoodInk.leaf : FoodInk.leafLight));
      }
      c.restore();
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_BossPainter old) => true;
}

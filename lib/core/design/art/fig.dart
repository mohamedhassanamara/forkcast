import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:forkcast/core/design/art/food_art.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:material_ui/material_ui.dart';

/// What Fig is feeling. There is deliberately no sad, sick or hungry.
enum FigMood { idle, happy, curious, sleepy, cheer, celebrate }

/// Things Fig can wear, bought in the shop.
enum FigOutfit {
  none('Just Fig'),
  toque('Chef’s hat'),
  scarf('Winter scarf'),
  shades('Sunglasses'),
  explorer('Explorer’s hat'),
  bow('Bow tie'),
  crown('Paper crown');

  const FigOutfit(this.label);
  final String label;
  static FigOutfit parse(String? s) => values.asNameMap()[s] ?? none;
}

/// Every joint of the character. Moods are target poses; the state eases
/// toward them so one mood flows into the next.
class _Pose {
  _Pose({this.lean = 0, this.squash = 0, this.eye = 1, this.lookX = 0, this.lookY = 0, this.smile = .6, this.mouth = 0, this.armL = .35, this.armR = .35, this.brow = 0, this.leaf = 0, this.hop = 0});
  double lean;
  double squash;
  double eye;
  double lookX;
  double lookY;
  double smile;
  double mouth;
  double armL;
  double armR;
  double brow;
  double leaf;
  double hop;

  // ignore: prefer_constructors_over_static_methods
  static _Pose of(FigMood m) => switch (m) {
        FigMood.idle => _Pose(),
        FigMood.happy => _Pose(smile: 1, mouth: .45, armL: .9, armR: .9, brow: .3, leaf: -.15),
        FigMood.curious => _Pose(lean: .13, lookX: .8, lookY: -.4, smile: .3, armR: 1.5, brow: .8, leaf: .4),
        FigMood.sleepy => _Pose(eye: .12, smile: .35, armL: .1, armR: .1, squash: .05, lean: -.05, leaf: .75, lookY: .5),
        FigMood.cheer => _Pose(smile: .9, mouth: .3, armL: .5, armR: 2.5, brow: .5, leaf: -.25),
        FigMood.celebrate => _Pose(smile: 1, mouth: 1, armL: 2.6, armR: 2.6, brow: .7, leaf: -.4, hop: 1),
      };

  void approach(_Pose t, double k) {
    double m(double a, double b) => a + (b - a) * k;
    lean = m(lean, t.lean);
    squash = m(squash, t.squash);
    eye = m(eye, t.eye);
    lookX = m(lookX, t.lookX);
    lookY = m(lookY, t.lookY);
    smile = m(smile, t.smile);
    mouth = m(mouth, t.mouth);
    armL = m(armL, t.armL);
    armR = m(armR, t.armR);
    brow = m(brow, t.brow);
    hop = m(hop, t.hop);
  }
}

/// Fig, the companion: breathes, blinks, looks around, and its leaf follows a
/// beat behind everything it does. Still under Reduce Motion.
class FigView extends StatefulWidget {
  const FigView({super.key, this.mood = FigMood.idle, this.outfit = FigOutfit.none, this.size = 96, this.onTap});
  final FigMood mood;
  final FigOutfit outfit;
  final double size;
  final VoidCallback? onTap;

  @override
  State<FigView> createState() => _FigViewState();
}

class _FigViewState extends State<FigView> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier<int>(0);
  final _rng = math.Random(7);
  late final _Pose _p = _Pose.of(widget.mood)..leaf = 0;
  Duration _last = Duration.zero;
  double _t = 0;
  double _leaf = 0;
  double _leafV = 0;
  double _nextBlink = 1.6;
  double _blink = 1;
  double _nextGlance = 3;
  double _glance = 0;
  // Anticipation: a short crouch before a mood change.
  double _crouch = 0;
  // Poke reaction.
  double _poke = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      if (_ticker.isActive) _ticker.stop();
      _p.approach(_Pose.of(widget.mood), 1);
      _p.hop = 0;
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(FigView old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) {
      _crouch = 1;
      if (!_ticker.isActive) {
        _p.approach(_Pose.of(widget.mood), 1);
        _p.hop = 0;
        _frame.value++;
      }
    }
  }

  void _tick(Duration now) {
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 1 / 20);
    _last = now;
    _t += dt;
    _crouch = math.max(0, _crouch - dt * 5);
    _poke = math.max(0, _poke - dt * 1.8);
    final target = _Pose.of(widget.mood);
    if (_crouch < .4) _p.approach(target, 1 - math.exp(-dt * 9));
    // The leaf is a loose spring: it overshoots and settles last.
    final pull = target.leaf + _p.lean * 1.6 + .10 * math.sin(_t * 1.3) + _poke * .8 * math.sin(_t * 22);
    _leafV += ((pull - _leaf) * 70 - _leafV * 5.5) * dt;
    _leaf += _leafV * dt;
    if (_t > _nextBlink) {
      final x = (_t - _nextBlink) / .16;
      _blink = x < 1 ? (1 - math.sin(x * math.pi)).clamp(.06, 1) : 1;
      if (x >= 1) _nextBlink = _t + (_rng.nextDouble() < .2 ? .12 : 2.2 + _rng.nextDouble() * 3.4);
    }
    if (_t > _nextGlance) {
      _glance = _glance == 0 ? (_rng.nextBool() ? .6 : -.6) : 0;
      _nextGlance = _t + (_glance == 0 ? 3 + _rng.nextDouble() * 4 : .9);
    }
    _frame.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final art = Semantics(
      label: 'Fig, your companion',
      image: true,
      excludeSemantics: true,
      child: RepaintBoundary(child: CustomPaint(size: Size.square(widget.size), painter: _FigPainter(this, widget.outfit, widget.mood, _frame))),
    );
    if (widget.onTap == null) return art;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _poke = 1;
        Haptics.light();
        widget.onTap!();
      },
      child: art,
    );
  }
}

class _FigPainter extends CustomPainter {
  _FigPainter(this.s, this.outfit, this.mood, Listenable repaint) : super(repaint: repaint);
  final _FigViewState s;
  final FigOutfit outfit;
  final FigMood mood;

  static Paint _f(Color c) => Paint()..color = c;
  static Paint _st(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = w;

  @override
  void paint(Canvas c, Size size) {
    final p = s._p;
    final t = s._t;
    c
      ..save()
      ..scale(size.width / 120);
    final breath = math.sin(t * 2 * math.pi / (Motion.breath.inMilliseconds / 1000));
    // Hop: crouch, leap, land with a squash.
    final cycle = (t * 1.5) % 1.0;
    final air = p.hop * (cycle < .62 ? math.sin(cycle / .62 * math.pi) : 0);
    final land = p.hop * (cycle >= .62 ? math.sin((cycle - .62) / .38 * math.pi) : 0);
    final sq = p.squash + .016 * breath + .10 * land - .06 * air + .12 * s._crouch + .07 * s._poke * math.sin(t * 20);

    c.drawOval(Rect.fromCenter(center: const Offset(60, 112), width: 58 - air * 20, height: 7), _f(FoodInk.ink.withValues(alpha: .20)));
    c
      ..translate(60, 110 - air * 14)
      ..rotate(p.lean)
      ..scale(1 + sq, 1 - sq);

    // Feet.
    for (final x in const [-13.0, 13.0]) {
      c.drawOval(Rect.fromCenter(center: Offset(x, -2 + air * 3), width: 15, height: 8), _f(FoodInk.figDark));
    }

    void arm(double dir, double a) {
      final shoulder = Offset(dir * 29, -34);
      final hand = shoulder + Offset(dir * math.sin(a.clamp(0, 1.57)) * 15 + dir * (a > 1.57 ? 3 : 0), math.cos(a) * 17);
      final elbow = Offset.lerp(shoulder, hand, .5)! + Offset(dir * 4, 0);
      c.drawPath(Path()..moveTo(shoulder.dx, shoulder.dy)..quadraticBezierTo(elbow.dx, elbow.dy, hand.dx, hand.dy), _st(FoodInk.figDark, 7));
    }

    final wave = mood == FigMood.cheer ? .28 * math.sin(t * 9) : 0.0;
    arm(-1, p.armL);
    arm(1, p.armR + wave);

    // Body.
    final body = Path()
      ..moveTo(0, -92)
      ..cubicTo(5, -76, 38, -66, 37, -36)
      ..cubicTo(36, -8, 18, -2, 0, -2)
      ..cubicTo(-18, -2, -36, -8, -37, -36)
      ..cubicTo(-38, -66, -5, -76, 0, -92)
      ..close();
    c
      ..drawPath(body, _f(FoodInk.figDark))
      ..save()
      ..clipPath(body)
      ..drawPath(body.shift(const Offset(-7, -4)), _f(FoodInk.fig))
      ..drawPath(Path()..moveTo(-27, -56)..quadraticBezierTo(-31, -40, -28, -26), _st(FoodInk.white.withValues(alpha: .20), 5))
      ..restore();
    // Seeded belly: the inside of a ripe fig.
    c.drawOval(Rect.fromCenter(center: const Offset(0, -17), width: 34, height: 24), _f(FoodInk.pink));
    for (final (x, y) in const [(-10.0, -18.0), (-5.0, -11.0), (3.0, -20.0), (9.0, -13.0), (1.0, -9.0), (-3.0, -24.0), (10.0, -21.0)]) {
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 2.6, height: 3.4), _f(FoodInk.cream));
    }

    // Stem and leaf.
    c.drawLine(const Offset(0, -88), const Offset(1, -98), _st(FoodInk.leafDark, 6));
    c
      ..save()
      ..translate(1, -97)
      ..rotate(.75 + s._leaf);
    final leaf = Path()
      ..moveTo(0, 0)
      ..cubicTo(-13, -8, -11, -24, 0, -30)
      ..cubicTo(11, -24, 13, -8, 0, 0)
      ..close();
    c
      ..drawPath(leaf, _f(FoodInk.leaf))
      ..drawLine(const Offset(0, -4), const Offset(0, -22), _st(FoodInk.leafDark, 2))
      ..restore();

    // Face.
    final open = (p.eye * s._blink).clamp(.05, 1.0);
    final look = Offset((p.lookX + s._glance * (1 - p.lookX.abs())) * 2.6, p.lookY * 2.4);
    for (final x in const [-12.5, 12.5]) {
      final e = Offset(x, -46);
      if (open < .25) {
        c.drawArc(Rect.fromCenter(center: e, width: 11, height: 7), .2, math.pi - .4, false, _st(FoodInk.cream, 3));
      } else {
        c
          ..drawOval(Rect.fromCenter(center: e, width: 14.5, height: 17 * open), _f(FoodInk.cream))
          ..drawOval(Rect.fromCenter(center: e + look, width: 8, height: math.min(9.5, 15 * open)), _f(FoodInk.ink))
          ..drawCircle(e + look + const Offset(-1.6, -2.2), 1.5, _f(FoodInk.white));
      }
      if (p.brow > .15) {
        final up = Offset(x, -58 - 2.4 * p.brow);
        c.drawLine(up + Offset(-4, x < 0 ? 1 : -1), up + Offset(4, x < 0 ? -1 : 1), _st(FoodInk.figDark, 2.8));
      }
    }
    for (final x in const [-23.0, 23.0]) {
      c.drawOval(Rect.fromCenter(center: Offset(x, -36), width: 9, height: 5.5), _f(FoodInk.pink.withValues(alpha: .65)));
    }
    if (p.mouth > .12) {
      final w = 11 + 4 * p.smile;
      final m = Path()
        ..moveTo(-w / 2, -38)
        ..quadraticBezierTo(0, -36, w / 2, -38)
        ..quadraticBezierTo(w / 2 - 1, -38 + 12 * p.mouth, 0, -38 + 12 * p.mouth)
        ..quadraticBezierTo(-w / 2 + 1, -38 + 12 * p.mouth, -w / 2, -38)
        ..close();
      c
        ..drawPath(m, _f(FoodInk.ink))
        ..save()
        ..clipPath(m)
        ..drawOval(Rect.fromCenter(center: Offset(0, -38 + 12 * p.mouth), width: 8, height: 6), _f(FoodInk.pinkDark))
        ..restore();
    } else {
      c.drawPath(Path()..moveTo(-5, -38)..quadraticBezierTo(0, -38 + 6 * p.smile, 5, -38), _st(FoodInk.ink, 2.6));
    }
    _wear(c);

    if (mood == FigMood.sleepy && t > 0) {
      for (var i = 0; i < 2; i++) {
        final k = ((t * .35) + i * .5) % 1.0;
        final x = 30 + k * 12;
        final y = -72 - k * 24;
        final z = 4 + k * 3;
        c.drawPath(
            Path()
              ..moveTo(x, y)
              ..lineTo(x + z, y)
              ..lineTo(x, y + z)
              ..lineTo(x + z, y + z),
            _st(FoodInk.leafLight.withValues(alpha: math.sin(k * math.pi)), 2.2));
      }
    }
    c.restore();
  }

  void _wear(Canvas c) {
    switch (outfit) {
      case FigOutfit.none:
        break;
      case FigOutfit.toque:
        // A rim in shade keeps the white hat visible on a light page.
        c
          ..drawCircle(const Offset(0, -95), 14.5, _f(FoodInk.creamShade))
          ..drawCircle(const Offset(-10, -90), 12.5, _f(FoodInk.creamShade))
          ..drawCircle(const Offset(11, -90), 12.5, _f(FoodInk.creamShade))
          ..drawRRect(RRect.fromLTRBR(-15.5, -88, 15.5, -70, const Radius.circular(5)), _f(FoodInk.creamShade))
          ..drawCircle(const Offset(0, -95), 12.5, _f(FoodInk.white))
          ..drawCircle(const Offset(-10, -90), 10.5, _f(FoodInk.cream))
          ..drawCircle(const Offset(11, -90), 10.5, _f(FoodInk.cream))
          ..drawRRect(RRect.fromLTRBR(-13.5, -88, 13.5, -72, const Radius.circular(4)), _f(FoodInk.white))
          ..drawLine(const Offset(-12, -74), const Offset(12, -74), _st(FoodInk.creamShade, 3));
      case FigOutfit.scarf:
        c
          ..drawPath(Path()..moveTo(-33, -30)..quadraticBezierTo(0, -20, 33, -30), _st(FoodInk.tomato, 9))
          ..drawLine(const Offset(18, -26), const Offset(23, -8), _st(FoodInk.tomatoDark, 9))
          ..drawLine(const Offset(-14, -26), const Offset(-13, -23), _st(FoodInk.cream, 3))
          ..drawLine(const Offset(1, -26), const Offset(1, -23), _st(FoodInk.cream, 3));
      case FigOutfit.shades:
        for (final x in const [-12.5, 12.5]) {
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, -46), width: 21, height: 15), const Radius.circular(6)), _f(FoodInk.ink));
          c.drawLine(Offset(x - 5, -43), Offset(x + 1, -50), _st(FoodInk.white.withValues(alpha: .5), 2.4));
        }
        c.drawLine(const Offset(-3, -48), const Offset(3, -48), _st(FoodInk.ink, 3));
      case FigOutfit.explorer:
        c
          ..drawPath(Path()..moveTo(-15, -74)..cubicTo(-15, -100, 15, -100, 15, -74)..close(), _f(FoodInk.crust))
          ..drawLine(const Offset(-26, -73), const Offset(26, -73), _st(FoodInk.crustDark, 6))
          ..drawLine(const Offset(-14, -79), const Offset(14, -79), _st(FoodInk.leafDark, 5));
      case FigOutfit.bow:
        c
          ..drawPath(Path()..moveTo(0, -30)..lineTo(-14, -37)..lineTo(-14, -23)..close(), _f(FoodInk.tomato))
          ..drawPath(Path()..moveTo(0, -30)..lineTo(14, -37)..lineTo(14, -23)..close(), _f(FoodInk.tomato))
          ..drawCircle(const Offset(0, -30), 4, _f(FoodInk.tomatoDark));
      case FigOutfit.crown:
        c
          ..drawPath(
              Path()
                ..moveTo(-17, -72)
                ..lineTo(-19, -92)
                ..lineTo(-9, -83)
                ..lineTo(0, -96)
                ..lineTo(9, -83)
                ..lineTo(19, -92)
                ..lineTo(17, -72)
                ..close(),
              _f(FoodInk.butter))
          ..drawLine(const Offset(-15, -74), const Offset(15, -74), _st(FoodInk.butterDark, 4));
    }
  }

  @override
  bool shouldRepaint(_FigPainter old) => true;
}

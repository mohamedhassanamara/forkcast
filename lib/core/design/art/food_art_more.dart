part of 'food_art.dart';

/// The second set: Tunisian dishes, then everyday foods. Same rules as the
/// first: flat colours, one shade to the right or below, a 100 × 100 box.
abstract final class _Ink2 {
  static const clay = Color(0xFFC4673F);
  static const clayDark = Color(0xFF984A2A);
  static const mloukhia = Color(0xFF4A6B2C);
  static const mloukhiaLight = Color(0xFF7D9A45);
  static const grain = Color(0xFFF3C766);
  static const grainDark = Color(0xFFDCA544);
  static const golden = Color(0xFFE8A94C);
  static const goldenDark = Color(0xFFC98431);
  static const olive = Color(0xFF8FA33B);
  static const oliveDark = Color(0xFF6B7E27);
  static const magenta = Color(0xFFD9447C);
  static const magentaDark = Color(0xFFB02E60);
  static const aubergine = Color(0xFF5B3A78);
  static const aubergineDark = Color(0xFF402557);
  static const wine = Color(0xFF9E2B45);
  static const wineDark = Color(0xFF7A1D33);
  static const water = Color(0xFF8CCBE6);
  static const waterDark = Color(0xFF66AFD0);
  static const lemon = Color(0xFFFFDF5A);
  static const lemonDark = Color(0xFFECC036);
  // Dark things stay lighter than the dark theme's background.
  static const iron = Color(0xFF66575A);
  static const blackOlive = Color(0xFF6A4A5C);
  static const blackOliveDark = Color(0xFF4A3140);
  static const nori = Color(0xFF47624F);
  static const noriDark = Color(0xFF32483A);
  static const amber = Color(0xFFD98A2B);
  static const amberDark = Color(0xFFB66C1A);
}

/// Runs [draw] around a new origin, turned by [angle].
void _at(Canvas c, double x, double y, double angle, void Function() draw) {
  c
    ..save()
    ..translate(x, y)
    ..rotate(angle);
  draw();
  c.restore();
}

void _plate(Canvas c, {Color color = FoodInk.cream, Color dark = FoodInk.creamShade}) => c
  ..drawOval(_o(50, 74, 90, 26), _f(dark))
  ..drawOval(_o(50, 70, 90, 26), _f(color));

void _clayBowl(Canvas c) => _bowl(c, color: _Ink2.clay, dark: _Ink2.clayDark);

void _chickpea(Canvas c, double x, double y, [double r = 5.5]) => c
  ..drawCircle(Offset(x, y), r, _f(FoodInk.crust))
  ..drawCircle(Offset(x - 1, y - 1), r - 1, _f(FoodInk.crumb));

/// Half a boiled egg, seen from above.
void _halfEgg(Canvas c, double x, double y, double angle, [double s = 1]) => _at(c, x, y, angle, () {
      c
        ..drawOval(_o(0, 0, 26 * s, 19 * s), _f(FoodInk.creamShade))
        ..drawOval(_o(-1, -1, 24 * s, 17 * s), _f(FoodInk.white))
        ..drawCircle(Offset(1 * s, 0), 5.5 * s, _f(FoodInk.butterDark));
    });

/// A thin chili from its stem at the origin, pointing right.
void _chiliPod(Canvas c, Color base, Color dark, [double s = 1]) {
  final p = Path()
    ..moveTo(0, -8 * s)
    ..cubicTo(24 * s, -14 * s, 46 * s, -6 * s, 62 * s, 14 * s)
    ..cubicTo(40 * s, 12 * s, 16 * s, 14 * s, 0, 8 * s)
    ..close();
  _shaded(c, p, base, dark, by: Offset(0, -5 * s));
  c
    ..drawOval(_o(1 * s, 0, 9 * s, 18 * s), _f(FoodInk.leafDark))
    ..drawPath(Path()..moveTo(-2 * s, 0)..quadraticBezierTo(-10 * s, -1 * s, -14 * s, -9 * s), _s(FoodInk.leafDark, 4.5 * s));
}

Path _poly(List<Offset> pts) => Path()..addPolygon(pts, true);

Path _pearShape() => Path()
  ..moveTo(50, 16)
  ..cubicTo(68, 16, 62, 40, 74, 52)
  ..cubicTo(88, 70, 76, 92, 50, 92)
  ..cubicTo(24, 92, 12, 70, 26, 52)
  ..cubicTo(38, 40, 32, 16, 50, 16)
  ..close();

Path _tumbler(double top) => Path()
  ..moveTo(26, top)
  ..lineTo(74, top)
  ..lineTo(68, 86)
  ..quadraticBezierTo(67, 91, 62, 91)
  ..lineTo(38, 91)
  ..quadraticBezierTo(33, 91, 32, 86)
  ..close();

void _paintMore(Canvas c, FoodLook look) {
  final t = look.tint;
  switch (look.art) {
    // ---- Tunisian -----------------------------------------------------------
    case FoodArt.couscous:
      _shaded(
          c,
          Path()
            ..moveTo(12, 54)
            ..cubicTo(24, 40, 34, 20, 50, 20)
            ..cubicTo(66, 20, 76, 40, 88, 54)
            ..close(),
          _Ink2.grain,
          _Ink2.grainDark,
          by: const Offset(-5, -4));
      for (final o in const [Offset(26, 47), Offset(34, 36), Offset(48, 47), Offset(72, 47), Offset(64, 30), Offset(40, 27)]) {
        c.drawCircle(o, 1.8, _f(_Ink2.goldenDark));
      }
      _at(c, 40, 34, -.9, () => _shaded(c, _rr(-15, -5, 15, 5, 5), FoodInk.carrot, FoodInk.carrotDark, by: const Offset(0, -3)));
      _at(c, 59, 33, .75, () => _shaded(c, _rr(-15, -5, 15, 5, 5), FoodInk.leaf, FoodInk.leafDark, by: const Offset(0, -3)));
      _shaded(c, _rr(41, 14, 60, 30, 5), FoodInk.steak, FoodInk.steakDark, by: const Offset(-3, -4));
      _chickpea(c, 50, 38);
      _chickpea(c, 62, 46);
      _chickpea(c, 36, 47);
      _clayBowl(c);
    case FoodArt.mloukhia:
      c.drawOval(_o(50, 50, 80, 30), _f(_Ink2.mloukhia));
      _shaded(c, _rr(34, 30, 58, 48, 7), FoodInk.steak, FoodInk.steakDark, by: const Offset(-3, -5));
      c
        ..drawOval(_o(24, 47, 11, 4), _f(_Ink2.mloukhiaLight))
        ..drawOval(_o(68, 42, 13, 4.5), _f(_Ink2.mloukhiaLight))
        ..drawOval(_o(78, 48, 6, 3), _f(_Ink2.mloukhiaLight));
      _leaf(c, const Offset(56, 34), .75, 26, 9, FoodInk.leaf, FoodInk.leafDark);
      _clayBowl(c);
    case FoodArt.lablabi:
      c.drawOval(_o(50, 50, 80, 30), _f(_Ink2.golden));
      for (final o in const [Offset(20, 48), Offset(30, 42), Offset(33, 49), Offset(43, 40), Offset(76, 46), Offset(66, 49)]) {
        _chickpea(c, o.dx, o.dy);
      }
      _halfEgg(c, 58, 38, -.2, 1.05);
      c.drawCircle(const Offset(47, 47), 5, _f(FoodInk.tomatoDark));
      _leaf(c, const Offset(70, 40), 1, 12, 5, FoodInk.leaf);
      _bowl(c);
    case FoodArt.shakshuka:
      c
        ..drawLine(const Offset(70, 30), const Offset(91, 9), _s(_Ink2.iron, 10))
        ..drawCircle(const Offset(46, 55), 41, _f(_Ink2.iron))
        ..drawCircle(const Offset(46, 54), 35, _f(FoodInk.tomatoDark))
        ..drawCircle(const Offset(44, 52), 31, _f(FoodInk.tomato));
      for (final (x, y, a) in const [(34.0, 45.0, .3), (57.0, 63.0, -.5)]) {
        _at(c, x, y, a, () {
          c
            ..drawOval(_o(0, 0, 32, 26), _f(FoodInk.white))
            ..drawCircle(const Offset(1, 0), 7.5, _f(FoodInk.butter));
        });
      }
      _leaf(c, const Offset(56, 42), .8, 15, 6, FoodInk.leaf);
      _leaf(c, const Offset(34, 72), -.9, 14, 6, FoodInk.leaf);
    case FoodArt.kafteji:
      _plate(c);
      for (final (x, y, a, base, dark) in const [
        (22.0, 63.0, .3, FoodInk.butter, FoodInk.butterDark),
        (37.0, 67.0, -.2, FoodInk.leaf, FoodInk.leafDark),
        (53.0, 69.0, .2, FoodInk.carrot, FoodInk.carrotDark),
        (69.0, 66.0, -.3, FoodInk.tomato, FoodInk.tomatoDark),
        (80.0, 59.0, .4, FoodInk.butter, FoodInk.butterDark),
        (30.0, 50.0, -.4, FoodInk.carrot, FoodInk.carrotDark),
        (46.0, 54.0, .3, FoodInk.butter, FoodInk.butterDark),
        (62.0, 53.0, .1, FoodInk.leaf, FoodInk.leafDark),
      ]) {
        _at(c, x, y, a, () => _shaded(c, _rr(-9, -8, 9, 8, 3), base, dark, by: const Offset(-3, -3)));
      }
      _shaded(
          c,
          Path()
            ..moveTo(28, 36)
            ..cubicTo(30, 18, 50, 20, 58, 22)
            ..cubicTo(76, 22, 78, 36, 68, 44)
            ..cubicTo(56, 50, 28, 52, 28, 36)
            ..close(),
          FoodInk.white,
          FoodInk.creamShade,
          by: const Offset(-2, -4));
      _shaded(c, _oval(51, 33, 19, 16), FoodInk.butter, FoodInk.butterDark, by: const Offset(-2, -3));
    case FoodArt.mechouia:
      _plate(c, color: FoodInk.bowl, dark: FoodInk.bowlDark);
      _shaded(
          c,
          Path()
            ..moveTo(16, 66)
            ..cubicTo(20, 40, 36, 34, 50, 34)
            ..cubicTo(66, 34, 82, 42, 84, 66)
            ..cubicTo(70, 78, 30, 78, 16, 66)
            ..close(),
          FoodInk.tomato,
          FoodInk.tomatoDark);
      for (final (x, y, a) in const [(28.0, 58.0, .6), (40.0, 68.0, -.3), (60.0, 66.0, .4), (74.0, 60.0, -.7), (48.0, 56.0, .1)]) {
        _at(c, x, y, a, () => c.drawRRect(_r(-6, -2.5, 6, 2.5, 2.5), _f(FoodInk.leafDark)));
      }
      _halfEgg(c, 34, 42, -.6, 1.05);
      _halfEgg(c, 67, 43, .6, 1.05);
      _shaded(c, _oval(50, 34, 15, 13), _Ink2.blackOlive, _Ink2.blackOliveDark, by: const Offset(-2, -2));
      c.drawOval(_o(47, 31, 4, 3), _f(FoodInk.white.withValues(alpha: .5)));
    case FoodArt.tajine:
      c
        ..drawPath(_poly(const [Offset(8, 44), Offset(66, 52), Offset(66, 86), Offset(8, 76)]), _f(FoodInk.butter))
        ..drawPath(_poly(const [Offset(66, 52), Offset(94, 34), Offset(94, 66), Offset(66, 86)]), _f(FoodInk.butterDark));
      _shaded(c, _poly(const [Offset(8, 44), Offset(38, 24), Offset(94, 34), Offset(66, 52)]), _Ink2.golden, FoodInk.crust, by: const Offset(-3, -4));
      for (final (x, y, col) in const [
        (19.0, 56.0, FoodInk.leafDark),
        (33.0, 68.0, FoodInk.leafDark),
        (52.0, 61.0, FoodInk.leafDark),
        (56.0, 76.0, FoodInk.tomato),
        (18.0, 69.0, FoodInk.tomato),
        (38.0, 57.0, FoodInk.steak),
        (77.0, 56.0, FoodInk.leafDark),
        (85.0, 62.0, FoodInk.tomatoDark),
      ]) {
        c.drawRRect(RRect.fromRectAndRadius(_o(x, y, 9, 7), const Radius.circular(3)), _f(col));
      }
      _leaf(c, const Offset(46, 42), 1.1, 20, 8, FoodInk.leaf, FoodInk.leafDark);
    case FoodArt.brik:
      final p = Path()
        ..moveTo(7, 70)
        ..quadraticBezierTo(4, 80, 16, 80)
        ..lineTo(82, 80)
        ..quadraticBezierTo(96, 80, 92, 68)
        ..lineTo(60, 18)
        ..quadraticBezierTo(52, 8, 43, 18)
        ..close();
      _shaded(c, p, _Ink2.golden, _Ink2.goldenDark, by: const Offset(-5, -6));
      for (final (x, y, w) in const [(46.0, 28.0, 8.0), (32.0, 46.0, 10.0), (54.0, 44.0, 7.0), (24.0, 64.0, 8.0), (42.0, 62.0, 11.0)]) {
        c.drawOval(_o(x, y, w, w * .7), _f(FoodInk.crumb.withValues(alpha: .75)));
      }
      // The yolk runs out: that is how you know it is right.
      c
        ..drawPath(
            Path()
              ..moveTo(62, 56)
              ..cubicTo(76, 50, 86, 60, 84, 70)
              ..lineTo(84, 86)
              ..cubicTo(84, 93, 75, 93, 75, 86)
              ..lineTo(75, 80)
              ..cubicTo(74, 76, 69, 76, 68, 72)
              ..cubicTo(60, 72, 56, 62, 62, 56)
              ..close(),
            _f(FoodInk.butter))
        ..drawOval(_o(71, 62, 7, 4.5), _f(FoodInk.cream));
    case FoodArt.fricasse:
      _at(c, 50, 52, -.18, () {
        _shaded(c, _rr(-43, 4, 43, 31, 14), FoodInk.crust, FoodInk.crustDark, by: const Offset(-3, -6));
        c.drawRRect(_r(-40, -2, 40, 11, 6), _f(FoodInk.leaf));
        for (final x in const [-28.0, 2.0, 30.0]) {
          c.drawOval(_o(x, -1, 24, 15), _f(FoodInk.pink));
        }
        for (final x in const [-13.0, 17.0]) {
          c
            ..drawCircle(Offset(x, -1), 9.5, _f(FoodInk.white))
            ..drawCircle(Offset(x, -1), 5, _f(FoodInk.butterDark));
        }
        c
          ..drawCircle(const Offset(-32, 2), 5, _f(FoodInk.ink))
          ..drawCircle(const Offset(34, 2), 5, _f(FoodInk.ink));
        _shaded(
            c,
            Path()
              ..moveTo(-43, -6)
              ..cubicTo(-44, -38, 44, -38, 43, -6)
              ..quadraticBezierTo(0, -14, -43, -6)
              ..close(),
            FoodInk.crust,
            FoodInk.crustDark,
            by: const Offset(-3, -5));
        c.drawPath(Path()..moveTo(-28, -20)..quadraticBezierTo(-16, -27, 0, -27), _s(FoodInk.crumb, 4.5));
      });
    case FoodArt.mlawi:
      for (final (i, base, dark) in const [(2, FoodInk.crumb, FoodInk.crust), (1, FoodInk.cream, FoodInk.creamShade), (0, FoodInk.crumb, FoodInk.crust)]) {
        final d = i * 7.0;
        final p = Path()
          ..moveTo(14, 26 + d)
          ..quadraticBezierTo(12, 16 + d, 24, 16 + d)
          ..cubicTo(70, 18 + d, 90, 38 + d, 90, 70 + d)
          ..quadraticBezierTo(90, 78 + d, 80, 77 + d)
          ..lineTo(24, 72 + d)
          ..quadraticBezierTo(16, 71 + d, 16, 63 + d)
          ..close();
        _shaded(c, p, base, dark, by: const Offset(-1, -5));
      }
      for (final (x, y, w, a) in const [(30.0, 32.0, 14.0, .3), (52.0, 36.0, 11.0, -.3), (32.0, 54.0, 11.0, .1), (54.0, 58.0, 16.0, .4), (74.0, 58.0, 10.0, .9)]) {
        _at(c, x, y, a, () => c.drawOval(_o(0, 0, w, w * .6), _f(FoodInk.crust.withValues(alpha: .75))));
      }
    case FoodArt.tabouna:
      _shaded(c, _oval(50, 54, 88, 72), _Ink2.golden, FoodInk.crustDark, by: const Offset(-4, -8));
      for (final (x, y, w) in const [(32.0, 38.0, 18.0), (64.0, 36.0, 13.0), (54.0, 62.0, 20.0), (26.0, 60.0, 11.0), (76.0, 54.0, 11.0)]) {
        c.drawOval(_o(x, y, w, w * .65), _f(FoodInk.crust));
      }
      for (final (x, y, a) in const [(46.0, 32.0, .4), (44.0, 48.0, -.6), (64.0, 48.0, .9), (36.0, 70.0, .2), (72.0, 68.0, -.4), (20.0, 48.0, 1.0), (56.0, 76.0, .1)]) {
        _at(c, x, y, a, () => c.drawOval(_o(0, 0, 6.5, 3.6), _f(FoodInk.cream)));
      }
    case FoodArt.harissa:
      _shaded(
          c,
          Path()
            ..moveTo(16, 54)
            ..cubicTo(20, 34, 34, 40, 42, 28)
            ..cubicTo(50, 18, 60, 28, 62, 36)
            ..cubicTo(76, 34, 82, 42, 84, 54)
            ..close(),
          FoodInk.tomato,
          FoodInk.tomatoDark,
          by: const Offset(-5, -4));
      c.drawPath(Path()..moveTo(32, 46)..quadraticBezierTo(42, 44, 48, 34), _s(FoodInk.tomatoLight, 4));
      _at(c, 80, 22, 2.5, () => _chiliPod(c, FoodInk.tomato, FoodInk.tomatoDark, .72));
      _clayBowl(c);
    case FoodArt.makroudh:
      for (final (x, y) in const [(43.0, 30.0), (57.0, 67.0)]) {
        _at(c, x, y, -.1, () {
          // Front side with the date paste, then the scored, syrupy top.
          c
            ..drawPath(_poly(const [Offset(-40, 0), Offset(24, 0), Offset(24, 23), Offset(-40, 23)]), _f(_Ink2.goldenDark))
            ..drawPath(_poly(const [Offset(24, 0), Offset(40, -21), Offset(40, 2), Offset(24, 23)]), _f(FoodInk.crustDark))
            ..drawRRect(_r(-34, 6, 18, 17, 4), _f(FoodInk.cocoa))
            ..drawPath(_poly(const [Offset(-40, 0), Offset(-24, -21), Offset(40, -21), Offset(24, 0)]), _f(_Ink2.golden));
          for (final x in const [-18.0, 2.0, 22.0]) {
            c.drawLine(Offset(x - 6, -4), Offset(x + 6, -17), _s(_Ink2.goldenDark, 2.6));
          }
          for (final o in const [Offset(-24, -8), Offset(-6, -13), Offset(12, -8), Offset(30, -16)]) {
            c.drawOval(Rect.fromCenter(center: o, width: 5.5, height: 3.4), _f(FoodInk.cream));
          }
        });
      }
    case FoodArt.baklawa:
      const top = [Offset(6, 44), Offset(50, 20), Offset(94, 44), Offset(50, 68)];
      for (final (d, col) in const [(24.0, FoodInk.crustDark), (18.0, FoodInk.crumb), (12.0, FoodInk.leafDark), (6.0, FoodInk.crumb)]) {
        c
          ..drawPath(_poly([top[0], top[3], top[3].translate(0, d), top[0].translate(0, d)]), _f(col))
          ..drawPath(_poly([top[3], top[2], top[2].translate(0, d), top[3].translate(0, d)]), _f(Color.lerp(col, FoodInk.crustDark, .35)!));
      }
      _shaded(c, _poly(top), _Ink2.golden, _Ink2.goldenDark, by: const Offset(-4, -3));
      for (final (x, y, r) in const [(38.0, 42.0, 5.0), (62.0, 46.0, 5.0), (50.0, 54.0, 4.0), (52.0, 32.0, 4.0)]) {
        c.drawCircle(Offset(x, y), r, _f(FoodInk.leaf));
      }
      _at(c, 50, 43, .5, () => _shaded(c, _oval(0, 0, 20, 12), FoodInk.cream, FoodInk.creamShade, by: const Offset(-1, -3)));
    case FoodArt.bambalouni:
      final ring = Path()
        ..fillType = PathFillType.evenOdd
        ..moveTo(18, 30)
        ..cubicTo(34, 6, 70, 6, 84, 28)
        ..cubicTo(98, 50, 90, 82, 62, 90)
        ..cubicTo(34, 96, 8, 82, 8, 56)
        ..cubicTo(8, 46, 12, 38, 18, 30)
        ..close()
        ..addOval(_o(49, 50, 26, 23));
      _shaded(c, ring, _Ink2.golden, _Ink2.goldenDark, by: const Offset(-4, -6));
      for (final (x, y) in const [(28.0, 34.0), (42.0, 22.0), (58.0, 25.0), (72.0, 34.0), (78.0, 52.0), (70.0, 70.0), (54.0, 76.0), (36.0, 74.0), (22.0, 62.0), (20.0, 46.0), (62.0, 17.0), (46.0, 83.0), (32.0, 24.0), (80.0, 64.0)]) {
        c.drawCircle(Offset(x, y), 2.7, _f(FoodInk.white));
      }
    case FoodArt.assida:
      c
        ..drawCircle(const Offset(50, 53), 43, _f(FoodInk.bowlDark))
        ..drawCircle(const Offset(50, 50), 43, _f(FoodInk.bowl))
        ..drawCircle(const Offset(50, 50), 36, _f(FoodInk.cocoaDark))
        ..drawCircle(const Offset(50, 50), 30, _f(FoodInk.cream));
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        c.drawCircle(Offset(50 + 23 * math.cos(a), 50 + 23 * math.sin(a)), 3.4, _f(i.isEven ? FoodInk.leaf : FoodInk.crust));
      }
      for (var i = 0; i < 6; i++) {
        _at(c, 50, 50, i * math.pi / 3, () => c.drawOval(_o(0, -10, 6, 12), _f(FoodInk.crust)));
      }
      c.drawCircle(const Offset(50, 50), 4.5, _f(FoodInk.tomato));
    case FoodArt.mintTea:
      _leaf(c, const Offset(46, 34), -.55, 30, 11, FoodInk.leafDark, FoodInk.leaf);
      _leaf(c, const Offset(54, 34), .5, 30, 11, FoodInk.leaf, FoodInk.leafDark);
      final g = Path()
        ..moveTo(24, 26)
        ..lineTo(76, 26)
        ..cubicTo(74, 50, 64, 56, 68, 84)
        ..quadraticBezierTo(68, 92, 60, 92)
        ..lineTo(40, 92)
        ..quadraticBezierTo(32, 92, 32, 84)
        ..cubicTo(36, 56, 26, 50, 24, 26)
        ..close();
      c
        ..drawPath(g, _f(FoodInk.glass.withValues(alpha: .85)))
        ..save()
        ..clipPath(g)
        ..drawRect(const Rect.fromLTRB(0, 38, 100, 87), _f(_Ink2.amber))
        ..drawRect(const Rect.fromLTRB(58, 38, 100, 87), _f(_Ink2.amberDark))
        ..restore();
      for (final (x, a) in const [(38.0, .3), (50.0, -.2), (62.0, .4)]) {
        _at(c, x, 40, a, () => c.drawOval(_o(0, 0, 9, 5), _f(FoodInk.cream)));
      }
    case FoodArt.dates:
      c.drawPath(Path()..moveTo(18, 14)..quadraticBezierTo(48, 10, 82, 24), _s(_Ink2.golden, 5));
      for (final (x, y, a, base, dark) in const [
        (28.0, 48.0, .22, FoodInk.cocoa, FoodInk.cocoaDark),
        (74.0, 54.0, -.2, FoodInk.cocoa, FoodInk.cocoaDark),
        (51.0, 57.0, 0.0, FoodInk.steak, FoodInk.steakDark),
      ]) {
        c.drawLine(Offset(x, y - 26), Offset(x + 2, 16), _s(_Ink2.golden, 3.5));
        _at(c, x, y, a, () {
          _shaded(c, _rr(-13, -27, 13, 27, 13), base, dark, by: const Offset(-5, -3));
          c
            ..drawOval(_o(0, -26, 13, 6), _f(_Ink2.golden))
            ..drawLine(const Offset(-5, -10), const Offset(-5, 8), _s(FoodInk.pink.withValues(alpha: .45), 3.4));
        });
      }
    case FoodArt.olives:
      _leaf(c, const Offset(52, 34), -1.05, 42, 10, FoodInk.leafDark, FoodInk.leaf);
      _leaf(c, const Offset(52, 34), .95, 42, 10, FoodInk.leaf, FoodInk.leafDark);
      _shaded(c, _oval(28, 58, 38, 46), _Ink2.olive, _Ink2.oliveDark, by: const Offset(-5, -4));
      _shaded(c, _oval(74, 56, 36, 44), _Ink2.blackOlive, _Ink2.blackOliveDark, by: const Offset(-5, -4));
      _shaded(c, _oval(51, 70, 38, 42), _Ink2.olive, _Ink2.oliveDark, by: const Offset(-5, -4));
      c
        ..drawCircle(const Offset(52, 64), 6, _f(FoodInk.tomato))
        ..drawOval(_o(20, 50, 6, 10), _f(FoodInk.leafLight))
        ..drawOval(_o(67, 48, 5, 9), _f(FoodInk.white.withValues(alpha: .4)));
    case FoodArt.pricklyPear:
      _at(c, 32, 52, -.35, () => _shaded(c, _oval(0, 0, 44, 70), FoodInk.leaf, FoodInk.leafDark, by: const Offset(-5, -4)));
      for (final o in const [Offset(22, 34), Offset(34, 42), Offset(20, 54), Offset(32, 64)]) {
        c.drawCircle(o, 2.2, _f(FoodInk.cream));
      }
      _at(c, 62, 56, .25, () {
        _shaded(c, _rr(-22, -32, 22, 32, 21), _Ink2.magenta, _Ink2.magentaDark, by: const Offset(-6, -4));
        c
          ..drawOval(_o(0, -29, 25, 9), _f(_Ink2.magentaDark))
          ..drawOval(_o(0, -30, 17, 5), _f(FoodInk.carrot));
        for (final o in const [Offset(-11, -14), Offset(4, -12), Offset(-5, 2), Offset(10, 4), Offset(-12, 14), Offset(3, 18)]) {
          c.drawCircle(o, 2.2, _f(FoodInk.cream));
        }
      });

    // ---- Meals --------------------------------------------------------------
    case FoodArt.stew:
      c.drawOval(_o(50, 50, 80, 32), _f(FoodInk.steakDark));
      for (final (x, y, a, base, dark) in const [
        (26.0, 44.0, .3, FoodInk.crumb, FoodInk.crust),
        (44.0, 40.0, -.2, FoodInk.steak, Color(0xFF5E2718)),
        (62.0, 41.0, .3, FoodInk.carrot, FoodInk.carrotDark),
        (76.0, 47.0, -.3, FoodInk.crumb, FoodInk.crust),
      ]) {
        _at(c, x, y, a, () => _shaded(c, _rr(-9, -8, 9, 8, 4), base, dark, by: const Offset(-3, -3)));
      }
      _leaf(c, const Offset(52, 48), .9, 15, 6, FoodInk.leaf);
      _bowl(c, color: FoodInk.tomato, dark: FoodInk.tomatoDark);
    case FoodArt.salad:
      for (final (x, a, col, vein) in const [(31.0, -.5, FoodInk.leafDark, FoodInk.leaf), (69.0, .5, FoodInk.leafDark, FoodInk.leaf), (38.0, -.2, FoodInk.leaf, FoodInk.leafDark), (62.0, .25, FoodInk.leafLight, FoodInk.leaf)]) {
        _leaf(c, Offset(x, 58), a, 44, 18, col, vein);
      }
      _shaded(c, _oval(34, 44, 19, 18), FoodInk.tomato, FoodInk.tomatoDark, by: const Offset(-3, -3));
      c
        ..drawCircle(const Offset(54, 44), 10, _f(FoodInk.leafDark))
        ..drawCircle(const Offset(54, 44), 8, _f(const Color(0xFFDDE88F)))
        ..drawArc(_o(72, 46, 15, 15), 2.6, 4, false, _s(FoodInk.fig, 3.4));
      _bowl(c, color: FoodInk.cream, dark: FoodInk.creamShade);
    case FoodArt.sandwich:
      const tri = [Offset(6, 40), Offset(74, 14), Offset(94, 44)];
      Path slab(double top, double h) => _poly([
            tri[0].translate(0, top),
            tri[2].translate(0, top),
            tri[2].translate(0, top + h),
            tri[0].translate(0, top + h),
          ]);
      c
        ..drawPath(slab(34, 9), _f(FoodInk.crumb))
        ..drawPath(slab(40, 5), _f(FoodInk.crust))
        ..drawPath(slab(27, 8), _f(FoodInk.pink))
        ..drawPath(slab(21, 7), _f(FoodInk.butter))
        ..drawPath(slab(15, 7), _f(FoodInk.tomato))
        ..drawPath(slab(9, 7), _f(FoodInk.leaf))
        ..drawPath(slab(0, 10), _f(FoodInk.crust))
        ..drawPath(_poly(tri), _f(FoodInk.crust))
        ..drawPath(_poly(const [Offset(16, 39), Offset(71, 18), Offset(87, 42)]), _f(FoodInk.crumb));
    case FoodArt.wrap:
      _at(c, 50, 50, .42, () {
        _leaf(c, const Offset(-7, -20), -.35, 26, 12, FoodInk.leaf, FoodInk.leafDark);
        _leaf(c, const Offset(9, -20), .35, 25, 12, FoodInk.leafDark, FoodInk.leaf);
        c
          ..drawCircle(const Offset(-10, -27), 9, _f(FoodInk.tomato))
          ..drawOval(_o(6, -28, 20, 15), _f(FoodInk.crustDark));
        _shaded(
            c,
            Path()
              ..moveTo(-23, -27)
              ..quadraticBezierTo(0, -17, 23, -27)
              ..lineTo(16, 38)
              ..quadraticBezierTo(0, 46, -16, 38)
              ..close(),
            FoodInk.crumb,
            FoodInk.crust,
            by: const Offset(-6, 0));
        c.drawOval(_o(-8, -8, 9, 6), _f(FoodInk.crust.withValues(alpha: .6)));
        _shaded(c, _poly(const [Offset(-20, 4), Offset(20, -6), Offset(16, 42), Offset(-16, 42)]), FoodInk.white, FoodInk.creamShade, by: const Offset(-6, 0));
        c.drawLine(const Offset(-14, 18), const Offset(10, 12), _s(FoodInk.tomato, 4));
      });
    case FoodArt.skewer:
      for (final (x, y) in const [(40.0, 40.0), (62.0, 62.0)]) {
        _at(c, x, y, -.7, () {
          c.drawLine(const Offset(-46, 0), const Offset(46, 0), _s(FoodInk.creamShade, 4));
          for (final (k, base, dark) in const [(-27.0, FoodInk.steak, FoodInk.steakDark), (-10.0, FoodInk.leaf, FoodInk.leafDark), (6.0, FoodInk.steak, FoodInk.steakDark), (23.0, FoodInk.tomato, FoodInk.tomatoDark)]) {
            _at(c, k, 0, 0, () => _shaded(c, _rr(-8, -11, 8, 11, 5), base, dark, by: const Offset(-2, -5)));
          }
        });
      }
    case FoodArt.meatballs:
      _plate(c, color: FoodInk.bowl, dark: FoodInk.bowlDark);
      c.drawOval(_o(50, 66, 70, 17), _f(FoodInk.tomato));
      for (final (x, y) in const [(50.0, 34.0), (31.0, 54.0), (69.0, 54.0)]) {
        _shaded(c, _oval(x, y, 35, 33), FoodInk.steak, FoodInk.steakDark, by: const Offset(-4, -5));
        c
          ..drawOval(_o(x - 2, y - 11, 21, 9), _f(FoodInk.tomato))
          ..drawOval(_o(x - 5, y - 12, 7, 3), _f(FoodInk.tomatoLight));
      }
      _leaf(c, const Offset(50, 24), .8, 17, 7, FoodInk.leaf);
    case FoodArt.sushi:
      for (final (x, y, fill) in const [(30.0, 34.0, FoodInk.carrot), (70.0, 40.0, FoodInk.leaf), (46.0, 68.0, FoodInk.pinkDark)]) {
        c
          ..drawRRect(_r(x - 21, y, x + 21, y + 18, 9), _f(_Ink2.noriDark))
          ..drawOval(_o(x, y, 42, 32), _f(_Ink2.nori))
          ..drawOval(_o(x, y, 34, 25), _f(FoodInk.white))
          ..drawOval(_o(x, y, 15, 11), _f(fill));
      }

    // ---- Vegetables ---------------------------------------------------------
    case FoodArt.cucumber:
      _at(c, 46, 44, -.65, () {
        _shaded(c, _rr(-44, -14, 44, 14, 14), FoodInk.leaf, FoodInk.leafDark, by: const Offset(-2, -7));
        for (final x in const [-26.0, -6.0, 14.0]) {
          c.drawLine(Offset(x, -5), Offset(x + 9, -5), _s(FoodInk.leafLight, 3.4));
        }
      });
      c
        ..drawCircle(const Offset(68, 70), 22, _f(FoodInk.leafDark))
        ..drawCircle(const Offset(68, 70), 18, _f(const Color(0xFFDDE88F)));
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        _at(c, 68 + 9 * math.cos(a), 70 + 9 * math.sin(a), a, () => c.drawOval(_o(0, 0, 6, 3), _f(FoodInk.white)));
      }
    case FoodArt.eggplant:
      final p = Path()
        ..moveTo(62, 24)
        ..cubicTo(80, 30, 80, 46, 70, 62)
        ..cubicTo(58, 86, 34, 98, 18, 84)
        ..cubicTo(2, 68, 14, 48, 34, 42)
        ..cubicTo(46, 38, 48, 26, 62, 24)
        ..close();
      _shaded(c, p, _Ink2.aubergine, _Ink2.aubergineDark, by: const Offset(-6, -5));
      c
        ..drawPath(Path()..moveTo(20, 66)..quadraticBezierTo(24, 54, 36, 51), _s(FoodInk.white.withValues(alpha: .4), 5))
        ..drawLine(const Offset(70, 26), const Offset(82, 10), _s(FoodInk.leafDark, 8));
      _leaf(c, const Offset(72, 22), -1.75, 28, 9, FoodInk.leafDark);
      _leaf(c, const Offset(72, 22), -2.5, 26, 9, FoodInk.leaf);
      _leaf(c, const Offset(72, 22), 2.95, 26, 9, FoodInk.leafDark);
    case FoodArt.garlic:
      final p = Path()
        ..moveTo(46, 10)
        ..quadraticBezierTo(52, 6, 56, 10)
        ..cubicTo(56, 32, 90, 40, 88, 66)
        ..cubicTo(86, 86, 66, 90, 50, 90)
        ..cubicTo(34, 90, 14, 86, 12, 66)
        ..cubicTo(10, 40, 46, 32, 46, 10)
        ..close();
      _shaded(c, p, FoodInk.white, FoodInk.creamShade, by: const Offset(-5, -4));
      c
        ..drawPath(Path()..moveTo(49, 34)..cubicTo(34, 48, 32, 70, 40, 87), _s(FoodInk.creamShade, 3.4))
        ..drawPath(Path()..moveTo(53, 34)..cubicTo(68, 48, 70, 70, 62, 87), _s(FoodInk.creamShade, 3.4))
        ..drawPath(Path()..moveTo(24, 58)..quadraticBezierTo(20, 68, 25, 76), _s(FoodInk.fig.withValues(alpha: .35), 3.4));
    case FoodArt.chili:
      _at(c, 22, 28, .5, () => _chiliPod(c, FoodInk.tomato, FoodInk.tomatoDark, 1.2));
      _at(c, 22, 58, .28, () => _chiliPod(c, FoodInk.leaf, FoodInk.leafDark, 1.05));

    // ---- Fruit --------------------------------------------------------------
    case FoodArt.strawberry:
      final p = Path()
        ..moveTo(50, 26)
        ..cubicTo(72, 16, 92, 30, 86, 52)
        ..cubicTo(80, 74, 62, 90, 50, 94)
        ..cubicTo(38, 90, 20, 74, 14, 52)
        ..cubicTo(8, 30, 28, 16, 50, 26)
        ..close();
      _shaded(c, p, FoodInk.tomato, FoodInk.tomatoDark);
      for (final (x, y) in const [(30.0, 44.0), (50.0, 46.0), (70.0, 44.0), (40.0, 60.0), (60.0, 60.0), (50.0, 76.0)]) {
        c.drawOval(_o(x, y, 4, 6.5), _f(FoodInk.crumb));
      }
      for (final a in const [-1.75, -.9, .9, 1.75]) {
        _leaf(c, const Offset(50, 24), a, 27, 9, a.abs() > 1 ? FoodInk.leafDark : FoodInk.leaf);
      }
      c.drawLine(const Offset(50, 24), const Offset(54, 9), _s(FoodInk.leafDark, 5));
    case FoodArt.cherries:
      c
        ..drawPath(Path()..moveTo(30, 56)..quadraticBezierTo(36, 26, 62, 12), _s(FoodInk.leafDark, 4.5))
        ..drawPath(Path()..moveTo(70, 62)..quadraticBezierTo(74, 32, 62, 12), _s(FoodInk.leafDark, 4.5));
      _leaf(c, const Offset(60, 14), -1.35, 36, 14, FoodInk.leaf, FoodInk.leafDark);
      for (final (x, y) in const [(29.0, 66.0), (70.0, 71.0)]) {
        _shaded(c, _oval(x, y, 41, 39), FoodInk.tomatoDark, _Ink2.wineDark, by: const Offset(-5, -5));
        c.drawOval(_o(x - 9, y - 8, 7, 9), _f(FoodInk.tomatoLight));
      }
    case FoodArt.pineapple:
      for (final (a, col) in const [(-.8, FoodInk.leafDark), (.8, FoodInk.leafDark), (-.4, FoodInk.leaf), (.4, FoodInk.leaf), (0.0, FoodInk.leafLight)]) {
        _leaf(c, const Offset(50, 42), a, 36, 9, col);
      }
      final p = _oval(50, 64, 52, 60);
      _shaded(c, p, FoodInk.butter, FoodInk.butterDark, by: const Offset(-6, -3));
      c
        ..save()
        ..clipPath(p);
      for (var i = -3; i < 7; i++) {
        final x = i * 14.0 + 8;
        c
          ..drawLine(Offset(x, 32), Offset(x + 40, 96), _s(FoodInk.crust, 2.6))
          ..drawLine(Offset(x + 40, 32), Offset(x, 96), _s(FoodInk.crust, 2.6));
      }
      c.restore();
    case FoodArt.kiwi:
      _shaded(c, _oval(50, 50, 84, 76), FoodInk.crust, FoodInk.crustDark, by: const Offset(-3, -4));
      c
        ..drawOval(_o(48, 48, 72, 65), _f(FoodInk.leaf))
        ..drawOval(_o(48, 48, 60, 54), _f(const Color(0xFF8CC653)))
        ..drawOval(_o(48, 48, 22, 18), _f(FoodInk.cream));
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        _at(c, 48 + 18 * math.cos(a), 48 + 16 * math.sin(a), a, () => c.drawOval(_o(0, 0, 6.5, 3.6), _f(FoodInk.ink)));
      }
    case FoodArt.pear:
      _shaded(c, _pearShape(), const Color(0xFFC9D65A), _Ink2.olive);
      c
        ..drawLine(const Offset(50, 18), const Offset(54, 6), _s(FoodInk.cocoa, 5))
        ..drawOval(_o(30, 62, 9, 16), _f(FoodInk.cream.withValues(alpha: .7)));
      _leaf(c, const Offset(54, 14), 1.25, 26, 11, FoodInk.leaf, FoodInk.leafDark);
    case FoodArt.peach:
      _leaf(c, const Offset(52, 26), 1.15, 32, 13, FoodInk.leafDark, FoodInk.leaf);
      _shaded(c, _oval(50, 57, 78, 70), const Color(0xFFFFA96B), FoodInk.pinkDark, by: const Offset(-8, -6));
      c
        ..drawPath(Path()..moveTo(50, 23)..cubicTo(36, 40, 38, 66, 48, 80), _s(FoodInk.pinkDark, 4))
        ..drawOval(_o(24, 50, 8, 14), _f(FoodInk.crumb))
        ..drawLine(const Offset(50, 25), const Offset(52, 14), _s(FoodInk.cocoa, 5));
    case FoodArt.mango:
      final p = Path()
        ..moveTo(68, 18)
        ..cubicTo(94, 28, 96, 62, 72, 80)
        ..cubicTo(50, 96, 14, 90, 10, 64)
        ..cubicTo(8, 46, 26, 42, 38, 30)
        ..cubicTo(48, 18, 58, 14, 68, 18)
        ..close();
      _shaded(c, p, FoodInk.butter, FoodInk.carrot, by: const Offset(-9, 5));
      c
        ..drawPath(Path()..moveTo(22, 64)..quadraticBezierTo(24, 54, 36, 48), _s(FoodInk.cream, 5))
        ..drawLine(const Offset(68, 19), const Offset(72, 8), _s(FoodInk.cocoa, 5));
      _leaf(c, const Offset(70, 14), -1.4, 28, 10, FoodInk.leaf, FoodInk.leafDark);
    case FoodArt.lemon:
      _at(c, 50, 54, -.4, () {
        final p = Path()
          ..moveTo(-46, 0)
          ..cubicTo(-38, -4, -34, -30, 0, -30)
          ..cubicTo(34, -30, 38, -4, 46, 0)
          ..cubicTo(38, 4, 34, 30, 0, 30)
          ..cubicTo(-34, 30, -38, 4, -46, 0)
          ..close();
        _shaded(c, p, _Ink2.lemon, _Ink2.lemonDark, by: const Offset(-3, -8));
        c.drawPath(Path()..moveTo(-24, -8)..quadraticBezierTo(-18, -19, -4, -20), _s(FoodInk.cream, 5));
      });
      _leaf(c, const Offset(86, 34), -.75, 28, 11, FoodInk.leaf, FoodInk.leafDark);
    case FoodArt.pomegranate:
      c.drawPath(_poly(const [Offset(38, 24), Offset(34, 6), Offset(44, 13), Offset(50, 4), Offset(56, 13), Offset(66, 6), Offset(62, 24)]), _f(FoodInk.tomatoDark));
      _shaded(c, _oval(50, 57, 80, 74), FoodInk.tomato, _Ink2.wine);
      c.drawOval(_o(54, 60, 46, 44), _f(FoodInk.cream));
      for (final (x, y) in const [(44.0, 48.0), (56.0, 46.0), (67.0, 53.0), (40.0, 60.0), (52.0, 59.0), (64.0, 65.0), (46.0, 71.0), (57.0, 73.0)]) {
        _shaded(c, _oval(x, y, 10, 11), _Ink2.magenta, _Ink2.wine, by: const Offset(-2, -2));
      }

    // ---- Sweets, snacks and jars --------------------------------------------
    case FoodArt.pancakes:
      c
        ..drawOval(_o(50, 82, 92, 20), _f(FoodInk.bowlDark))
        ..drawOval(_o(50, 79, 92, 20), _f(FoodInk.bowl));
      for (final y in const [70.0, 57.0, 44.0]) {
        c
          ..drawRRect(_r(14, y - 6, 86, y + 10, 8), _f(FoodInk.crust))
          ..drawOval(_o(50, y - 4, 72, 22), _f(FoodInk.crumb));
      }
      c
        ..drawOval(_o(50, 39, 58, 17), _f(_Ink2.amber))
        ..drawRRect(_r(27, 40, 36, 66, 4.5), _f(_Ink2.amber))
        ..drawRRect(_r(62, 40, 70, 56, 4), _f(_Ink2.amber));
      _shaded(c, _rr(39, 24, 61, 39, 4), FoodInk.butter, FoodInk.butterDark, by: const Offset(0, -6));
    case FoodArt.donut:
      Path ring(double w, double h) => Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(_o(50, 50, w, h))
        ..addOval(_o(50, 50, 24, 22));
      _shaded(c, ring(86, 82), FoodInk.crust, FoodInk.crustDark, by: const Offset(-3, -5));
      _shaded(c, ring(74, 69), t?.base ?? FoodInk.pink, t?.dark ?? FoodInk.pinkDark, by: const Offset(-3, -4));
      for (final (x, y, a, col) in const [
        (30.0, 34.0, .5, FoodInk.butter),
        (50.0, 26.0, -.4, FoodInk.white),
        (68.0, 34.0, .9, FoodInk.berry),
        (76.0, 52.0, .1, FoodInk.butter),
        (66.0, 69.0, -.7, FoodInk.white),
        (48.0, 75.0, .3, FoodInk.berry),
        (30.0, 66.0, -.5, FoodInk.white),
        (23.0, 50.0, 1.1, FoodInk.berry),
      ]) {
        _at(c, x, y, a, () => c.drawRRect(_r(-4.5, -1.8, 4.5, 1.8, 1.8), _f(col)));
      }
    case FoodArt.popcorn:
      for (final (x, y, r) in const [(24.0, 38.0, 12.0), (76.0, 38.0, 12.0), (38.0, 24.0, 13.0), (62.0, 24.0, 13.0), (50.0, 36.0, 15.0)]) {
        _shaded(c, _oval(x, y, r * 2, r * 2), FoodInk.cream, FoodInk.butter, by: const Offset(-3, -4));
      }
      final box = Path()
        ..moveTo(16, 44)
        ..lineTo(84, 44)
        ..lineTo(75, 92)
        ..lineTo(25, 92)
        ..close();
      c
        ..drawPath(box, _f(FoodInk.white))
        ..save()
        ..clipPath(box);
      for (final (t, b) in const [(16.0, 25.0), (43.0, 45.0), (70.0, 65.0)]) {
        c.drawPath(_poly([Offset(t, 44), Offset(t + 14, 44), Offset(b + 10, 92), Offset(b, 92)]), _f(FoodInk.tomato));
      }
      c.restore();
    case FoodArt.spread:
      final base = t?.base ?? FoodInk.cocoa;
      final dark = t?.dark ?? FoodInk.cocoaDark;
      final light = t?.light ?? FoodInk.crust;
      // A knife in a jar you can see into, with a swirl on top.
      _at(c, 72, 30, .5, () {
        c
          ..drawRRect(_r(-5, -28, 5, -4, 4.5), _f(FoodInk.crust))
          ..drawRRect(_r(-4, -6, 4, 24, 3), _f(_Ink2.waterDark));
      });
      _shaded(
          c,
          Path()
            ..moveTo(20, 44)
            ..cubicTo(20, 28, 36, 34, 40, 24)
            ..cubicTo(44, 14, 56, 18, 52, 26)
            ..cubicTo(62, 26, 80, 32, 80, 44)
            ..close(),
          base,
          dark,
          by: const Offset(-4, -3));
      c
        ..drawPath(Path()..moveTo(34, 40)..quadraticBezierTo(48, 38, 54, 30), _s(light, 4))
        ..drawRRect(_r(12, 42, 88, 93, 13), _f(FoodInk.glass));
      _shaded(c, _rr(18, 50, 82, 88, 9), base, dark, by: const Offset(-8, 0));
      c
        ..drawRRect(_r(12, 40, 88, 50, 5), _f(const Color(0xFFA9CCD8)))
        ..drawRRect(_r(25, 57, 31, 78, 3), _f(light));
    case FoodArt.honey:
      _shaded(
          c,
          Path()
            ..moveTo(30, 32)
            ..cubicTo(6, 44, 8, 82, 28, 92)
            ..lineTo(72, 92)
            ..cubicTo(92, 82, 94, 44, 70, 32)
            ..close(),
          _Ink2.amber,
          _Ink2.amberDark);
      c
        ..drawRRect(_r(24, 22, 76, 36, 6), _f(FoodInk.cream))
        ..drawPath(
            Path()
              ..moveTo(26, 34)
              ..lineTo(74, 34)
              ..lineTo(74, 44)
              ..cubicTo(74, 51, 64, 51, 64, 44)
              ..cubicTo(62, 40, 58, 42, 58, 48)
              ..lineTo(58, 60)
              ..cubicTo(58, 67, 47, 67, 47, 60)
              ..lineTo(47, 48)
              ..cubicTo(46, 40, 40, 42, 39, 46)
              ..cubicTo(38, 53, 26, 53, 26, 44)
              ..close(),
            _f(FoodInk.butter))
        ..drawLine(const Offset(54, 22), const Offset(66, 5), _s(FoodInk.crustDark, 6))
        ..drawOval(_o(24, 66, 7, 15), _f(FoodInk.butter));

    // ---- Drinks -------------------------------------------------------------
    case FoodArt.water:
      final g = _tumbler(12);
      c
        ..drawPath(g, _f(FoodInk.glass))
        ..save()
        ..clipPath(g)
        ..drawRect(const Rect.fromLTRB(0, 32, 100, 100), _f(_Ink2.water))
        ..drawRect(const Rect.fromLTRB(60, 32, 100, 100), _f(_Ink2.waterDark))
        ..restore();
      _at(c, 45, 48, .3, () => c.drawRRect(_r(-8, -8, 8, 8, 3), _f(FoodInk.white.withValues(alpha: .7))));
      _at(c, 56, 64, -.3, () => c.drawRRect(_r(-7, -7, 7, 7, 3), _f(FoodInk.white.withValues(alpha: .5))));
    case FoodArt.wine:
      final g = Path()
        ..moveTo(26, 8)
        ..lineTo(74, 8)
        ..cubicTo(82, 40, 70, 58, 50, 58)
        ..cubicTo(30, 58, 18, 40, 26, 8)
        ..close();
      c
        ..drawLine(const Offset(50, 56), const Offset(50, 86), _s(FoodInk.glass, 6))
        ..drawOval(_o(50, 89, 44, 9), _f(FoodInk.glass))
        ..drawPath(g, _f(FoodInk.glass))
        ..save()
        ..clipPath(g)
        ..drawRect(const Rect.fromLTRB(0, 26, 100, 60), _f(t?.base ?? _Ink2.wine))
        ..drawRect(const Rect.fromLTRB(60, 26, 100, 60), _f(t?.dark ?? _Ink2.wineDark))
        ..restore();
    case FoodArt.shake:
      c.drawLine(const Offset(56, 34), const Offset(68, 4), _s(FoodInk.berry, 5));
      final g = _tumbler(34);
      c
        ..drawPath(
            Path()
              ..moveTo(24, 36)
              ..cubicTo(22, 14, 78, 14, 76, 36)
              ..close(),
            _f(FoodInk.white))
        ..drawPath(g, _f(t?.base ?? FoodInk.pink))
        ..save()
        ..clipPath(g)
        ..drawRect(const Rect.fromLTRB(60, 0, 100, 100), _f(t?.dark ?? FoodInk.pinkDark))
        ..restore()
        ..drawRRect(_r(21, 31, 79, 40, 4.5), _f(FoodInk.glass));
      _shaded(c, _oval(40, 19, 15, 15), FoodInk.tomato, FoodInk.tomatoDark, by: const Offset(-2, -2));

    // ---- Sports nutrition ---------------------------------------------------
    case FoodArt.proteinPowder:
      _shaded(c, _rr(14, 22, 74, 92, 10), _Ink2.iron, const Color(0xFF4B3E41), by: const Offset(-8, 0));
      c
        ..drawRRect(_r(11, 8, 77, 25, 6), _f(FoodInk.tomato))
        ..drawRect(const Rect.fromLTRB(14, 38, 74, 76), _f(FoodInk.cream))
        // A dumbbell says what it is for, in every language.
        ..drawLine(const Offset(30, 57), const Offset(58, 57), _s(FoodInk.ink, 5));
      for (final (x, h) in const [(26.0, 12.0), (33.0, 20.0), (55.0, 20.0), (62.0, 12.0)]) {
        c.drawRRect(RRect.fromRectAndRadius(_o(x, 57, 6, h), const Radius.circular(2.5)), _f(FoodInk.tomato));
      }
      c.drawLine(const Offset(74, 80), const Offset(94, 62), _s(FoodInk.butterDark, 6));
      c.drawOval(_o(66, 77, 32, 17), _f(FoodInk.crumb));
      _shaded(
          c,
          Path()
            ..moveTo(49, 78)
            ..lineTo(83, 78)
            ..cubicTo(82, 97, 50, 97, 49, 78)
            ..close(),
          FoodInk.butter,
          FoodInk.butterDark,
          by: const Offset(-4, -4));
    case FoodArt.creatine:
      _shaded(c, _rr(18, 28, 82, 92, 12), FoodInk.white, FoodInk.creamShade, by: const Offset(-8, 0));
      c
        ..drawRRect(_r(14, 10, 86, 31, 7), _f(FoodInk.berry))
        ..drawRRect(_r(14, 24, 86, 31, 3.5), _f(FoodInk.berryDark));
      const atoms = [Offset(32, 66), Offset(44, 54), Offset(56, 66), Offset(68, 54)];
      for (var i = 0; i < 3; i++) {
        c.drawLine(atoms[i], atoms[i + 1], _s(FoodInk.berryDark, 4));
      }
      c.drawLine(atoms[2], const Offset(56, 81), _s(FoodInk.berryDark, 4));
      for (final o in [...atoms, const Offset(56, 81)]) {
        c.drawCircle(o, 6, _f(FoodInk.berry));
      }
    case FoodArt.preWorkout:
      final cup = Path()
        ..moveTo(22, 34)
        ..lineTo(78, 34)
        ..lineTo(72, 86)
        ..quadraticBezierTo(71, 93, 64, 93)
        ..lineTo(36, 93)
        ..quadraticBezierTo(29, 93, 28, 86)
        ..close();
      c
        ..drawPath(cup, _f(FoodInk.glass))
        ..save()
        ..clipPath(cup)
        ..drawRect(const Rect.fromLTRB(0, 44, 100, 100), _f(t?.base ?? FoodInk.tomato))
        ..drawRect(const Rect.fromLTRB(64, 44, 100, 100), _f(t?.dark ?? FoodInk.tomatoDark))
        ..restore()
        ..drawRRect(_r(56, 6, 72, 26, 4), _f(_Ink2.iron))
        ..drawRRect(_r(18, 20, 82, 37, 6), _f(_Ink2.iron))
        ..drawPath(_poly(const [Offset(55, 46), Offset(37, 69), Offset(48, 69), Offset(43, 88), Offset(63, 62), Offset(51, 62)]), _f(t?.pale ?? false ? FoodInk.ink : FoodInk.butter));
    case FoodArt.proteinBar:
      _at(c, 50, 50, -.4, () {
        _shaded(c, _rr(-4, -15, 46, 15, 5), FoodInk.cocoa, FoodInk.cocoaDark, by: const Offset(-2, -7));
        for (final o in const [Offset(26, -7), Offset(37, 0), Offset(29, 5), Offset(40, -9)]) {
          c.drawOval(Rect.fromCenter(center: o, width: 7, height: 4.5), _f(FoodInk.crumb));
        }
        // The wrapper, crimped at one end and torn at the other.
        _shaded(
            c,
            _poly(const [Offset(-46, -19), Offset(-38, -17), Offset(14, -17), Offset(19, -10), Offset(13, -4), Offset(20, 3), Offset(14, 9), Offset(19, 17), Offset(-38, 17), Offset(-46, 19), Offset(-43, 10), Offset(-46, 0), Offset(-43, -10)]),
            FoodInk.berry,
            FoodInk.berryDark,
            by: const Offset(0, -9));
        c
          ..drawLine(const Offset(-37, -13), const Offset(-37, 13), _s(FoodInk.berryDark, 3))
          ..drawRRect(_r(-28, -6, 5, 6, 6), _f(FoodInk.cream));
      });
    case FoodArt.energyDrink:
      final can = Path()
        ..moveTo(34, 10)
        ..lineTo(66, 10)
        ..lineTo(73, 22)
        ..lineTo(73, 82)
        ..lineTo(66, 93)
        ..lineTo(34, 93)
        ..lineTo(27, 82)
        ..lineTo(27, 22)
        ..close();
      c
        ..drawPath(can, _f(FoodInk.glass))
        ..save()
        ..clipPath(can)
        ..drawRect(const Rect.fromLTRB(0, 22, 100, 82), _f(t?.base ?? FoodInk.berry))
        ..drawRect(const Rect.fromLTRB(61, 22, 100, 82), _f(t?.dark ?? FoodInk.berryDark))
        ..restore()
        ..drawOval(_o(50, 10, 32, 7), _f(const Color(0xFFA9CCD8)))
        ..drawPath(_poly(const [Offset(55, 30), Offset(36, 54), Offset(48, 54), Offset(43, 75), Offset(64, 47), Offset(52, 47)]), _f(t?.pale ?? false ? FoodInk.ink : FoodInk.butter));
    default:
      assert(false, 'No drawing for ${look.key}');
  }
}

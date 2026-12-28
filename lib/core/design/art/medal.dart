import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:forkcast/core/design/art/food_art.dart';
import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:material_ui/material_ui.dart';

/// Metals of the six ranks: shadow, body, highlight.
abstract final class MedalMetal {
  static const tiers = <(Color, Color, Color)>[
    (Color(0xFF1F5A2C), Color(0xFF7CC257), Color(0xFFEFFFD9)), // Sprout: green enamel
    (Color(0xFF5A2A10), Color(0xFFC97B3A), Color(0xFFFFE6C4)), // Forager: copper
    (Color(0xFF414755), Color(0xFFB4BCCB), Color(0xFFFFFFFF)), // Hunter: steel
    (Color(0xFF7F4300), Color(0xFFF7B42C), Color(0xFFFFF7D2)), // Chef: gold
    (Color(0xFF38186A), Color(0xFFA368EA), Color(0xFFF7E9FF)), // Alchemist: amethyst
    (Color(0xFF681209), Color(0xFFF7552F), Color(0xFFFFE3CE)), // Titan: ember
  ];
  static (Color, Color, Color) of(int tier) => tiers[tier.clamp(0, 5)];
}

/// Frames around the medal, bought in the shop.
enum MedalFrame {
  plain('Plain rim'),
  beads('Beaded rim'),
  laurel('Laurel'),
  sun('Sunburst'),
  rope('Rope');

  const MedalFrame(this.label);
  final String label;
  static MedalFrame parse(String? s) => values.asNameMap()[s] ?? plain;
}

typedef _Ink = Color Function(double height);

/// Draws one face in a 200 × 200 box. [ink] maps relief height (0–1) to a
/// colour: greys for the height map, metals for the flat version.
void _paintFace(Canvas c, int tier, int division, MedalFrame frame, _Ink ink) {
  Paint f(double h) => Paint()..color = ink(h);
  Paint s(double h, double w) => Paint()
    ..color = ink(h)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = w;
  const o = Offset(100, 100);
  c
    ..drawCircle(o, 100, f(.72))
    ..drawCircle(o, 88, f(.30));
  switch (frame) {
    case MedalFrame.plain:
      c.drawCircle(o, 82, s(.5, 2.5));
    case MedalFrame.beads:
      for (var i = 0; i < 36; i++) {
        final a = i * math.pi / 18;
        c.drawCircle(o + Offset(math.cos(a), math.sin(a)) * 81, 4.4, f(.85));
      }
    case MedalFrame.laurel:
      for (final m in const [-1.0, 1.0]) {
        for (var i = 0; i < 9; i++) {
          final a = math.pi / 2 + m * (.35 + i * .27);
          c
            ..save()
            ..translate(100 + 78 * math.cos(a), 100 + 78 * math.sin(a))
            ..rotate(a + m * .9)
            ..drawOval(Rect.fromCenter(center: Offset.zero, width: 20, height: 8.5), f(.82))
            ..restore();
        }
      }
    case MedalFrame.sun:
      for (var i = 0; i < 24; i++) {
        final a = i * math.pi / 12;
        final d = Offset(math.cos(a), math.sin(a));
        c.drawLine(o + d * 74, o + d * 84, s(i.isEven ? .85 : .6, 5));
      }
    case MedalFrame.rope:
      for (var i = 0; i < 44; i++) {
        final a = i * math.pi / 22;
        c.drawLine(o + Offset(math.cos(a), math.sin(a)) * 77, o + Offset(math.cos(a + .11), math.sin(a + .11)) * 86, s(.8, 5));
      }
  }
  // Division pips: three, two or one, like a kitchen's stars.
  for (var i = 0; i < 4 - division; i++) {
    final x = 100 + (i - (3 - division) / 2) * 17;
    final star = Path();
    for (var k = 0; k < 10; k++) {
      final a = -math.pi / 2 + k * math.pi / 5;
      final r = k.isEven ? 7.0 : 3.4;
      final p = Offset(x + r * math.cos(a), 160 + r * math.sin(a));
      k == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
    }
    c.drawPath(star..close(), f(.95));
  }

  void leaf(Offset base, double angle, double len, double w, double h) {
    c
      ..save()
      ..translate(base.dx, base.dy)
      ..rotate(angle)
      ..drawPath(
          Path()
            ..moveTo(0, 0)
            ..cubicTo(-w, -len * .35, -w * .7, -len * .85, 0, -len)
            ..cubicTo(w * .7, -len * .85, w, -len * .35, 0, 0),
          f(h))
      ..drawLine(Offset(0, -len * .12), Offset(0, -len * .78), s(h - .28, 2.6))
      ..restore();
  }

  switch (tier) {
    case 0: // Sprout
      c.drawPath(
          Path()
            ..moveTo(58, 142)
            ..quadraticBezierTo(100, 112, 142, 142)
            ..close(),
          f(.6));
      c.drawPath(Path()..moveTo(100, 130)..quadraticBezierTo(97, 104, 100, 84), s(.8, 8));
      leaf(const Offset(100, 92), -.95, 56, 21, .95);
      leaf(const Offset(100, 84), .75, 60, 22, 1);
    case 1: // Forager: a basket with mushrooms
      c
        ..drawArc(Rect.fromCenter(center: const Offset(100, 100), width: 84, height: 100), math.pi, math.pi, false, s(.7, 7))
        ..drawPath(Path()..moveTo(62, 96)..cubicTo(62, 56, 104, 56, 104, 96)..close(), f(1))
        ..drawRRect(RRect.fromLTRBR(76, 92, 90, 112, const Radius.circular(4)), f(.8))
        ..drawPath(Path()..moveTo(98, 98)..cubicTo(98, 70, 138, 70, 138, 98)..close(), f(.9))
        ..drawPath(
            Path()
              ..moveTo(52, 102)
              ..lineTo(148, 102)
              ..lineTo(136, 142)
              ..quadraticBezierTo(134, 146, 128, 146)
              ..lineTo(72, 146)
              ..quadraticBezierTo(66, 146, 64, 142)
              ..close(),
            f(.78));
      for (final x in const [72.0, 91.0, 110.0, 129.0]) {
        c.drawLine(Offset(x, 108), Offset(x + (100 - x) * .16, 140), s(.5, 3));
      }
      c.drawLine(const Offset(60, 122), const Offset(140, 122), s(.5, 3));
    case 2: // Hunter: a bow whose arrow is a fork
      c
        ..drawPath(Path()..moveTo(62, 48)..cubicTo(128, 50, 150, 72, 152, 138), s(.82, 9))
        ..drawLine(const Offset(62, 48), const Offset(152, 138), s(.6, 3))
        ..drawLine(const Offset(62, 138), const Offset(120, 80), s(1, 8));
      for (final d in const [-13.0, 0.0, 13.0]) {
        c.drawLine(Offset(120 + d * .7, 80 + d * .7), Offset(138 + d * .7, 62 + d * .7), s(1, 5.5));
      }
      c
        ..drawLine(const Offset(111, 71), const Offset(129, 89), s(1, 6))
        ..drawLine(const Offset(62, 138), const Offset(60, 122), s(.9, 6))
        ..drawLine(const Offset(62, 138), const Offset(78, 140), s(.9, 6));
    case 3: // Chef: the toque
      c
        ..drawCircle(const Offset(74, 82), 24, f(.86))
        ..drawCircle(const Offset(126, 82), 24, f(.86))
        ..drawCircle(const Offset(100, 70), 30, f(1))
        ..drawRect(const Rect.fromLTRB(68, 84, 132, 118), f(.92))
        ..drawRRect(RRect.fromLTRBR(64, 118, 136, 142, const Radius.circular(6)), f(.74));
      for (final x in const [84.0, 100.0, 116.0]) {
        c.drawLine(Offset(x, 92), Offset(x, 112), s(.62, 3.4));
      }
    case 4: // Alchemist: a flask growing a leaf
      c
        ..drawPath(
            Path()
              ..moveTo(88, 56)
              ..lineTo(88, 86)
              ..cubicTo(60, 96, 56, 144, 88, 146)
              ..lineTo(112, 146)
              ..cubicTo(144, 144, 140, 96, 112, 86)
              ..lineTo(112, 56)
              ..close(),
            f(.68))
        ..drawPath(
            Path()
              ..moveTo(67, 116)
              ..quadraticBezierTo(84, 106, 100, 116)
              ..quadraticBezierTo(116, 126, 133, 116)
              ..cubicTo(134, 134, 126, 142, 112, 142)
              ..lineTo(88, 142)
              ..cubicTo(74, 142, 66, 134, 67, 116)
              ..close(),
            f(1))
        ..drawLine(const Offset(82, 56), const Offset(118, 56), s(.95, 8))
        ..drawCircle(const Offset(92, 100), 4.5, f(.95))
        ..drawCircle(const Offset(108, 94), 3.4, f(.95));
      leaf(const Offset(100, 56), .7, 34, 13, 1);
    default: // Titan: a mountain wearing a crown of tines
      c
        ..drawPath(
            Path()
              ..moveTo(44, 144)
              ..lineTo(100, 70)
              ..lineTo(156, 144)
              ..close(),
            f(.7))
        ..drawPath(
            Path()
              ..moveTo(100, 70)
              ..lineTo(120, 97)
              ..lineTo(108, 105)
              ..lineTo(98, 97)
              ..lineTo(88, 106)
              ..lineTo(80, 97)
              ..close(),
            f(.98))
        ..drawPath(
            Path()
              ..moveTo(72, 68)
              ..lineTo(66, 40)
              ..lineTo(84, 53)
              ..lineTo(100, 32)
              ..lineTo(116, 53)
              ..lineTo(134, 40)
              ..lineTo(128, 68)
              ..close(),
            f(1))
        ..drawLine(const Offset(74, 62), const Offset(126, 62), s(.7, 4));
      for (final o in const [Offset(66, 38), Offset(100, 30), Offset(134, 38)]) {
        c.drawCircle(o, 4.6, f(1));
      }
  }
}

void _paintBack(Canvas c, _Ink ink) {
  Paint f(double h) => Paint()..color = ink(h);
  const o = Offset(100, 100);
  c
    ..drawCircle(o, 100, f(.72))
    ..drawCircle(o, 88, f(.3));
  for (var i = 0; i < 40; i++) {
    final a = i * math.pi / 20;
    c.drawCircle(o + Offset(math.cos(a), math.sin(a)) * 80, 2.6, f(.7));
  }
  c
    ..save()
    ..translate(42, 42);
  ForkcastMarkPainter(color: ink(1)).paint(c, const Size.square(116));
  c.restore();
}

/// Flat medal: small sizes, lists, and wherever the shader is unavailable.
class FlatMedalPainter extends CustomPainter {
  const FlatMedalPainter({required this.tier, required this.division, this.frame = MedalFrame.plain});
  final int tier;
  final int division;
  final MedalFrame frame;

  @override
  void paint(Canvas canvas, Size size) {
    final (dark, base, shine) = MedalMetal.of(tier);
    canvas
      ..save()
      ..scale(size.width / 200);
    _paintFace(canvas, tier, division, frame, (h) => h < .5 ? Color.lerp(dark, base, h * 1.1)! : Color.lerp(base, shine, (h - .5) * 1.5)!);
    canvas.restore();
  }

  @override
  bool shouldRepaint(FlatMedalPainter old) => old.tier != tier || old.division != division || old.frame != frame;
}

/// Compiled shader and the two height maps of the last medal shown.
abstract final class _MedalAssets {
  static ui.FragmentProgram? program;
  static bool failed = false;
  static final Map<String, ui.Image> _maps = {};

  static Future<bool> load() async {
    if (program != null) return true;
    if (failed) return false;
    try {
      program = await ui.FragmentProgram.fromAsset('shaders/medal.frag');
      return true;
    } on Object {
      failed = true;
      return false;
    }
  }

  static ui.Image map(String key, void Function(Canvas) paint) => _maps[key] ??= () {
        const px = 512;
        final rec = ui.PictureRecorder();
        final c = Canvas(rec)..scale(px / 200);
        // A small blur turns flat steps into bevels the light can catch.
        c.saveLayer(const Rect.fromLTRB(0, 0, 200, 200), Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 1.5, sigmaY: 1.5, tileMode: TileMode.clamp));
        c.drawColor(const Color(0xFFB8B8B8), BlendMode.src);
        paint(c);
        c.restore();
        return rec.endRecording().toImageSync(px, px);
      }();
}

/// The rank medal as a real object: drag to turn it, tap to flip it, and light
/// runs over the relief. Falls back to [FlatMedalPainter] without the shader.
class RankMedal extends StatefulWidget {
  const RankMedal({required this.tier, required this.division, required this.label, super.key, this.size = 220, this.frame = MedalFrame.plain, this.interactive = true, this.glow = 0, this.spinIn = false, this.onTurn});
  final int tier;
  final int division;
  final String label;
  final double size;
  final MedalFrame frame;
  final bool interactive;

  /// 0–1 flash of the strike.
  final double glow;

  /// Arrives spinning (rank-up).
  final bool spinIn;

  /// Called each time the medal passes edge-on (for a tick).
  final VoidCallback? onTurn;

  @override
  State<RankMedal> createState() => _RankMedalState();
}

class _RankMedalState extends State<RankMedal> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier<int>(0);
  ui.FragmentShader? _shader;
  Duration _last = Duration.zero;
  double _yaw = 0;
  double _pitch = 0;
  double _vy = 0;
  double _vp = 0;
  double _home = 0;
  double _t = 0;
  bool _held = false;
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    if (widget.spinIn) _yaw = -math.pi * 4;
    unawaited(_MedalAssets.load().then((ok) {
      if (!mounted || !ok) return;
      setState(() => _shader = _MedalAssets.program!.fragmentShader());
      if (!_reduced && !_ticker.isActive) _ticker.start();
    }));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = Motion.reduced(context);
    if (_reduced) {
      _yaw = 0;
      if (_ticker.isActive) _ticker.stop();
    } else if (_shader != null && !_ticker.isActive) {
      _ticker.start();
    }
  }

  void _tick(Duration now) {
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 1 / 20);
    _last = now;
    _t += dt;
    if (!_held) {
      final before = (_yaw / math.pi - .5).floor();
      // A soft spring brings it home with a little overshoot.
      _vy += (-(_yaw - _home) * 14 - _vy * 2.6) * dt;
      _vp += (-_pitch * 26 - _vp * 5) * dt;
      _yaw += _vy * dt;
      _pitch += _vp * dt;
      if ((_yaw / math.pi - .5).floor() != before) widget.onTurn?.call();
    }
    _frame.value++;
  }

  void _drag(DragUpdateDetails d) {
    final k = 2.6 / widget.size;
    _yaw += d.delta.dx * k;
    _pitch = (_pitch + d.delta.dy * k).clamp(-.7, .7);
    if (_reduced || !_ticker.isActive) _frame.value++;
  }

  void _release(DragEndDetails d) {
    _held = false;
    _vy = (d.velocity.pixelsPerSecond.dx * 2.6 / widget.size).clamp(-22.0, 22.0);
    // Rest on whichever face the throw is heading for.
    _home = ((_yaw + _vy * .32) / math.pi).round() * math.pi;
    if (_reduced) {
      _yaw = _home;
      _pitch = 0;
      _frame.value++;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    Widget child = RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: shader == null ? FlatMedalPainter(tier: widget.tier, division: widget.division, frame: widget.frame) : _MedalPainter(this, shader, widget.tier, widget.division, widget.frame, widget.glow, _frame),
      ),
    );
    if (widget.interactive) {
      child = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) => _held = true,
        onHorizontalDragUpdate: _drag,
        onHorizontalDragEnd: _release,
        onHorizontalDragCancel: () => _held = false,
        onTap: () {
          Haptics.light();
          _home += math.pi;
          _vy += 5;
          if (_reduced) {
            _yaw = _home;
            _frame.value++;
          }
        },
        child: child,
      );
    }
    return Semantics(label: '${widget.label} medal', hint: widget.interactive ? 'Drag to turn' : null, image: true, excludeSemantics: true, child: child);
  }
}

class _MedalPainter extends CustomPainter {
  _MedalPainter(this.s, this.shader, this.tier, this.division, this.frame, this.glow, Listenable repaint) : super(repaint: repaint);
  final _RankMedalState s;
  final ui.FragmentShader shader;
  final int tier;
  final int division;
  final MedalFrame frame;
  final double glow;

  static Color _grey(double h) {
    final v = (h.clamp(0.0, 1.0) * 255).round();
    return Color.fromARGB(255, v, v, v);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final (dark, base, shine) = MedalMetal.of(tier);
    final sway = s._reduced ? .22 : .2 * math.sin(s._t * .9);
    final yaw = s._yaw + sway;
    final pitch = s._pitch + (s._reduced ? -.08 : .07 * math.sin(s._t * .7 + 1));
    final light = s._reduced ? -.45 : math.sin(s._t * .55) * .75;
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, yaw)
      ..setFloat(3, pitch)
      ..setFloat(4, light)
      ..setFloat(5, -.65);
    var i = 6;
    for (final c in [dark, base, shine]) {
      shader
        ..setFloat(i++, c.r)
        ..setFloat(i++, c.g)
        ..setFloat(i++, c.b);
    }
    shader
      ..setFloat(i, glow)
      ..setImageSampler(0, _MedalAssets.map('f$tier.$division.${frame.name}', (c) => _paintFace(c, tier, division, frame, _grey)))
      ..setImageSampler(1, _MedalAssets.map('back', (c) => _paintBack(c, _grey)));
    // A flat contact shadow keeps it on the table.
    final w = size.width * .62 * (.35 + .65 * math.cos(yaw).abs());
    canvas
      ..drawOval(Rect.fromCenter(center: Offset(size.width / 2, size.height * .985), width: w, height: size.height * .05), Paint()..color = FoodInk.ink.withValues(alpha: .22))
      ..drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_MedalPainter old) => true;
}

/// The Forkcast mark: a fork whose four tines step up like a rising trend.
/// It is struck into the back of every medal. 1024 grid, shifted up 24.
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

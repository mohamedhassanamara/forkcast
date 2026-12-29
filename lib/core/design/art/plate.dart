import 'dart:math' as math;

import 'package:forkcast/core/design/art/food_art.dart';
import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:material_ui/material_ui.dart';

/// One food on the plate. [weight] (kcal) decides how big it is drawn.
@immutable
class PlateItem {
  const PlateItem({required this.id, required this.art, required this.weight});
  final Object id;
  final FoodLook art;
  final double weight;

  @override
  bool operator ==(Object other) => other is PlateItem && other.id == id && other.art == art && other.weight == weight;
  @override
  int get hashCode => Object.hash(id, art, weight);
}

/// The day's plate: what was eaten lies on it, and its rim fills with energy.
/// New foods drop in, squash and settle; removed ones lift away.
class PlateView extends StatefulWidget {
  const PlateView({
    required this.items,
    required this.progress,
    super.key,
    this.size = 300,
    this.overBy = 0,
    this.empty,
    this.semanticLabel,
    this.showRim = true,
  });
  final List<PlateItem> items;

  /// Share of the energy target, 0–1.
  final double progress;

  /// Share above the target (drawn as a second, lighter lap).
  final double overBy;
  final double size;

  /// Shown in the well while nothing is on the plate.
  final Widget? empty;
  final String? semanticLabel;
  final bool showRim;

  /// Most foods drawn at once; the smallest are left off.
  static const maxItems = 9;

  /// Where each of [n] foods sits: centre as a fraction of the well radius,
  /// and its diameter as a fraction of the plate.
  static List<(Offset, double)> layout(int n) {
    if (n <= 0) return const [];
    if (n == 1) return const [(Offset.zero, .5)];
    if (n == 2) return const [(Offset(-.45, .06), .37), (Offset(.45, -.06), .37)];
    final ring = n <= 5 ? n : n - 1;
    final d = switch (n) { 3 => .33, 4 => .30, 5 => .27, 6 => .255, 7 => .235, 8 => .215, _ => .2 };
    final r = n <= 4 ? .55 : n <= 5 ? .62 : .72;
    return [
      if (n > 5) (Offset.zero, d * 1.15),
      for (var i = 0; i < ring; i++) (Offset(r * math.cos(-math.pi / 2 + i * 2 * math.pi / ring), r * math.sin(-math.pi / 2 + i * 2 * math.pi / ring)), d),
    ];
  }

  @override
  State<PlateView> createState() => _PlateViewState();
}

class _PlateViewState extends State<PlateView> {
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final reduced = Motion.reduced(context);
    final size = widget.size;
    final items = [...widget.items];
    if (items.length > PlateView.maxItems) {
      final keep = ([...items]..sort((a, b) => b.weight.compareTo(a.weight))).take(PlateView.maxItems).toSet();
      items.removeWhere((i) => !keep.contains(i));
    }
    final slots = PlateView.layout(items.length);
    // Biggest food takes the centre when there is one.
    if (items.length > 5) {
      final big = items.reduce((a, b) => a.weight >= b.weight ? a : b);
      items
        ..remove(big)
        ..insert(0, big);
    }
    final wellR = size * .355;
    return Semantics(
      label: widget.semanticLabel,
      image: true,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: widget.progress.clamp(0.0, 1.0)),
              duration: reduced ? Duration.zero : Motion.pour,
              curve: Motion.emphasized,
              builder: (_, v, _) => TweenAnimationBuilder<double>(
                tween: Tween(end: widget.overBy.clamp(0.0, 1.0)),
                duration: reduced ? Duration.zero : Motion.pour,
                curve: Motion.emphasized,
                builder: (_, o, _) => CustomPaint(painter: _PlatePainter(c, v, o, widget.showRim)),
              ),
            ),
          ),
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: items.isEmpty ? 1 : 0,
              duration: Motion.base,
              child: Center(child: SizedBox.square(dimension: wellR * 1.6, child: Center(child: widget.empty))),
            ),
          ),
          for (final (i, it) in items.indexed)
            AnimatedPositioned(
              key: ValueKey(it.id),
              duration: reduced ? Duration.zero : Motion.slow,
              curve: Motion.springSoft,
              left: size / 2 + slots[i].$1.dx * wellR - slots[i].$2 * size / 2,
              top: size / 2 + slots[i].$1.dy * wellR - slots[i].$2 * size / 2,
              width: slots[i].$2 * size,
              height: slots[i].$2 * size,
              child: DropIn(child: LayoutBuilder(builder: (_, box) => FoodGlyph(it.art, size: box.maxWidth))),
            ),
        ]),
      ),
    );
  }
}

/// "Put down on the table": falls a short way, squashes, settles.
class DropIn extends StatefulWidget {
  const DropIn({required this.child, super.key, this.delay = Duration.zero, this.height = 90, this.onLand});
  final Widget child;
  final Duration delay;
  final double height;

  /// Called at the moment of contact (sound, haptic).
  final VoidCallback? onLand;

  @override
  State<DropIn> createState() => _DropInState();
}

class _DropInState extends State<DropIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.drop);
  bool _landed = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _c.value = 1;
      return;
    }
    _c.addListener(() {
      if (!_landed && _c.value >= .42) {
        _landed = true;
        widget.onLand?.call();
      }
    });
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) {
          final t = _c.value;
          final fall = (t / .42).clamp(0.0, 1.0);
          final after = ((t - .42) / .58).clamp(0.0, 1.0);
          // Damped wobble after contact: squash, stretch, rest.
          final wobble = t < .42 ? 0.0 : math.sin(after * math.pi * 2.5) * math.pow(1 - after, 2.2);
          return Opacity(
            opacity: (fall * 2.5).clamp(0.0, 1.0),
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.identity()
                ..translateByDouble(0, -widget.height * (1 - fall * fall), 0, 1)
                ..scaleByDouble(1 + .16 * wobble - .06 * (1 - fall), 1 - .2 * wobble + .08 * (1 - fall), 1, 1),
              child: child,
            ),
          );
        },
      );
}

class _PlatePainter extends CustomPainter {
  _PlatePainter(this.c, this.v, this.over, this.rim);
  final ForkcastColors c;
  final double v;
  final double over;
  final bool rim;

  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero);
    final r = size.width / 2;
    final w = r * .085;
    if (rim) {
      final ring = Rect.fromCircle(center: o, radius: r - w / 2);
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(ring, 0, math.pi * 2, false, p..color = c.surface2);
      if (v > .004) canvas.drawArc(ring, -math.pi / 2, math.pi * 2 * v, false, p..color = c.accent);
      if (over > .004) {
        canvas.drawArc(ring, -math.pi / 2, math.pi * 2 * over, false, p
          ..strokeWidth = w * .42
          ..color = c.bg);
      }
    }
    final pr = rim ? r - w * 1.9 : r;
    canvas
      ..drawCircle(o, pr, Paint()..color = c.plate)
      ..drawCircle(o, r * .70, Paint()..color = c.plateWell)
      ..drawArc(Rect.fromCircle(center: o, radius: r * .70), math.pi * .95, math.pi * .6, false,
          Paint()
            ..color = FoodInk.creamShade.withValues(alpha: .8)
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = r * .014);
  }

  @override
  bool shouldRepaint(_PlatePainter old) => old.v != v || old.over != over || old.c != c || old.rim != rim;
}

import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:forkcast/core/design/art/fig.dart';
import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/components/surfaces.dart';
import 'package:forkcast/core/design/icons.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:forkcast/core/design/typography.dart';
import 'package:material_ui/material_ui.dart';

/// Fig with a speech bubble: one short sentence, optionally with something to
/// do about it. The bubble grows out of Fig and swaps its words softly.
class FigSays extends StatelessWidget {
  const FigSays({required this.text, super.key, this.mood = FigMood.idle, this.outfit = FigOutfit.none, this.size = 76, this.detail, this.action, this.onTap, this.showFig = true, this.onFigTap});
  final String text;
  final String? detail;
  final FigMood mood;
  final FigOutfit outfit;
  final double size;

  /// Buttons under the words.
  final Widget? action;
  final VoidCallback? onTap;
  final VoidCallback? onFigTap;

  /// False when the companion is muted: the advice stays, Fig leaves.
  final bool showFig;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final bubble = AnimatedSize(
      duration: Motion.of(context, Motion.base),
      curve: Motion.emphasized,
      alignment: Alignment.topLeft,
      child: CustomPaint(
        painter: _BubblePainter(c.surface1, tail: showFig),
        child: Padding(
          padding: Insets.fromLTRB(Space.x4 + (showFig ? Space.x2 : 0), Space.x3 + 2, Space.x4, Space.x3 + 2),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                AnimatedSwitcher(
                  duration: Motion.base,
                  layoutBuilder: (child, old) => Stack(alignment: Alignment.topLeft, children: [...old, ?child]),
                  child: Text(text, key: ValueKey(text), style: FcType.headline.tint(c.textPrimary)),
                ),
                if (detail != null) ...[Gap.v4, Text(detail!, style: FcType.subhead.tint(c.textSecondary))],
                if (action != null) ...[Gap.v12, action!],
              ]),
            ),
            if (onTap != null) ...[Gap.h8, Icon(FcIcons.chevron, size: Sizes.iconSmall, color: c.textTertiary)],
          ]),
        ),
      ),
    );
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      if (showFig) ...[FigView(mood: mood, outfit: outfit, size: size, onTap: onFigTap), Gap.h4],
      Expanded(child: onTap == null ? bubble : Pressable(onTap: onTap, scale: .985, child: bubble)),
    ]);
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.color, {required this.tail});
  final Color color;
  final bool tail;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final x = tail ? Space.x2 : 0.0;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x, 0, size.width, size.height), const Radius.circular(Radii.card)), p);
    if (!tail) return;
    final y = size.height - Space.x6;
    canvas.drawPath(
      Path()
        ..moveTo(x + 2, y - 10)
        ..quadraticBezierTo(x - 2, y + 2, -4, y + 6)
        ..quadraticBezierTo(x, y + 10, x + 10, y + 8)
        ..close(),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _BubblePainter old) => old.color != color || old.tail != tail;
}

/// Content that settles into place when it first appears: fades in while
/// rising a little. [order] staggers neighbours. Instant under Reduce Motion.
class RiseIn extends StatefulWidget {
  const RiseIn({required this.child, super.key, this.order = 0, this.distance = 18});
  final Widget child;
  final int order;
  final double distance;

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.slow + Motion.stagger * widget.order);
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Interval(
      (Motion.stagger * widget.order).inMilliseconds / math.max(1, _c.duration!.inMilliseconds),
      1,
      curve: Motion.emphasized,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isCompleted) return;
    if (Motion.reduced(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        builder: (_, child) => Opacity(opacity: _a.value.clamp(0, 1), child: Transform.translate(offset: Offset(0, widget.distance * (1 - _a.value)), child: child)),
        child: widget.child,
      );
}

/// A ruler you push with your thumb. Ticks click past the marker, a flick
/// keeps rolling, and it always comes to rest on a tick.
class PortionDial extends StatefulWidget {
  const PortionDial({required this.value, required this.onChanged, super.key, this.min = 0, this.max = 2000, this.step = 5, this.major = 10, this.unit = 'g', this.label = 'Amount', this.color, this.format});
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;

  /// Value of one tick.
  final double step;

  /// Every [major]th tick is long and numbered.
  final int major;
  final String unit;
  final String label;
  final Color? color;
  final String Function(double)? format;

  static const double tickWidth = 11;
  static const double height = 84;

  @override
  State<PortionDial> createState() => _PortionDialState();
}

class _PortionDialState extends State<PortionDial> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController.unbounded(vsync: this, value: _toPx(widget.value))..addListener(_onMove);
  double? _sent;
  int? _lastTick;

  double _toPx(double v) => v / widget.step * PortionDial.tickWidth;
  double _toValue(double px) => (px / PortionDial.tickWidth).roundToDouble() * widget.step;
  double get _minPx => _toPx(widget.min);
  double get _maxPx => _toPx(widget.max);

  void _onMove() {
    final tick = (_c.value / PortionDial.tickWidth).round();
    if (tick == _lastTick) return;
    final first = _lastTick == null;
    _lastTick = tick;
    if (first || _sent == null) return;
    final v = _toValue(_c.value).clamp(widget.min, widget.max);
    if (v == _sent) return;
    _sent = v;
    Haptics.tap();
    widget.onChanged(v);
  }

  @override
  void didUpdateWidget(PortionDial old) {
    super.didUpdateWidget(old);
    // Set from outside (typed, or a household measure): glide there.
    if (widget.value != _sent && widget.value != old.value) {
      _sent = null;
      _lastTick = null;
      final to = _toPx(widget.value.clamp(widget.min, widget.max));
      if (Motion.reduced(context)) {
        _c.value = to;
      } else {
        _c.animateTo(to, duration: Motion.slow, curve: Motion.emphasized);
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _start(DragStartDetails _) {
    _c.stop();
    _sent = widget.value;
    _lastTick = (_c.value / PortionDial.tickWidth).round();
  }

  void _drag(DragUpdateDetails d) {
    var next = _c.value - d.delta.dx;
    // Rubber band past the ends.
    if (next < _minPx || next > _maxPx) next = _c.value - d.delta.dx * .3;
    _c.value = next;
  }

  void _end(DragEndDetails d) {
    final v = -d.velocity.pixelsPerSecond.dx;
    final rest = FrictionSimulation(.12, _c.value, v).finalX.clamp(_minPx, _maxPx);
    final snapped = (rest / PortionDial.tickWidth).round() * PortionDial.tickWidth;
    _c.animateWith(SpringSimulation(SpringDescription.withDampingRatio(mass: 1, stiffness: 60, ratio: 1.05), _c.value, snapped, v, snapToEnd: true));
  }

  void _nudge(int dir) {
    final v = (widget.value + dir * widget.step).clamp(widget.min, widget.max);
    Haptics.tap();
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    String f(double v) => widget.format?.call(v) ?? '${v.round()}';
    return Semantics(
      label: widget.label,
      value: '${f(widget.value)} ${widget.unit}',
      increasedValue: '${f(widget.value + widget.step)} ${widget.unit}',
      decreasedValue: '${f(math.max(widget.min, widget.value - widget.step))} ${widget.unit}',
      onIncrease: () => _nudge(1),
      onDecrease: () => _nudge(-1),
      slider: true,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: _start,
        onHorizontalDragUpdate: _drag,
        onHorizontalDragEnd: _end,
        child: RepaintBoundary(
          child: SizedBox(
            height: PortionDial.height,
            width: double.infinity,
            child: CustomPaint(
              painter: _DialPainter(_c, c, widget.color ?? c.accent, widget.step, widget.major, widget.min, widget.max, f, MediaQuery.textScalerOf(context)),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.pos, this.c, this.color, this.step, this.major, this.min, this.max, this.format, this.scaler) : super(repaint: pos);
  final Animation<double> pos;
  final ForkcastColors c;
  final Color color;
  final double step;
  final int major;
  final double min;
  final double max;
  final String Function(double) format;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    const w = PortionDial.tickWidth;
    final mid = size.width / 2;
    final first = ((pos.value - mid) / w).floor() - 1;
    final last = ((pos.value + mid) / w).ceil() + 1;
    final lo = (min / step).round();
    final hi = (max / step).round();
    final line = Paint()..strokeCap = StrokeCap.round;
    for (var i = math.max(first, lo); i <= math.min(last, hi); i++) {
      final x = mid + i * w - pos.value;
      final edge = (1 - ((x - mid).abs() / mid)).clamp(0.0, 1.0);
      // Ticks near the marker lean up toward it, like a loupe.
      final near = math.max(0, 1 - (x - mid).abs() / 44);
      final isMajor = i % major == 0;
      final isHalf = major.isEven && i % (major ~/ 2) == 0;
      final h = (isMajor ? 30.0 : isHalf ? 22.0 : 14.0) + 10 * near;
      line
        ..strokeWidth = isMajor ? 3 : 2
        ..color = Color.lerp(c.border, isMajor ? c.textPrimary : c.textTertiary, .3 + .7 * near)!.withValues(alpha: Curves.easeOut.transform(edge));
      canvas.drawLine(Offset(x, 44 - h), Offset(x, 44), line);
      if (isMajor) {
        final tp = TextPainter(
          text: TextSpan(text: format(i * step), style: FcType.footnote.semibold.tabular.tint(c.textSecondary.withValues(alpha: edge))),
          textDirection: TextDirection.ltr,
          textScaler: scaler.clamp(maxScaleFactor: 1.3),
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, 54));
        tp.dispose();
      }
    }
    line
      ..color = color
      ..strokeWidth = 5;
    canvas.drawLine(Offset(mid, 0), Offset(mid, 44), line);
  }

  @override
  bool shouldRepaint(covariant _DialPainter old) => old.c != c || old.color != color || old.step != step || old.min != min || old.max != max;
}

/// Search box: a pill, 52 high, with a clear button.
class FcSearchField extends StatelessWidget {
  const FcSearchField({required this.controller, required this.hint, required this.onChanged, super.key, this.fieldKey, this.autofocus = false, this.focusNode, this.onSubmitted});
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final Key? fieldKey;
  final bool autofocus;
  final FocusNode? focusNode;
  final ValueChanged<String>? onSubmitted;

  static const double height = 52;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (_, v, _) => TextField(
        key: fieldKey,
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        autocorrect: false,
        textInputAction: TextInputAction.search,
        style: FcType.body.tint(c.textPrimary),
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Padding(padding: Insets.only(l: Space.x2), child: Icon(FcIcons.search, size: Sizes.icon, color: c.textSecondary)),
          suffixIcon: v.text.isEmpty
              ? null
              : FcIconTap(
                  icon: FcIcons.close,
                  label: 'Clear search',
                  onTap: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
          border: const OutlineInputBorder(borderRadius: Radii.pillR, borderSide: BorderSide.none),
          enabledBorder: const OutlineInputBorder(borderRadius: Radii.pillR, borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: Radii.pillR, borderSide: BorderSide(color: c.accent, width: 2)),
        ),
      ),
    );
  }
}

/// Bare icon with a 44 pt target (inside fields and rows).
class FcIconTap extends StatelessWidget {
  const FcIconTap({required this.icon, required this.label, required this.onTap, super.key, this.color});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Pressable(onTap: onTap, scale: .9, child: SizedBox.square(dimension: Space.touch, child: Icon(icon, size: Sizes.icon - 2, color: color ?? context.fc.textSecondary))),
      );
}

/// Three thin bars with big numbers: protein, carbs, fat at a glance.
class MacroTrio extends StatelessWidget {
  const MacroTrio({required this.items, super.key, this.plan = false});

  /// Shows the targets themselves instead of what is left.
  final bool plan;
  final List<({String label, double value, double target, Color color})> items;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final tiles = [for (final i in items) _Macro(i, plan: plan)];
    if (large) return Column(children: [for (final t in tiles) Padding(padding: Insets.only(b: Space.x4), child: t)]);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final (i, t) in tiles.indexed) ...[if (i > 0) Gap.h20, Expanded(child: t)],
    ]);
  }
}

class _Macro extends StatelessWidget {
  const _Macro(this.m, {this.plan = false});
  final bool plan;
  final ({String label, double value, double target, Color color}) m;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final left = (m.target - m.value).round();
    final r = plan ? 1.0 : (m.target <= 0 ? 0.0 : m.value / m.target);
    final done = r >= 1 && !plan;
    return Semantics(
      label: plan ? '${m.label} ${m.target.round()} grams a day' : '${m.label} ${m.value.round()} of ${m.target.round()} grams${done ? ', reached' : ''}',
      excludeSemantics: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: r.clamp(0, 1)),
          duration: Motion.reduced(context) ? Duration.zero : Motion.pour,
          curve: Motion.emphasized,
          builder: (_, v, _) => CustomPaint(size: const Size(double.infinity, Space.x3), painter: _PourBar(v, m.color, c.track)),
        ),
        Gap.v8,
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Flexible(child: _Count(done ? m.value : left.toDouble(), FcType.title2.tint(c.textPrimary))),
          Text(' g', style: FcType.footnote.tint(c.textSecondary)),
          if (done) ...[Gap.h4, Icon(FcIcons.check, size: Sizes.iconSmall, color: m.color)],
        ]),
        Text(done || plan ? m.label : '${m.label} left', style: FcType.footnote.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
        if (!plan) Text('${m.value.round()} of ${m.target.round()} g', style: FcType.footnote.semibold.tabular.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.v, this.style);
  final double v;
  final TextStyle style;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: v),
        duration: Motion.reduced(context) ? Duration.zero : Motion.pour,
        curve: Motion.emphasized,
        builder: (_, x, _) => Text('${x.round()}', style: style.tabular, maxLines: 1, overflow: TextOverflow.fade, softWrap: false),
      );
}

class _PourBar extends CustomPainter {
  _PourBar(this.v, this.color, this.track);
  final double v;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, r), Paint()..color = track);
    if (v <= 0) return;
    final w = math.max(size.height, size.width * v);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, size.height), r), Paint()..color = color)
      // One cut-paper highlight, not a gradient.
      ..drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(size.height * .4, size.height * .22, math.max(0, w - size.height * .8), size.height * .2), r),
        Paint()..color = const Color(0x40FFFFFF),
      );
  }

  @override
  bool shouldRepaint(covariant _PourBar old) => old.v != v || old.color != color || old.track != track;
}

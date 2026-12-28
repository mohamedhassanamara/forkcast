import 'dart:math' as math;

import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:forkcast/core/design/typography.dart';
import 'package:material_ui/material_ui.dart';

/// A number that counts from its previous value to the new one.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, this.style, this.decimals = 0, this.prefix = '', this.suffix = '', this.duration, this.textAlign});
  final TextAlign? textAlign;
  final double value;
  final TextStyle? style;
  final int decimals;
  final String prefix;
  final String suffix;
  final Duration? duration;

  static String format(double v, int decimals) {
    if (decimals > 0) return v.toStringAsFixed(decimals);
    final s = v.round().abs().toString();
    final b = StringBuffer(v.round() < 0 ? '−' : '');
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: reduced ? Duration.zero : duration ?? Motion.slow + Motion.base,
      curve: Motion.emphasized,
      builder: (_, v, _) => Text('$prefix${format(v, decimals)}$suffix', style: (style ?? DefaultTextStyle.of(context).style).tabular, maxLines: 1),
    );
  }
}

/// Calorie ring: animated sweep from the previous value, a softer second lap
/// when over target, a subtle pulse when the target is reached.
class MetricRing extends StatefulWidget {
  const MetricRing({
    required this.value,
    required this.target,
    super.key,
    this.size = Sizes.ring,
    this.color,
    this.stroke,
    this.center,
    this.semanticLabel,
    this.onTargetHit,
  });

  final double value;
  final double target;
  final double size;
  final Color? color;
  final double? stroke;
  final Widget? center;
  final String? semanticLabel;

  /// Called once when [value] crosses [target] upward (for a haptic).
  final VoidCallback? onTargetHit;

  @override
  State<MetricRing> createState() => _MetricRingState();
}

class _MetricRingState extends State<MetricRing> with TickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(vsync: this, duration: Motion.celebrate);
  late final AnimationController _pulse = AnimationController(vsync: this, duration: Motion.slow + Motion.fast);
  late double _from = 0;
  late double _to = widget.value;

  @override
  void initState() {
    super.initState();
    _sweep.forward();
  }

  @override
  void didUpdateWidget(MetricRing old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value || old.target != widget.target) {
      _from = _current;
      _to = widget.value;
      final crossed = old.value < old.target && widget.value >= widget.target && widget.target > 0;
      if (Motion.reduced(context)) {
        _sweep.value = 1;
      } else {
        _sweep.forward(from: 0);
      }
      if (crossed) {
        widget.onTargetHit?.call();
        if (!Motion.reduced(context)) _pulse.forward(from: 0);
      }
    }
  }

  double get _current => _from + (_to - _from) * Motion.emphasized.transform(_sweep.value);

  @override
  void dispose() {
    _sweep.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final color = widget.color ?? c.accent;
    if (Motion.reduced(context) && _sweep.isAnimating) _sweep.value = 1;
    return Semantics(
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_sweep, _pulse]),
          builder: (context, child) {
            final p = _pulse.value;
            final scale = 1 + 0.035 * math.sin(p * math.pi);
            return Transform.scale(
              scale: scale,
              child: SizedBox.square(
                dimension: widget.size,
                child: CustomPaint(
                  painter: _RingPainter(
                    fraction: widget.target <= 0 ? 0 : _current / widget.target,
                    color: color,
                    overColor: c.over(color),
                    track: c.track,
                    stroke: widget.stroke ?? widget.size * 0.075,
                    glow: p,
                  ),
                  child: child,
                ),
              ),
            );
          },
          // Large text scales the centre down rather than spilling past the ring.
          child: Padding(
            padding: Insets.all((widget.stroke ?? widget.size * 0.075) + Space.x4),
            child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: widget.center)),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.fraction, required this.color, required this.overColor, required this.track, required this.stroke, required this.glow});
  final double fraction;
  final Color color;
  final Color overColor;
  final Color track;
  final double stroke;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    const start = -math.pi / 2;
    Paint arc(Color c, [double w = 1]) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * w
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, arc(track));
    final f = fraction.isNaN ? 0.0 : fraction.clamp(0.0, 2.0);
    if (f <= 0) return;
    if (glow > 0) {
      canvas.drawArc(rect, start, 2 * math.pi * math.min(f, 1), false,
          arc(color.withValues(alpha: 0.35 * math.sin(glow * math.pi)), 1.8)..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke * 0.6));
    }
    canvas.drawArc(rect, start, 2 * math.pi * math.min(f, 1), false, arc(color));
    if (f > 1) {
      // Second lap in a softer tint, with a thin gap so it reads as "over".
      canvas.drawArc(rect, start, 2 * math.pi * (f - 1), false, arc(track));
      canvas.drawArc(rect, start, 2 * math.pi * (f - 1), false, arc(overColor, 0.62));
      // Leading cap shadow keeps the lap end legible.
      final end = start + 2 * math.pi * (f - 1);
      final r = rect.width / 2;
      final o = rect.center + Offset(math.cos(end) * r, math.sin(end) * r);
      canvas.drawCircle(o, stroke * 0.31, Paint()..color = overColor);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.fraction != fraction || old.color != color || old.track != track || old.glow != glow || old.stroke != stroke;
}

/// Thin progress bar animated from its previous value, with an over state.
class FcProgressBar extends StatelessWidget {
  const FcProgressBar({required this.value, super.key, this.color, this.height = Sizes.bar, this.overColor, this.track});
  final double value;
  final Color? color;
  final Color? overColor;
  final Color? track;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final col = color ?? c.accent;
    final v = value.isNaN ? 0.0 : value.clamp(0.0, 2.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: v),
      duration: Motion.reduced(context) ? Duration.zero : Motion.slow + Motion.base,
      curve: Motion.emphasized,
      builder: (context, x, _) => SizedBox(
        width: double.infinity,
        height: height,
        child: CustomPaint(painter: _BarPainter(x, col, overColor ?? c.over(col), track ?? c.track)),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.v, this.color, this.over, this.track);
  final double v;
  final Color color;
  final Color over;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, r), Paint()..color = track);
    if (v <= 0) return;
    final w = size.width * math.min(v, 1);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, math.max(w, size.height), size.height), r), Paint()..color = color);
    if (v > 1) {
      // Over: the excess is drawn from the right end in the soft tint.
      final ow = size.width * math.min(v - 1, 1);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width - ow, 0, ow, size.height), r), Paint()..color = over);
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter old) => old.v != v || old.color != color || old.track != track;
}

/// Macro row: label, value / target and a thin bar; flags "over".
class MacroBar extends StatelessWidget {
  const MacroBar({required this.label, required this.value, required this.target, required this.color, super.key, this.unit = 'g', this.limit = false});
  final String label;
  final double value;
  final double target;
  final Color color;
  final String unit;

  /// Targets that are ceilings (going over is the problem, not the goal).
  final bool limit;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final ratio = target <= 0 ? 0.0 : value / target;
    final over = ratio > 1.05;
    return Semantics(
      label: '$label ${value.round()} of ${target.round()} $unit${over ? ', over target' : ''}',
      excludeSemantics: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(label, style: FcType.footnote.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
        Gap.v4,
        Text.rich(
          TextSpan(children: [
            TextSpan(text: '${value.round()}', style: FcType.headline.tabular.tint(c.textPrimary)),
            TextSpan(text: ' / ${target.round()} $unit', style: FcType.footnote.tabular.tint(c.textTertiary)),
          ]),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Gap.v8,
        FcProgressBar(value: ratio, color: color, overColor: limit && over ? c.loss : null),
      ]),
    );
  }
}

/// Boss HP bar: drains with a short shake whenever damage lands.
class HpBar extends StatefulWidget {
  const HpBar({required this.hp, required this.max, super.key});
  final int hp;
  final int max;

  @override
  State<HpBar> createState() => _HpBarState();
}

class _HpBarState extends State<HpBar> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(vsync: this, duration: Motion.slow);

  @override
  void didUpdateWidget(HpBar old) {
    super.didUpdateWidget(old);
    if (widget.hp < old.hp && !Motion.reduced(context)) {
      _shake.forward(from: 0);
      Haptics.light();
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Semantics(
      label: 'Boss health ${widget.hp} of ${widget.max}',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _shake,
        builder: (_, child) => Transform.translate(offset: Offset(math.sin(_shake.value * math.pi * 6) * 6 * (1 - _shake.value), 0), child: child),
        child: FcProgressBar(value: widget.max == 0 ? 0 : widget.hp / widget.max, color: c.accent, height: Sizes.barThick),
      ),
    );
  }
}

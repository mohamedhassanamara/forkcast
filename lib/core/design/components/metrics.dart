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
      builder: (_, v, _) {
        final text = Text('$prefix${format(v, decimals)}$suffix', style: (style ?? DefaultTextStyle.of(context).style).tabular, textAlign: textAlign, maxLines: 1);
        // A number is never cut: at large text sizes it shrinks to the width.
        return MediaQuery.textScalerOf(context).scale(1) > 1.2 ? FittedBox(fit: BoxFit.scaleDown, child: text) : text;
      },
    );
  }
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

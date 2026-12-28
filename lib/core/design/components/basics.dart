import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/components/surfaces.dart';
import 'package:forkcast/core/design/icons.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:forkcast/core/design/typography.dart';
import 'package:material_ui/material_ui.dart';

/// Quiet section title with an optional trailing value or action.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.action, this.onAction, this.padding = const EdgeInsets.only(bottom: Space.x3)});
  final String title;
  final String? trailing;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final heading = Semantics(header: true, child: Text(title, style: FcType.title2.tint(c.textPrimary)));
    final extras = [
      if (trailing != null) Text(trailing!, style: FcType.subhead.tabular.tint(c.textSecondary)),
      if (trailing != null && action != null) Gap.h12,
      if (action != null)
        Semantics(
          button: true,
          child: Pressable(
            onTap: onAction,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Space.touch, minWidth: Space.touch),
              child: Center(widthFactor: 1, child: Text(action!, style: FcType.subhead.semibold.tint(c.accent))),
            ),
          ),
        ),
    ];
    // Large text: the trailing bits move under the title instead of breaking it mid-word.
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return Padding(
      padding: padding,
      child: large && extras.isNotEmpty
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [heading, Row(children: extras)])
          : Row(children: [Expanded(child: heading), ...extras]),
    );
  }
}

class FcTag extends StatelessWidget {
  const FcTag(this.label, {super.key, this.color, this.icon, this.filled = false, this.semanticLabel});
  final String label;
  final Color? color;
  final IconData? icon;
  final bool filled;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final hue = color ?? c.textSecondary;
    final fg = filled ? c.onAccent : hue;
    return Semantics(
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: Container(
        padding: Insets.hv(Space.x2, Space.x1 / 2 + 1),
        decoration: BoxDecoration(color: filled ? hue : c.soft(hue), borderRadius: Radii.pillR),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: Sizes.iconSmall - 3, color: fg), const SizedBox(width: Space.x1)],
          Flexible(child: Text(label, style: FcType.caption.semibold.tint(fg), maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}

/// Food source: Verified / AI / Custom / Recipe / Health.
enum FoodOrigin { verified, ai, custom, recipe, health }

class SourceBadge extends StatelessWidget {
  const SourceBadge(this.origin, {super.key, this.compact = false});
  final FoodOrigin origin;

  /// Icon only (rows); the label still goes to screen readers.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final (label, icon, color) = switch (origin) {
      FoodOrigin.verified => ('Verified', FcIcons.verified, c.verified),
      FoodOrigin.ai => ('AI', FcIcons.ai, c.ai),
      FoodOrigin.custom => ('Custom', FcIcons.custom, c.textSecondary),
      FoodOrigin.recipe => ('Recipe', FcIcons.recipe, c.textSecondary),
      FoodOrigin.health => ('Health', FcIcons.health, c.loss),
    };
    if (compact) {
      return Semantics(label: label, excludeSemantics: true, child: Icon(icon, size: Sizes.iconSmall, color: color));
    }
    return FcTag(label, icon: icon, color: color);
  }
}

/// Inline parser / limit warning.
class WarningChip extends StatelessWidget {
  const WarningChip(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Semantics(
      label: 'Warning: $text',
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: Insets.hv(Space.x3, Space.x2),
        decoration: BoxDecoration(color: c.soft(c.warning), borderRadius: Radii.chipR),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: Insets.only(t: 1), child: Icon(FcIcons.warning, size: Sizes.iconSmall, color: c.warning)),
          Gap.h8,
          Expanded(child: Text(text, style: FcType.footnote.tint(c.textPrimary))),
        ]),
      ),
    );
  }
}

/// How sure the AI was: a small segmented meter plus a percentage.
class ConfidenceBadge extends StatelessWidget {
  const ConfidenceBadge(this.confidence, {super.key});
  final double confidence;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final pct = (confidence * 100).round();
    final level = confidence >= 0.75 ? 3 : confidence >= 0.5 ? 2 : 1;
    final color = level == 1 ? c.warning : c.ai;
    return Semantics(
      label: 'AI confidence $pct percent',
      excludeSemantics: true,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 1; i <= 3; i++)
          Container(
            width: Space.x1,
            height: Space.x1 + 2.0 * i,
            margin: Insets.only(r: 2),
            decoration: BoxDecoration(color: i <= level ? color : c.border, borderRadius: Radii.pillR),
          ),
        Gap.h4,
        Text('$pct%', style: FcType.caption.semibold.tabular.tint(color)),
      ]),
    );
  }
}

/// Number + quiet label (+ optional sub line).
class StatTile extends StatelessWidget {
  const StatTile({required this.label, required this.value, super.key, this.sub, this.color, this.icon, this.large = false});
  final String label;
  final String value;
  final String? sub;
  final Color? color;
  final IconData? icon;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Semantics(
      label: '$label: $value${sub != null ? ', $sub' : ''}',
      excludeSemantics: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: Sizes.iconSmall - 2, color: color ?? c.textSecondary), const SizedBox(width: Space.x1)],
          Flexible(child: Text(label, style: FcType.footnote.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
        Gap.v4,
        Text(value, style: (large ? FcType.title1 : FcType.title2).tabular.tint(color ?? c.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
        if (sub != null) ...[const SizedBox(height: 2), Text(sub!, style: FcType.footnote.tint(c.textTertiary), maxLines: 2, overflow: TextOverflow.ellipsis)],
      ]),
    );
  }
}

/// iOS-style segmented control.
class FcSegmented<T> extends StatelessWidget {
  const FcSegmented({required this.values, required this.selected, required this.label, required this.onChanged, super.key});
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final index = values.indexOf(selected);
    return Container(
      padding: Insets.all(Space.x1),
      decoration: BoxDecoration(color: c.surface2, borderRadius: Radii.pillR),
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth / values.length;
        return Stack(children: [
          AnimatedPositioned(
            duration: Motion.base,
            curve: Motion.emphasized,
            left: w * index,
            top: 0,
            bottom: 0,
            width: w,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.textPrimary,
                borderRadius: Radii.pillR,
              ),
            ),
          ),
          Row(children: [
            for (final v in values)
              Expanded(
                child: Semantics(
                  selected: v == selected,
                  button: true,
                  label: label(v),
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (v != selected) Haptics.tap();
                      onChanged(v);
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: Space.x10),
                      child: Center(
                        child: Padding(
                          padding: Insets.v(Space.x1 + 2),
                          child: Text(label(v), style: FcType.subhead.semibold.tint(v == selected ? c.bg : c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ]);
      }),
    );
  }
}

/// Selectable chip (filters, portions, meal slots).
class FcChoiceChip extends StatelessWidget {
  const FcChoiceChip({required this.label, required this.selected, required this.onTap, super.key, this.icon});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        onTap: () {
          Haptics.tap();
          onTap();
        },
        scale: 0.95,
        child: SizedBox(
          height: Space.touch,
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: Motion.fast,
              padding: Insets.hv(Space.x3 + 2, Space.x2 - 1),
              decoration: BoxDecoration(
                color: selected ? c.textPrimary : c.surface2,
                borderRadius: Radii.pillR,
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[Icon(icon, size: Sizes.iconSmall - 2, color: selected ? c.bg : c.textSecondary), Gap.h4],
                Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: FcType.subhead.copyWith(fontWeight: selected ? FontWeight.w600 : FontWeight.w500).tint(selected ? c.bg : c.textPrimary))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Week strip of days: weekday + date, today marked, selection filled.
class DateStrip extends StatelessWidget {
  const DateStrip({required this.days, required this.selected, required this.today, required this.onSelect, super.key, this.weekday});
  final List<DateTime> days;
  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;
  final String Function(DateTime)? weekday;

  static bool _same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    const names = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(children: [
      for (final d in days)
        Expanded(
          child: Semantics(
            selected: _same(d, selected),
            button: true,
            label: _same(d, today) ? 'Today' : '${weekday?.call(d) ?? ''} ${d.day}',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                Haptics.tap();
                onSelect(d);
              },
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(weekday?.call(d) ?? names[d.weekday - 1], style: FcType.caption.tint(_same(d, today) ? c.accent : c.textTertiary)),
                Gap.v4,
                AnimatedContainer(
                  duration: Motion.base,
                  curve: Motion.emphasized,
                  width: Space.x8 + Space.x1,
                  height: Space.x8 + Space.x1,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _same(d, selected) ? c.textPrimary : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Text('${d.day}', style: FcType.subhead.semibold.tabular.tint(_same(d, selected) ? c.bg : d.isAfter(today) ? c.textTertiary : c.textPrimary)),
                ),
              ]),
            ),
          ),
        ),
    ]);
  }
}

/// Skeleton block with a gentle shimmer (static under Reduce Motion).
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.height = Space.x10 * 3, this.width, this.radius = Radii.card});
  final double height;
  final double? width;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.shimmer);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Semantics(
      label: 'Loading',
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: Radii.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + 3 * _c.value, 0),
              end: Alignment(-0.5 + 3 * _c.value, 0),
              colors: [c.surface1, c.surface2, c.surface1],
            ),
          ),
        ),
      ),
    );
  }
}

/// A nutrient's share of target as a tiny ring with a label.
/// A dotted outline marks partly-unknown data (some items didn't report it).
class NutrientChip extends StatelessWidget {
  const NutrientChip({required this.label, required this.ratio, required this.color, super.key, this.completeness = 1, this.size = Space.x10 + Space.x1});
  final String label;
  final double ratio;
  final double completeness;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final pct = (ratio * 100).round();
    final partial = completeness < 0.999;
    return Semantics(
      label: '$label $pct percent of target${partial ? ', partly unknown' : ''}',
      excludeSemantics: true,
      child: SizedBox(
        width: size + Space.x3,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox.square(
            dimension: size,
            child: CustomPaint(
              painter: _MiniRing(ratio.clamp(0, 1), color, c.track, partial ? c.textTertiary : null),
              child: Center(child: Text('$pct', style: FcType.caption.semibold.tabular.tint(c.textPrimary))),
            ),
          ),
          Gap.v4,
          Text(label, style: FcType.caption.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }
}

class _MiniRing extends CustomPainter {
  _MiniRing(this.v, this.color, this.track, this.dotted);
  final double v;
  final Color color;
  final Color track;
  final Color? dotted;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 4.0;
    final rect = (Offset.zero & size).deflate(stroke / 2 + 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 6.2832, false, p..color = track);
    if (v > 0) canvas.drawArc(rect, -1.5708, 6.2832 * v, false, p..color = color);
    if (dotted != null) {
      final outer = (Offset.zero & size).deflate(0.75);
      final dp = Paint()..color = dotted!;
      const n = 24;
      for (var i = 0; i < n; i++) {
        final a = i * 6.2832 / n;
        canvas.drawCircle(outer.center + Offset.fromDirection(a, outer.width / 2), 0.9, dp);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MiniRing old) => old.v != v || old.color != color || old.dotted != dotted;
}

/// Shows toasts after the widget that started an action is gone (a closed
/// sheet, a removed row).
class Toaster {
  Toaster.of(BuildContext context) : _messenger = ScaffoldMessenger.of(context), _c = context.fc;
  final ScaffoldMessengerState _messenger;
  final ForkcastColors _c;

  void show(String message, {String? action, VoidCallback? onAction, IconData? icon}) => _messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(_toast(_c, message, action: action, onAction: onAction, icon: icon));
}

/// Toast: short confirmation above the tab bar, optional action.
void showToast(BuildContext context, String message, {String? action, VoidCallback? onAction, IconData? icon}) {
  Toaster.of(context).show(message, action: action, onAction: onAction, icon: icon);
}

SnackBar _toast(ForkcastColors c, String message, {String? action, VoidCallback? onAction, IconData? icon}) => SnackBar(
      duration: action == null ? Motion.toast : Motion.toastWithAction,
      persist: false,
      content: Row(children: [
        if (icon != null) ...[Icon(icon, size: Sizes.iconSmall + 2, color: c.bg), Gap.h8],
        Expanded(child: Text(message, maxLines: 2, overflow: TextOverflow.ellipsis)),
      ]),
      action: action == null ? null : SnackBarAction(label: action, onPressed: onAction ?? () {}),
    );

import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/icons.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:forkcast/core/design/typography.dart';
import 'package:material_ui/material_ui.dart';

/// Scales its child down slightly while pressed (iOS-style press feedback).
class Pressable extends StatefulWidget {
  const Pressable({required this.child, super.key, this.onTap, this.onLongPress, this.scale = 0.97, this.semanticLabel, this.haptic = false});
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final String? semanticLabel;
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    final reduced = Motion.reduced(context);
    Widget child = AnimatedScale(
      scale: _down && !reduced ? widget.scale : 1,
      duration: Motion.fast,
      curve: Motion.standard,
      child: AnimatedOpacity(opacity: _down && reduced ? 0.7 : 1, duration: Motion.fast, child: widget.child),
    );
    if (!enabled) return child;
    child = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: () {
        if (widget.haptic) Haptics.tap();
        widget.onTap?.call();
      },
      onLongPress: widget.onLongPress,
      child: child,
    );
    return Semantics(button: true, label: widget.semanticLabel, child: child);
  }
}

/// The one card: surface1, radius 16, no border in dark, soft shadow in light.
class FcCard extends StatelessWidget {
  const FcCard({required this.child, super.key, this.padding = Insets.card, this.onTap, this.color, this.semanticLabel});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final box = DecoratedBox(
      decoration: BoxDecoration(color: color ?? c.surface1, borderRadius: Radii.cardR, boxShadow: Elevation.soft(c.shadow)),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return box;
    return Pressable(onTap: onTap, scale: 0.985, semanticLabel: semanticLabel, child: box);
  }
}

/// iOS grouped list: rows on one surface with inset hairlines between them.
class FcGroup extends StatelessWidget {
  const FcGroup({required this.children, super.key, this.header, this.footer});
  final List<Widget> children;
  final String? header;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (header != null)
          Padding(
            padding: Insets.only(l: Space.x4, b: Space.x2),
            child: Semantics(header: true, child: Text(header!.toUpperCase(), style: FcType.footnote.tint(c.textSecondary))),
          ),
        DecoratedBox(
          decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.cardR, boxShadow: Elevation.soft(c.shadow)),
          child: ClipRRect(
            borderRadius: Radii.cardR,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: Insets.only(l: Space.x4 + Space.touch),
                      child: Divider(height: Elevation.hairline, color: c.border),
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: Insets.only(l: Space.x4, r: Space.x4, t: Space.x2),
            child: Text(footer!, style: FcType.footnote.tint(c.textSecondary)),
          ),
      ],
    );
  }
}

/// Settings-style row: tinted icon tile, title, subtitle, trailing / chevron.
class FcRow extends StatelessWidget {
  const FcRow({required this.title, super.key, this.icon, this.iconColor, this.subtitle, this.trailing, this.onTap, this.chevron, this.destructive = false, this.value});
  final String title;
  final IconData? icon;
  final Color? iconColor;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool? chevron;
  final bool destructive;

  /// Short trailing value (e.g. "On", "2 pending").
  final String? value;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final tint = destructive ? c.loss : iconColor ?? c.textSecondary;
    final showChevron = chevron ?? onTap != null;
    return Semantics(
      button: onTap != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Space.touch + Space.x2),
            child: Padding(
              padding: Insets.hv(Space.x4, Space.x3),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Container(
                      width: Space.x8,
                      height: Space.x8,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: c.soft(tint), borderRadius: Radii.chipR),
                      child: Icon(icon, size: Sizes.iconSmall + 2, color: tint),
                    ),
                    Gap.h12,
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, style: FcType.body.tint(destructive ? c.loss : c.textPrimary)),
                        if (subtitle != null) ...[const SizedBox(height: Space.x1 / 2), Text(subtitle!, style: FcType.footnote.tint(c.textSecondary))],
                      ],
                    ),
                  ),
                  if (value != null) ...[Gap.h8, Text(value!, style: FcType.body.tint(c.textSecondary))],
                  if (trailing != null) ...[Gap.h8, trailing!],
                  if (showChevron) ...[Gap.h4, Icon(FcIcons.chevron, size: Sizes.iconSmall, color: c.textTertiary)],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

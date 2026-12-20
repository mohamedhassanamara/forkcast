import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/components/surfaces.dart';
import 'package:forkcast/core/design/icons.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:forkcast/core/design/typography.dart';
import 'package:material_ui/material_ui.dart';

enum FcButtonKind { primary, secondary, tertiary, destructive }

enum FcButtonSize { large, small }

/// Buttons: primary (filled accent), secondary (tonal), tertiary (text),
/// destructive. Pressed, disabled, loading and a "done" morph to a checkmark.
class FcButton extends StatelessWidget {
  const FcButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.kind = FcButtonKind.primary,
    this.size = FcButtonSize.large,
    this.icon,
    this.loading = false,
    this.done = false,
    this.expand = true,
    this.semanticLabel,
  });

  const FcButton.secondary({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = FcButtonSize.large,
    this.icon,
    this.loading = false,
    this.done = false,
    this.expand = true,
    this.semanticLabel,
  }) : kind = FcButtonKind.secondary;

  const FcButton.tertiary({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = FcButtonSize.small,
    this.icon,
    this.loading = false,
    this.done = false,
    this.expand = false,
    this.semanticLabel,
  }) : kind = FcButtonKind.tertiary;

  const FcButton.destructive({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = FcButtonSize.large,
    this.icon,
    this.loading = false,
    this.done = false,
    this.expand = true,
    this.semanticLabel,
  }) : kind = FcButtonKind.destructive;

  final String label;
  final VoidCallback? onPressed;
  final FcButtonKind kind;
  final FcButtonSize size;
  final IconData? icon;
  final bool loading;

  /// Morphs the label into a checkmark (e.g. after Save).
  final bool done;
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final enabled = onPressed != null && !loading && !done;
    final (bg, fg) = switch (kind) {
      FcButtonKind.primary => (c.accent, c.onAccent),
      FcButtonKind.secondary => (c.surface2, c.textPrimary),
      FcButtonKind.tertiary => (Colors.transparent, c.accent),
      FcButtonKind.destructive => (c.soft(c.loss), c.loss),
    };
    final disabled = onPressed == null && !loading && !done;
    final bgEff = done && kind == FcButtonKind.primary
        ? c.win
        : disabled && kind != FcButtonKind.tertiary
        ? c.surface2
        : bg;
    final fgEff = done && kind == FcButtonKind.primary
        ? c.onAccent
        : disabled
        ? c.textTertiary
        : fg;
    final height = size == FcButtonSize.large ? Sizes.button : Sizes.buttonSmall;
    final style = (size == FcButtonSize.large ? FcType.headline : FcType.subhead.semibold).tint(fgEff);

    final Widget content = AnimatedSwitcher(
      duration: Motion.base,
      switchInCurve: Motion.spring,
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: ScaleTransition(scale: Tween<double>(begin: 0.6, end: 1).animate(a), child: child),
      ),
      child: done
          ? Icon(FcIcons.check, key: const ValueKey('done'), color: fgEff, size: Sizes.icon)
          : loading
          ? SizedBox.square(
              key: const ValueKey('loading'),
              dimension: Sizes.iconSmall + 2,
              child: CircularProgressIndicator(strokeWidth: 2, color: fgEff),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: Sizes.iconSmall + 2, color: fgEff), Gap.h8],
                Flexible(
                  child: Text(label, style: style, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                ),
              ],
            ),
    );

    final box = AnimatedContainer(
      duration: Motion.base,
      curve: Motion.standard,
      height: kind == FcButtonKind.tertiary && height < Space.touch ? Space.touch : height,
      constraints: const BoxConstraints(minWidth: Space.touch),
      padding: Insets.h(kind == FcButtonKind.tertiary ? Space.x2 : Space.x5),
      decoration: BoxDecoration(color: bgEff, borderRadius: size == FcButtonSize.large ? Radii.cardR : Radii.pillR),
      alignment: Alignment.center,
      child: content,
    );
    final sized = expand ? SizedBox(width: double.infinity, child: box) : box;
    final visual = size == FcButtonSize.small && kind != FcButtonKind.tertiary
        // Small buttons draw 36 pt but keep a 44 pt hit area.
        ? SizedBox(
            height: Space.touch,
            child: Center(
              child: SizedBox(height: Sizes.buttonSmall, child: sized),
            ),
          )
        : sized;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? (done ? '$label, done' : label),
      excludeSemantics: true,
      child: Pressable(onTap: enabled ? onPressed : null, scale: 0.96, child: visual),
    );
  }
}

/// Round icon-only button with a 44 pt target and a required label.
class FcIconButton extends StatelessWidget {
  const FcIconButton({required this.icon, required this.label, required this.onPressed, super.key, this.filled = false, this.color});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Tooltip(
      message: label,
      excludeFromSemantics: true, // the Semantics below already carries the label
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Pressable(
          onTap: onPressed,
          scale: 0.9,
          child: SizedBox.square(
            dimension: Space.touch,
            child: Center(
              child: Container(
                width: filled ? Space.touch - Space.x1 : Space.touch,
                height: filled ? Space.touch - Space.x1 : Space.touch,
                decoration: filled ? BoxDecoration(color: c.surface2, shape: BoxShape.circle) : null,
                alignment: Alignment.center,
                child: Icon(icon, size: Sizes.icon, color: onPressed == null ? c.textTertiary : color ?? c.textPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

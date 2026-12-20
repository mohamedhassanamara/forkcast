import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/components/basics.dart';
import 'package:forkcast/core/design/components/buttons.dart';
import 'package:forkcast/core/design/components/metrics.dart';
import 'package:forkcast/core/design/components/surfaces.dart';
import 'package:forkcast/core/design/icons.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:forkcast/core/design/typography.dart';
import 'package:material_ui/material_ui.dart';

/// One logged item, as the meal section shows it.
class MealEntryView {
  const MealEntryView({
    required this.id,
    required this.name,
    required this.meta,
    required this.kcal,
    this.origin,
    this.deletable = true,
    this.onTap,
    this.onDelete,
  });

  final Object id;
  final String name;
  final String meta;
  final double kcal;
  final FoodOrigin? origin;
  final bool deletable;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
}

/// A meal: header with total and add, entries with swipe-to-delete.
/// Entries that weren't there on the previous build slide in.
class MealSection extends StatefulWidget {
  const MealSection({required this.title, required this.entries, required this.onAdd, super.key, this.menu});
  final String title;
  final List<MealEntryView> entries;
  final VoidCallback onAdd;

  /// Overflow menu (copy, save as template…), shown when there are entries.
  final Widget? menu;

  @override
  State<MealSection> createState() => _MealSectionState();
}

class _MealSectionState extends State<MealSection> {
  late Set<Object> _seen = {for (final e in widget.entries) e.id};
  Set<Object> _fresh = {};

  @override
  void didUpdateWidget(MealSection old) {
    super.didUpdateWidget(old);
    final ids = {for (final e in widget.entries) e.id};
    _fresh = ids.difference(_seen);
    _seen = ids;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final kcal = widget.entries.fold<double>(0, (a, e) => a + e.kcal);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: Insets.only(l: Space.x1),
        child: Row(children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text.rich(TextSpan(children: [
                TextSpan(text: widget.title, style: FcType.headline.tint(c.textPrimary)),
                if (widget.entries.isNotEmpty) TextSpan(text: '   ${CountUp.format(kcal, 0)} kcal', style: FcType.subhead.tabular.tint(c.textSecondary)),
              ])),
            ),
          ),
          if (widget.entries.isNotEmpty && widget.menu != null) widget.menu!,
          FcIconButton(icon: FcIcons.add, label: 'Add to ${widget.title}', onPressed: widget.onAdd, color: c.accent),
        ]),
      ),
      if (widget.entries.isEmpty)
        Pressable(
          onTap: widget.onAdd,
          semanticLabel: 'Add ${widget.title.toLowerCase()}',
          child: Container(
            constraints: const BoxConstraints(minHeight: Space.touch + Space.x1),
            padding: Insets.h(Space.x4),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.cardR, boxShadow: Elevation.soft(c.shadow)),
            child: Text('Nothing logged', style: FcType.subhead.tint(c.textTertiary)),
          ),
        )
      else
        DecoratedBox(
          decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.cardR, boxShadow: Elevation.soft(c.shadow)),
          child: ClipRRect(
            borderRadius: Radii.cardR,
            child: Column(children: [
              for (var i = 0; i < widget.entries.length; i++) ...[
                if (i > 0) Padding(padding: Insets.only(l: Space.x4), child: Divider(height: Elevation.hairline, color: c.border)),
                _Fresh(fresh: _fresh.contains(widget.entries[i].id), child: EntryRow(entry: widget.entries[i])),
              ],
            ]),
          ),
        ),
    ]);
  }
}

class _Fresh extends StatelessWidget {
  const _Fresh({required this.fresh, required this.child});
  final bool fresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!fresh || Motion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.slow,
      curve: Motion.emphasized,
      builder: (_, t, child) => Align(
        alignment: Alignment.topCenter,
        heightFactor: t,
        child: Opacity(opacity: t, child: Transform.translate(offset: Offset(0, -Space.x3 * (1 - t)), child: child)),
      ),
      child: child,
    );
  }
}

/// Entry row: name, quiet meta, compact source badge, kcal. Swipe to delete.
class EntryRow extends StatelessWidget {
  const EntryRow({required this.entry, super.key});
  final MealEntryView entry;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final row = Material(
      color: c.surface1,
      child: InkWell(
        onTap: entry.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Space.touch + Space.x3),
          child: Padding(
            padding: Insets.hv(Space.x4, Space.x2 + 2),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    Flexible(child: Text(entry.name, style: FcType.body.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    if (entry.origin != null && entry.origin != FoodOrigin.verified) ...[Gap.h4, SourceBadge(entry.origin!, compact: true)],
                  ]),
                  if (entry.meta.isNotEmpty) Text(entry.meta, style: FcType.footnote.tabular.tint(c.textTertiary), maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
              Gap.h12,
              Text(CountUp.format(entry.kcal, 0), style: FcType.subhead.semibold.tabular.tint(c.textPrimary)),
            ]),
          ),
        ),
      ),
    );
    if (!entry.deletable || entry.onDelete == null) return row;
    return Dismissible(
      key: ValueKey('entry-${entry.id}'),
      direction: DismissDirection.endToStart,
      background: ColoredBox(
        color: c.loss,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: Insets.only(r: Space.x5),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(FcIcons.delete, color: Colors.white, size: Sizes.icon),
              Gap.h4,
              Text('Delete', style: FcType.subhead.semibold.tint(Colors.white)),
            ]),
          ),
        ),
      ),
      onDismissed: (_) {
        Haptics.light();
        entry.onDelete!();
      },
      child: Semantics(
        customSemanticsActions: {const CustomSemanticsAction(label: 'Delete'): entry.onDelete!},
        child: row,
      ),
    );
  }
}

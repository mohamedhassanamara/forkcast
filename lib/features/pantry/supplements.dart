import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/supplement_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/nutrients/nutrient_targets.dart';
import 'package:forkcast/features/pantry/supplement_screen.dart';
import 'package:material_ui/material_ui.dart';

/// "the upper limit of 350 mg from supplements".
String upperLimitText(NutrientTarget t) {
  final amount = '${Fmt.nutrient(t.key, t.ul)}${t.key == NutrientKeys.folate ? ' folic acid' : ''}';
  return 'the upper limit of $amount${t.ulAppliesToFood ? '' : ' from supplements'}';
}

/// One tap takes a dose, with undo. Says so when it goes past an upper limit.
Future<void> takeSupplement(BuildContext context, WidgetRef ref, Supplement s) async {
  final repo = ref.read(supplementRepoProvider);
  final app = ref.read(appActionsProvider);
  final toast = Toaster.of(context);
  final d = ref.read(dashboardProvider).value;
  final id = await repo.take(s, ref.read(clockProvider)());
  app.changed();
  Haptics.success();
  Sounds.play(Sfx.plate);
  NutrientTarget? over;
  if (d != null) {
    final after = NutrientTotals.of(
      d.summary.entries.map((e) => e.nutrients),
      supplements: [...d.summary.supplements.map((e) => e.nutrients), s.nutrients],
    );
    over = s.nutrients.keys.map((k) => d.nutrientTargets[k]).nonNulls.where((t) => t.exceedsUl(after)).firstOrNull;
  }
  toast.show(
    over == null ? 'Took ${s.name}' : 'Took ${s.name}. Over today’s limit for ${NutrientCatalog.byKey[over.key]!.name}.',
    icon: over == null ? FcIcons.check : FcIcons.warning,
    action: 'Undo',
    onAction: () => unawaited(repo.remove(id).then((_) => app.changed())),
  );
}

Future<void> openSupplement(BuildContext context, {int? id, String? nutrientKey}) =>
    Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => SupplementScreen(id: id, nutrientKey: nutrientKey)));

/// Pantry: today's supplements in one line. A tap takes one; one already
/// taken opens the list instead, so a dose is never doubled by accident.
class SupplementStrip extends ConsumerWidget {
  const SupplementStrip({required this.dash, super.key});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final list = dash.supplements;
    final taken = {for (final e in dash.summary.supplements) e.supplementId};
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (list.isNotEmpty)
        Pressable(
          key: const Key('supplements-open'),
          onTap: () => unawaited(showSupplementsSheet(context)),
          semanticLabel: 'Your supplements. ${list.where((s) => taken.contains(s.id)).length} of ${list.length} taken today',
          child: SizedBox(
            height: Space.touch,
            child: Row(children: [
              Expanded(child: Text('Supplements', style: FcType.headline.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis)),
              Icon(FcIcons.chevron, size: Sizes.iconSmall, color: c.textTertiary),
            ]),
          ),
        ),
      SizedBox(
        height: Space.touch * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.8),
        child: ListView(scrollDirection: Axis.horizontal, clipBehavior: Clip.none, children: [
          for (final s in list)
            Padding(
              padding: Insets.only(r: Space.x2),
              child: FcChoiceChip(
                key: Key('supplement-chip-${s.id}'),
                label: taken.contains(s.id) ? '${s.name}, taken' : 'Take ${s.name}',
                icon: taken.contains(s.id) ? FcIcons.check : FcIcons.pill,
                selected: taken.contains(s.id),
                onTap: () => unawaited(taken.contains(s.id) ? showSupplementsSheet(context) : takeSupplement(context, ref, s)),
              ),
            ),
          FcChoiceChip(
            key: const Key('supplement-add'),
            label: list.isEmpty ? 'Add a supplement you take' : 'Add',
            icon: FcIcons.add,
            selected: false,
            onTap: () => unawaited(openSupplement(context)),
          ),
        ]),
      ),
    ]);
  }
}

/// One supplement: what it gives, take a dose, take it back.
class SupplementRow extends ConsumerWidget {
  const SupplementRow({required this.supplement, required this.dash, super.key, this.nutrientKey});
  final Supplement supplement;
  final Dashboard dash;

  /// Inside a jar: show what it adds to this one.
  final String? nutrientKey;

  static String contents(NutrientMap m) {
    final keys = [for (final n in NutrientCatalog.micros) if ((m[n.key] ?? 0) > 0) n];
    final shown = [for (final n in keys.take(3)) '${n.shortName} ${Fmt.nutrient(n.key, m[n.key])}'].join(', ');
    return keys.length > 3 ? '$shown and ${keys.length - 3} more' : shown;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final s = supplement;
    final doses = [for (final e in dash.summary.supplements) if (e.supplementId == s.id) e];
    final key = nutrientKey;
    final gives = key == null ? contents(s.nutrients) : '+${Fmt.nutrient(key, s.nutrients[key])}';
    final when = doses.isEmpty ? '' : ' · ${doses.length > 1 ? '${doses.length} taken, last' : 'taken'} at ${Fmt.time(doses.last.at)}';
    return Row(children: [
      Expanded(
        child: Pressable(
          onTap: () => unawaited(openSupplement(context, id: s.id)),
          semanticLabel: '${s.name}, $gives$when. Edit',
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Space.touch + Space.x2),
            child: Row(children: [
              SizedBox(width: Space.touch, child: Icon(FcIcons.pill, size: Sizes.icon + 2, color: c.textSecondary)),
              Gap.h12,
              Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.name, style: FcType.body.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text('$gives$when', style: FcType.footnote.tabular.tint(c.textSecondary)),
                ]),
              ),
            ]),
          ),
        ),
      ),
      if (doses.isNotEmpty)
        FcIconButton(
          key: Key('supplement-untake-${s.id}'),
          icon: FcIcons.remove,
          label: 'Take back the last dose of ${s.name}',
          filled: true,
          onPressed: () {
            Haptics.tap();
            unawaited(ref.read(supplementRepoProvider).remove(doses.last.id).then((_) => ref.read(appActionsProvider).changed()));
          },
        ),
      FcIconButton(
        key: Key('supplement-take-${s.id}'),
        icon: FcIcons.add,
        label: doses.isEmpty ? 'Take ${s.name}' : 'Take another ${s.name}',
        filled: true,
        onPressed: () => unawaited(takeSupplement(context, ref, s)),
      ),
    ]);
  }
}

Future<void> showSupplementsSheet(BuildContext context) => showFcSheet<void>(context, builder: (_) => const _SupplementsSheet());

class _SupplementsSheet extends ConsumerWidget {
  const _SupplementsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dashboardProvider).value;
    if (d == null) return const SizedBox.shrink();
    final totals = d.summary.totals;
    final over = [for (final k in totals.supplements.keys) if (d.nutrientTargets[k] case final t? when t.exceedsUl(totals)) t];
    return SheetScaffold(
      title: 'Your supplements',
      subtitle: 'The plus takes one dose now. Tap a name to change it.',
      footer: FcButton.secondary(label: 'Add a supplement', icon: FcIcons.add, onPressed: () => unawaited(openSupplement(context))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final s in d.supplements) SupplementRow(supplement: s, dash: d),
        for (final t in over) ...[
          Gap.v8,
          Text('${NutrientCatalog.byKey[t.key]!.name}: today is above ${upperLimitText(t)}.', style: FcType.footnote.tint(context.fc.warning)),
        ],
      ]),
    );
  }
}

/// In a jar: the supplements that fill it, and a way to add one.
class JarSupplements extends StatelessWidget {
  const JarSupplements({required this.dash, required this.nutrientKey, super.key});
  final Dashboard dash;
  final String nutrientKey;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final t = dash.nutrientTargets[nutrientKey];
    final name = NutrientCatalog.byKey[nutrientKey]!.name;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (t != null && t.exceedsUl(dash.summary.totals)) ...[
        Text('Today is above ${upperLimitText(t)}.', style: FcType.subhead.tint(c.warning)),
        Gap.v12,
      ],
      Text('Supplements', style: FcType.headline.tint(c.textPrimary)),
      for (final s in dash.supplements)
        if ((s.nutrients[nutrientKey] ?? 0) > 0) SupplementRow(supplement: s, dash: dash, nutrientKey: nutrientKey),
      Align(
        alignment: Alignment.centerLeft,
        child: FcButton.tertiary(
          key: const Key('jar-add-supplement'),
          label: 'Add a supplement with $name',
          icon: FcIcons.add,
          onPressed: () => unawaited(openSupplement(context, nutrientKey: nutrientKey)),
        ),
      ),
    ]);
  }
}

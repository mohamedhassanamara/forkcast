import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';
import 'package:forkcast/domain/engine/gap_fixer.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

/// One clear recommendation in one line, with "Why" for the engine's reasoning.
class CoachCard extends StatelessWidget {
  const CoachCard({required this.dash, super.key});
  final Dashboard dash;

  static Color stateColor(ForkcastColors c, DriftState s) => switch (s) {
    DriftState.onTrack => c.win,
    DriftState.plateau ||
    DriftState.driftingSlow ||
    DriftState.driftingFast => c.warning,
    DriftState.driftingWrongWay || DriftState.adherenceProblem => c.loss,
    DriftState.insufficientData => c.textTertiary,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final d = dash;
    final advice = [...d.advice]
      ..sort((a, b) => b.priority.compareTo(a.priority));
    final top = advice.isEmpty ? null : advice.first;
    return FcCard(
      onTap: () => showCoachSheet(context, d),
      semanticLabel: 'Coach: ${top?.title ?? d.drift.reason}. Tap for why.',
      child: Row(
        children: [
          Container(
            width: Space.x10,
            height: Space.x10,
            decoration: BoxDecoration(
              color: c.surface2,
              borderRadius: Radii.chipR,
            ),
            alignment: Alignment.center,
            child: Icon(
              FcIcons.sparkle,
              size: Sizes.icon - 2,
              color: c.textPrimary,
            ),
          ),
          Gap.h12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Coach', style: FcType.footnote.tint(c.textSecondary)),
                    Gap.h8,
                    Container(
                      width: Space.x2 - 2,
                      height: Space.x2 - 2,
                      decoration: BoxDecoration(
                        color: stateColor(c, d.drift.state),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Gap.h4,
                    Flexible(
                      child: Text(
                        d.drift.state.label,
                        style: FcType.footnote.tint(c.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Gap.v4,
                Text(
                  top?.title ?? d.drift.reason,
                  style: FcType.headline.tint(c.textPrimary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Gap.h8,
          Text('Why', style: FcType.subhead.semibold.tint(c.accent)),
        ],
      ),
    );
  }
}

Future<void> showCoachSheet(BuildContext context, Dashboard d) {
  final advice = [...d.advice]
    ..sort((a, b) => b.priority.compareTo(a.priority));
  return showFcSheet<void>(
    context,
    builder: (context) {
      final c = context.fc;
      Widget para(String s) => Padding(
        padding: Insets.only(b: Space.x3),
        child: Text(s, style: FcType.subhead.tint(c.textSecondary)),
      );
      return SheetScaffold(
        title: advice.isEmpty ? d.drift.state.label : advice.first.title,
        subtitle: advice.isEmpty ? null : advice.first.why,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Gap.v8,
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Estimated TDEE',
                    value: Fmt.number(d.tdee.tdee),
                    sub: '${d.tdee.confidence.name} confidence',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Next check-in',
                    value: '${d.nextCheckInDays} d',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Step goal',
                    value: Fmt.number(d.stepGoal),
                  ),
                ),
              ],
            ),
            Gap.v24,
            Text(
              'Why the engine thinks this',
              style: FcType.headline.tint(c.textPrimary),
            ),
            Gap.v8,
            para(d.drift.reason),
            para(d.tdee.reason),
            if (d.tdeeExplanation != null) para(d.tdeeExplanation!),
            if (advice.length > 1) ...[
              Gap.v8,
              Text(
                'Also worth trying',
                style: FcType.headline.tint(c.textPrimary),
              ),
              Gap.v8,
              for (final a in advice.skip(1)) ...[
                Text(
                  a.title,
                  style: FcType.subhead.semibold.tint(c.textPrimary),
                ),
                para(a.why),
              ],
            ],
            for (final n in d.targets.notes) para(n),
          ],
        ),
      );
    },
  );
}

/// Micronutrients with the largest gaps first, plus one-tap fixes.
class MicroStrip extends ConsumerWidget {
  const MicroStrip({required this.dash, super.key});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final all = NutrientCatalog.codex
        .where((n) => dash.nutrientTargets.containsKey(n.key))
        .toList();
    final minerals = all
        .where((n) => n.category == NutrientCategory.mineral)
        .toList();
    final vitamins = all
        .where((n) => n.category == NutrientCategory.vitamin)
        .toList();
    Color hue(Nutrient n) {
      final mi = minerals.indexOf(n);
      if (mi >= 0) return c.mineral(mi, minerals.length);
      final vi = vitamins.indexOf(n);
      if (vi >= 0) return c.vitamin(vi, vitamins.length);
      return c.fiber;
    }

    double ratio(Nutrient n) =>
        (dash.nutrientScore.ratios[n.key] ?? 0).clamp(0.0, 1.0);
    final sorted = [...all]..sort((a, b) => ratio(a).compareTo(ratio(b)));
    final fiberTarget = dash.targets.fiberG;
    final fiber = dash.summary.totals.get(NutrientKeys.fiber);
    final gaps = dash.dayClosed
        ? const <NutrientGap>[]
        : dash.gaps.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          'Micronutrients',
          trailing: 'Score ${dash.nutrientScore.score.round()}',
          padding: Insets.none,
        ),
        Gap.v4,
        Text(
          'Biggest gaps first · tap for the full table',
          style: FcType.footnote.tint(c.textTertiary),
        ),
        Gap.v12,
        SizedBox(
          height: Space.x10 * 2 + Space.x2,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              Pressable(
                onTap: () =>
                    showNutrientTable(context, dash.summary.totals, dash),
                semanticLabel: 'Open nutrient table',
                child: Row(
                  children: [
                    if (fiberTarget > 0)
                      NutrientChip(
                        label: 'Fiber',
                        ratio: fiber / fiberTarget,
                        color: c.fiber,
                        completeness: dash.summary.totals.completeness(
                          NutrientKeys.fiber,
                        ),
                      ),
                    for (final (i, n) in sorted.indexed)
                      TourAnchor(
                        target: TourTarget.todayMicroChip,
                        enabled: i == 0,
                        child: NutrientChip(
                          label: n.shortName,
                          ratio: ratio(n),
                          color: hue(n),
                          completeness: dash.summary.totals.completeness(n.key),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        for (final (i, g) in gaps.indexed) ...[
          Gap.v12,
          TourAnchor(
            target: TourTarget.todayGapFix,
            enabled: i == 0,
            child: _GapFix(gap: g, day: dash.today),
          ),
        ],
      ],
    );
  }
}

/// "Vitamin D 18 %: + 35 g smoked salmon" quick-log chips.
class _GapFix extends ConsumerWidget {
  const _GapFix({required this.gap, required this.day});
  final NutrientGap gap;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final g = gap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${NutrientCatalog.byKey[g.key]!.name} is at ${Fmt.pct(g.ratio)}. Close it with:',
          style: FcType.footnote.tint(c.textSecondary),
        ),
        Gap.v4,
        Wrap(
          spacing: Space.x2,
          children: [
            for (final s in g.suggestions.take(3))
              Tooltip(
                message:
                    'Adds ${Fmt.nutrient(g.key, s.amount)} for ${s.kcal.round()} kcal',
                child: FcChoiceChip(
                  label: '${s.grams.round()} g ${s.name}',
                  icon: FcIcons.add,
                  selected: false,
                  onTap: () async {
                    final per100 = await ref
                        .read(foodRepoProvider)
                        .per100(s.foodId);
                    final now = ref.read(clockProvider)();
                    await ref
                        .read(logRepoProvider)
                        .add(
                          LogDraft(
                            name: s.name,
                            slot: MealSlot.fromTime(now),
                            eatenAt: DateTime(
                              day.year,
                              day.month,
                              day.day,
                              now.hour,
                              now.minute,
                            ),
                            grams: s.grams,
                            nutrients: NutrientMath.scalePer100(
                              per100,
                              s.grams,
                            ),
                            foodId: s.foodId,
                          ),
                        );
                    ref.read(appActionsProvider).changed();
                    Haptics.success();
                    if (context.mounted) {
                      showToast(
                        context,
                        'Logged ${s.grams.round()} g ${s.name}',
                        icon: FcIcons.check,
                      );
                    }
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Kept for callers that showed the gap fixer on its own.
class GapFixerCard extends StatelessWidget {
  const GapFixerCard({required this.gaps, required this.day, super.key});
  final List<NutrientGap> gaps;
  final DateTime day;
  @override
  Widget build(BuildContext context) => Column(
    children: [for (final g in gaps.take(3)) _GapFix(gap: g, day: day)],
  );
}

/// Full nutrient table vs targets (unknown shown as "—" with coverage).
Future<void> showNutrientTable(
  BuildContext context,
  NutrientTotals totals,
  Dashboard dash,
) => showFcSheet<void>(
  context,
  builder: (context) {
    final c = context.fc;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: Insets.sheet,
        children: [
          Text('Nutrients today', style: FcType.title2.tint(c.textPrimary)),
          Gap.v4,
          Text(
            'Coverage shows how many logged items reported each nutrient. Unknown values are never counted as zero.',
            style: FcType.footnote.tint(c.textSecondary),
          ),
          for (final cat in NutrientCategory.values)
            if (NutrientCatalog.all.any((x) => x.category == cat)) ...[
              Gap.v24,
              Text(
                _catLabel(cat).toUpperCase(),
                style: FcType.footnote.semibold.tint(c.textTertiary),
              ),
              Gap.v4,
              for (final n in NutrientCatalog.all.where(
                (x) => x.category == cat,
              ))
                _NutrientRow(
                  nutrient: n,
                  value: totals.knownCount(n.key) == 0
                      ? null
                      : totals.get(n.key),
                  coverage: totals.completeness(n.key),
                  target: dash.nutrientTargets[n.key]?.value,
                  ul: dash.nutrientTargets[n.key]?.ul,
                  limit: n.targetType == TargetType.limit,
                ),
            ],
        ],
      ),
    );
  },
);

String _catLabel(NutrientCategory c) => switch (c) {
  NutrientCategory.energy => 'Energy',
  NutrientCategory.macro => 'Macronutrients',
  NutrientCategory.mineral => 'Minerals',
  NutrientCategory.vitamin => 'Vitamins',
  NutrientCategory.other => 'Other',
};

class _NutrientRow extends StatelessWidget {
  const _NutrientRow({
    required this.nutrient,
    required this.value,
    required this.coverage,
    required this.target,
    required this.ul,
    required this.limit,
  });
  final Nutrient nutrient;
  final double? value;
  final double coverage;
  final double? target;
  final double? ul;
  final bool limit;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final r = target == null || target == 0 || value == null
        ? null
        : value! / target!;
    final over = limit && r != null && r > 1;
    return Padding(
      padding: Insets.v(Space.x2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  nutrient.name,
                  style: FcType.subhead.tint(c.textPrimary),
                ),
              ),
              Text(
                Fmt.nutrient(nutrient.key, value),
                style: FcType.subhead.semibold.tabular.tint(
                  value == null ? c.textTertiary : c.textPrimary,
                ),
              ),
              if (target != null)
                Text(
                  ' / ${Fmt.nutrient(nutrient.key, target)}${limit ? ' max' : ''}',
                  style: FcType.footnote.tabular.tint(c.textTertiary),
                ),
            ],
          ),
          if (r != null) ...[
            Gap.v4,
            FcProgressBar(
              value: r,
              height: Space.x1,
              color: over
                  ? c.loss
                  : r >= 1
                  ? c.win
                  : c.textSecondary,
            ),
          ],
          if (coverage < 1 && value != null)
            Text(
              '${Fmt.pct(coverage)} of items reported this',
              style: FcType.caption.tint(c.textTertiary),
            ),
          if (ul != null && value != null && value! > ul!)
            Text(
              'Above the upper limit (${Fmt.nutrient(nutrient.key, ul)})',
              style: FcType.caption.tint(c.warning),
            ),
        ],
      ),
    );
  }
}

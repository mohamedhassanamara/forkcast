import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';
import 'package:forkcast/domain/engine/gap_fixer.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:material_ui/material_ui.dart';

/// One clear recommendation with its "why", plus the engine state.
class CoachCard extends StatefulWidget {
  const CoachCard({required this.dash, super.key});
  final Dashboard dash;

  @override
  State<CoachCard> createState() => _CoachCardState();
}

class _CoachCardState extends State<CoachCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final d = widget.dash;
    final advice = [...d.advice]..sort((a, b) => b.priority.compareTo(a.priority));
    final top = advice.isEmpty ? null : advice.first;
    final stateColor = switch (d.drift.state) {
      DriftState.onTrack => FcColors.win,
      DriftState.plateau || DriftState.driftingSlow || DriftState.driftingFast => FcColors.gold,
      DriftState.driftingWrongWay || DriftState.adherenceProblem => FcColors.loss,
      DriftState.insufficientData => t.colorScheme.onSurfaceVariant,
    };
    return SectionCard(
      title: 'Coach',
      icon: Icons.assistant_outlined,
      trailing: Pill(d.drift.state.label, color: stateColor),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (top != null) ...[
          Text(top.title, style: t.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(top.why, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ] else
          Text(d.drift.reason, style: t.textTheme.bodyMedium),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 6, children: [
          Pill('TDEE ${Fmt.number(d.tdee.tdee)} · ${d.tdee.confidence.name}', color: t.colorScheme.secondary),
          Pill('Check-in in ${d.nextCheckInDays} d', color: t.colorScheme.secondary),
          Pill('Steps goal ${Fmt.number(d.stepGoal)}', color: t.colorScheme.secondary),
        ]),
        if (_expanded) ...[
          const SizedBox(height: 12),
          Text('Why the engine thinks this', style: t.textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(d.drift.reason, style: t.textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(d.tdee.reason, style: t.textTheme.bodySmall),
          if (d.tdeeExplanation != null) ...[const SizedBox(height: 4), Text(d.tdeeExplanation!, style: t.textTheme.bodySmall)],
          for (final a in advice.skip(1)) ...[
            const SizedBox(height: 8),
            Text('• ${a.title}', style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            Text(a.why, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ],
          for (final n in d.targets.notes) ...[const SizedBox(height: 4), Text('• $n', style: t.textTheme.bodySmall)],
        ],
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(onPressed: () => setState(() => _expanded = !_expanded), child: Text(_expanded ? 'Less' : 'Why?')),
        ),
      ]),
    );
  }
}

/// Smallest food additions that close today's nutrient gaps.
class GapFixerCard extends ConsumerWidget {
  const GapFixerCard({required this.gaps, required this.day, super.key});
  final List<NutrientGap> gaps;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    return SectionCard(
      title: 'Gap fixer',
      icon: Icons.healing_outlined,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final g in gaps.take(3)) ...[
          Text('${NutrientCatalog.byKey[g.key]!.name}: ${Fmt.pct(g.ratio)} of target', style: t.textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 6, children: [
            for (final s in g.suggestions.take(3))
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: Text('${s.grams.round()} g ${s.name}'),
                tooltip: 'Adds ${Fmt.nutrient(g.key, s.amount)} for ${s.kcal.round()} kcal',
                onPressed: () async {
                  final per100 = await ref.read(foodRepoProvider).per100(s.foodId);
                  final now = ref.read(clockProvider)();
                  await ref.read(logRepoProvider).add(LogDraft(
                        name: s.name,
                        slot: MealSlot.fromTime(now),
                        eatenAt: DateTime(day.year, day.month, day.day, now.hour, now.minute),
                        grams: s.grams,
                        nutrients: NutrientMath.scalePer100(per100, s.grams),
                        foodId: s.foodId,
                      ));
                  ref.read(appActionsProvider).changed();
                  if (context.mounted) showSnack(context, 'Logged ${s.grams.round()} g ${s.name}');
                },
              ),
          ]),
          const SizedBox(height: 12),
        ],
      ]),
    );
  }
}

/// Horizontal strip of key micronutrients (tap for the full table).
class MicroStrip extends StatelessWidget {
  const MicroStrip({required this.dash, super.key});
  final Dashboard dash;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final keys = NutrientCatalog.codex.map((n) => n.key).where(dash.nutrientTargets.containsKey).toList();
    return SectionCard(
      title: 'Micronutrients',
      icon: Icons.blur_on,
      trailing: Text('Score ${dash.nutrientScore.score.round()}', style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary)),
      onTap: () => showNutrientTable(context, dash.summary.totals, dash),
      child: SizedBox(
        height: 76,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: keys.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (_, i) {
            final k = keys[i];
            final r = (dash.nutrientScore.ratios[k] ?? 0).clamp(0.0, 1.0);
            final known = dash.summary.totals.completeness(k);
            final n = NutrientCatalog.byKey[k]!;
            return Semantics(
              label: '${n.name} ${Fmt.pct(r)} of target',
              excludeSemantics: true,
              child: Column(children: [
                SizedBox.square(
                  dimension: 46,
                  child: Stack(alignment: Alignment.center, children: [
                    CircularProgressIndicator(
                      value: r,
                      strokeWidth: 5,
                      backgroundColor: t.colorScheme.surfaceContainerHighest,
                      color: r >= 1 ? FcColors.win : t.colorScheme.primary.withValues(alpha: 0.5 + 0.5 * known),
                    ),
                    Text('${(r * 100).round()}', style: t.textTheme.labelSmall),
                  ]),
                ),
                const SizedBox(height: 6),
                Text(n.shortName, style: t.textTheme.labelSmall),
              ]),
            );
          },
        ),
      ),
    );
  }
}

/// Full nutrient table vs targets (unknown shown as "—" with coverage).
Future<void> showNutrientTable(BuildContext context, NutrientTotals totals, Dashboard dash) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final t = Theme.of(context);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          builder: (_, controller) => ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Text('Nutrients today', style: t.textTheme.titleLarge),
              Text(
                'Coverage shows how many logged items reported each nutrient. Unknown values are never counted as zero.',
                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              for (final cat in NutrientCategory.values) ...[
                for (final n in NutrientCatalog.all.where((x) => x.category == cat))
                  _NutrientRow(nutrient: n, value: totals.knownCount(n.key) == 0 ? null : totals.get(n.key), coverage: totals.completeness(n.key), target: dash.nutrientTargets[n.key]?.value, ul: dash.nutrientTargets[n.key]?.ul, limit: n.targetType == TargetType.limit),
              ],
            ],
          ),
        );
      },
    );

class _NutrientRow extends StatelessWidget {
  const _NutrientRow({required this.nutrient, required this.value, required this.coverage, required this.target, required this.ul, required this.limit});
  final Nutrient nutrient;
  final double? value;
  final double coverage;
  final double? target;
  final double? ul;
  final bool limit;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final r = target == null || target == 0 || value == null ? null : value! / target!;
    final over = limit && r != null && r > 1;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(nutrient.name)),
          Text(Fmt.nutrient(nutrient.key, value), style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          if (target != null) Text(' / ${Fmt.nutrient(nutrient.key, target)}${limit ? ' max' : ''}', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ]),
        if (r != null) ...[
          const SizedBox(height: 4),
          ThinBar(value: r, height: 5, color: over ? FcColors.loss : r >= 1 ? FcColors.win : null),
        ],
        if (coverage < 1 && value != null)
          Text('${Fmt.pct(coverage)} of items reported this', style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        if (ul != null && value != null && value! > ul!)
          Text('Above the upper limit (${Fmt.nutrient(nutrient.key, ul)})', style: t.textTheme.labelSmall?.copyWith(color: FcColors.loss)),
      ]),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:material_ui/material_ui.dart';

class WeeklyReviewScreen extends ConsumerWidget {
  const WeeklyReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final review = ref.watch(weeklyReviewProvider);
    final dash = ref.watch(dashboardProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly review')),
      body: switch (review) {
        AsyncData(value: final r?) when dash != null => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('${Fmt.shortDay(r.from)} – ${Fmt.shortDay(r.to)}', style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 8),
              _Verdict(verdict: r.verdict, record: '${r.record.w}W · ${r.record.d}D · ${r.record.l}L'),
              const SizedBox(height: 12),
              SectionCard(
                title: 'The numbers',
                child: Column(children: [
                  Row(children: [
                    Expanded(child: StatTile(label: 'Avg intake', value: Fmt.number(r.avgIntake), sub: 'target ${Fmt.number(r.avgTarget)}')),
                    Expanded(
                      child: StatTile(
                        label: 'Trend change',
                        value: r.trendStart == null || r.trendEnd == null
                            ? '—'
                            : dash.profile.hideWeight
                                ? '${((r.trendEnd! - r.trendStart!) / r.trendStart! * 100).toStringAsFixed(1)}%'
                                : Fmt.rate(r.trendEnd! - r.trendStart!, imperial: dash.profile.units == 'imperial').replaceAll('/wk', ''),
                      ),
                    ),
                    Expanded(child: StatTile(label: 'TDEE', value: r.tdeeEnd == null ? '—' : Fmt.number(r.tdeeEnd!), sub: r.tdeeStart == null ? null : 'was ${Fmt.number(r.tdeeStart!)}')),
                  ]),
                  if (r.weekdayAvg != null && r.weekendAvg != null) ...[
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: StatTile(label: 'Weekdays', value: Fmt.number(r.weekdayAvg!))),
                      Expanded(child: StatTile(label: 'Weekends', value: Fmt.number(r.weekendAvg!))),
                      Expanded(child: StatTile(label: 'Sleep', value: r.avgSleepMin == null ? '—' : '${(r.avgSleepMin! / 60).toStringAsFixed(1)} h')),
                    ]),
                  ],
                ]),
              ),
              const SizedBox(height: 12),
              if (r.topSources.isNotEmpty)
                SectionCard(
                  title: 'Top calorie sources',
                  child: Column(children: [
                    for (final s in r.topSources)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(children: [Expanded(child: Text(s.name)), Text(Fmt.kcal(s.kcal))]),
                      ),
                  ]),
                ),
              if (r.lowNutrients.isNotEmpty) ...[
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Often low',
                  child: Wrap(spacing: 8, runSpacing: 6, children: [
                    for (final (k, days) in r.lowNutrients) Pill('${NutrientCatalog.byKey[k]?.name ?? k} · $days d', color: FcColors.gold),
                  ]),
                ),
              ],
              const SizedBox(height: 12),
              SectionCard(
                title: 'Next week',
                icon: Icons.flag_outlined,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Target ${Fmt.kcal(r.nextTarget)} · ${Fmt.number(r.nextStepGoal)} steps/day', style: t.textTheme.titleMedium),
                  for (final n in r.notes) ...[const SizedBox(height: 8), Text('• $n')],
                ]),
              ),
            ],
          ),
        AsyncError(:final error) => Center(child: Text('$error')),
        AsyncData() => const EmptyState(art: EmptyArt.chart, title: 'Not enough data yet', message: 'Log and weigh in for a week to get your first review.'),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Verdict extends StatelessWidget {
  const _Verdict({required this.verdict, required this.record});
  final WeeklyVerdict verdict;
  final String record;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final (label, color, text) = switch (verdict) {
      WeeklyVerdict.win => ('Week won', FcColors.win, 'The trend moved toward your goal.'),
      WeeklyVerdict.draw => ('Week drawn', FcColors.draw, 'The trend held steady.'),
      WeeklyVerdict.loss => ('Week lost', FcColors.loss, 'The trend moved away from your goal. One week is noise — look at the pattern.'),
      WeeklyVerdict.unknown => ('Not enough data', t.colorScheme.onSurfaceVariant, 'Weigh in at least 3 times a week for a verdict.'),
    };
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withValues(alpha: 0.25), color.withValues(alpha: 0.05)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: t.textTheme.headlineSmall?.copyWith(color: color, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(text),
        const SizedBox(height: 8),
        Text('Days: $record', style: t.textTheme.labelLarge),
      ]),
    );
  }
}

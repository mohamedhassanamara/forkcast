import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:material_ui/material_ui.dart';

class WeeklyReviewScreen extends ConsumerWidget {
  const WeeklyReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final review = ref.watch(weeklyReviewProvider);
    final dash = ref.watch(dashboardProvider).value;
    return FcDetailPage(
      title: 'Weekly review',
      body: switch (review) {
        AsyncData(value: final r?) when dash != null => ListView(
            padding: Insets.screenList,
            children: [
              Gap.v8,
              Text('${Fmt.shortDay(r.from)} – ${Fmt.shortDay(r.to)}', style: FcType.footnote.semibold.tint(c.textSecondary)),
              Gap.v8,
              _Verdict(verdict: r.verdict),
              Gap.v16,
              RecordPills(w: r.record.w, d: r.record.d, l: r.record.l),
              Gap.v32,
              const SectionHeader('The numbers'),
              FcCard(
                padding: Insets.cardLoose,
                child: Column(children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                    Divider(height: Space.x8, color: c.border),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: StatTile(label: 'Weekdays', value: Fmt.number(r.weekdayAvg!))),
                      Expanded(child: StatTile(label: 'Weekends', value: Fmt.number(r.weekendAvg!))),
                      Expanded(child: StatTile(label: 'Sleep', value: r.avgSleepMin == null ? '—' : '${(r.avgSleepMin! / 60).toStringAsFixed(1)} h')),
                    ]),
                  ],
                ]),
              ),
              if (r.topSources.isNotEmpty) ...[
                Gap.v32,
                const SectionHeader('Top calorie sources'),
                FcCard(
                  child: Column(children: [
                    for (var i = 0; i < r.topSources.length; i++) ...[
                      if (i > 0) Divider(height: Space.x4, color: c.border),
                      Row(children: [
                        SizedBox(width: Space.x6, child: Text('${i + 1}', style: FcType.subhead.tabular.tint(c.textTertiary))),
                        Expanded(child: Text(r.topSources[i].name, style: FcType.subhead.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        Text(Fmt.kcal(r.topSources[i].kcal), style: FcType.subhead.semibold.tabular.tint(c.textPrimary)),
                      ]),
                    ],
                  ]),
                ),
              ],
              if (r.lowNutrients.isNotEmpty) ...[
                Gap.v32,
                const SectionHeader('Often low'),
                Wrap(spacing: Space.x2, runSpacing: Space.x2, children: [
                  for (final (k, days) in r.lowNutrients) FcTag('${NutrientCatalog.byKey[k]?.name ?? k} · $days d', color: c.warning),
                ]),
              ],
              Gap.v32,
              const SectionHeader('Next week'),
              FcCard(
                padding: Insets.cardLoose,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: StatTile(label: 'Daily target', value: Fmt.number(r.nextTarget), sub: 'kcal')),
                    Expanded(child: StatTile(label: 'Steps a day', value: Fmt.number(r.nextStepGoal))),
                  ]),
                  for (final n in r.notes) ...[Gap.v12, Text(n, style: FcType.subhead.tint(c.textSecondary))],
                ]),
              ),
            ],
          ),
        AsyncError(:final error) => EmptyState(art: EmptyArt.chart, title: 'Something went wrong', message: '$error'),
        AsyncData() => const Center(child: EmptyState(art: EmptyArt.chart, title: 'Not enough data yet', message: 'Log and weigh in for a week to get your first review.')),
        _ => ListView(padding: Insets.screenList, children: const [Gap.v16, Skeleton(), Gap.v16, Skeleton(height: Space.x10 * 4)]),
      },
    );
  }
}

class _Verdict extends StatelessWidget {
  const _Verdict({required this.verdict});
  final WeeklyVerdict verdict;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final (label, result, text) = switch (verdict) {
      WeeklyVerdict.win => ('Week won', MatchResult.win, 'The trend moved toward your goal.'),
      WeeklyVerdict.draw => ('Week drawn', MatchResult.draw, 'The trend held steady.'),
      WeeklyVerdict.loss => ('Week lost', MatchResult.loss, 'The trend moved away from your goal. One week is noise; look at the pattern.'),
      WeeklyVerdict.unknown => ('Not enough data', null, 'Weigh in at least 3 times a week for a verdict.'),
    };
    return Semantics(
      label: '$label. $text',
      excludeSemantics: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: FcType.displaySmall.tint(c.textPrimary)),
        Gap.v8,
        if (result != null) ...[MatchBadge(result, large: true), Gap.v12],
        Text(text, style: FcType.body.tint(c.textSecondary)),
      ]),
    );
  }
}

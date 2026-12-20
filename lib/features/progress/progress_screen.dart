import 'dart:async';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';
import 'package:forkcast/domain/engine/tdee.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/progress/weekly_review_screen.dart';
import 'package:forkcast/features/today/weight_sheet.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/features/tour/tour_content.dart';
import 'package:forkcast/features/tour/tour_entry.dart';
import 'package:material_ui/material_ui.dart';

/// Daily intake summaries for the charts (last 90 days).
final historyProvider = FutureProvider<Map<int, DaySummary>>((ref) async {
  ref.watch(dataVersionProvider);
  final today = dayOf(ref.read(clockProvider)());
  return ref.read(logRepoProvider).summaries(addDays(today, -90), today);
});

enum _Range {
  d7('7D', 7),
  d30('30D', 30),
  d90('90D', 90),
  all('All', 100000);

  const _Range(this.label, this.days);
  final String label;
  final int days;
}

/// Display band around the TDEE estimate, from the engine's confidence.
/// Presentation only: the engine itself works with the point estimate.
double _tdeeBand(Confidence c) => switch (c) {
      Confidence.high => 100,
      Confidence.medium => 200,
      Confidence.low => 350,
    };

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});
  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  _Range _range = _Range.d30;

  @override
  Widget build(BuildContext context) {
    final dash = ref.watch(dashboardProvider).value;
    final history = ref.watch(historyProvider).value ?? const {};
    if (dash == null) {
      return LargeTitlePage(
        title: 'Progress',
        slivers: [
          SliverPadding(
            padding: Insets.screenList,
            sliver: SliverList.list(children: const [Skeleton(height: Space.x10 * 7), Gap.v16, Skeleton(height: Space.x10 * 5)]),
          ),
        ],
      );
    }
    final c = context.fc;
    final imperial = dash.profile.units == 'imperial';
    final hide = dash.profile.hideWeight;
    return LargeTitlePage(
      title: 'Progress',
      actions: const [TourHelpButton(TourHelpTopic.progress)],
      onRefresh: () => ref.read(appActionsProvider).foreground(),
      slivers: [
        SliverPadding(
          padding: Insets.screenList,
          sliver: SliverList.list(children: [
            if (dash.trend.isEmpty)
              FcCard(
                child: EmptyState(
                  art: EmptyArt.scale,
                  title: 'No weigh-ins yet',
                  message: 'Weigh in a few mornings a week. The trend smooths out water swings.',
                  action: FcButton(label: 'Weigh in', expand: false, icon: FcIcons.scale, onPressed: () => unawaited(showWeightSheet(context, ref))),
                ),
              )
            else ...[
              _WeightHeader(dash: dash, imperial: imperial, hide: hide),
              Gap.v16,
              FcSegmented<_Range>(values: _Range.values, selected: _range, label: (r) => r.label, onChanged: (r) => setState(() => _range = r)),
              Gap.v16,
              TourAnchor(
                target: TourTarget.progressChart,
                child: SizedBox(height: Space.x10 * 5 + Space.x5, child: _WeightChart(dash: dash, days: _range.days, imperial: imperial, hide: hide)),
              ),
              Gap.v24,
              TourAnchor(target: TourTarget.progressStats, child: _WeightStats(dash: dash, imperial: imperial)),
            ],
            Gap.v32,
            const SectionHeader('Energy'),
            FcCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(spacing: Space.x4, runSpacing: Space.x1, children: [
                  _Legend(color: c.accent.withValues(alpha: 0.35), label: 'Intake'),
                  _Legend(color: c.textPrimary, label: 'Target', line: true),
                  _Legend(color: c.textSecondary, label: 'Estimated TDEE', line: true, dashed: true),
                ]),
                Gap.v16,
                SizedBox(height: Space.x10 * 4 + Space.x5, child: _EnergyChart(dash: dash, history: history)),
              ]),
            ),
            Gap.v16,
            TourAnchor(
              target: TourTarget.progressWeeklyReview,
              child: FcGroup(children: [
              FcRow(
                icon: FcIcons.calendar,
                title: 'Weekly review',
                subtitle: 'Verdict, intake vs target, top sources, next week',
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WeeklyReviewScreen())),
              ),
            ]),
            ),
            Gap.v32,
            const SectionHeader('Micronutrients', trailing: 'Last 14 days'),
            TourAnchor(target: TourTarget.progressHeatmap, child: FcCard(child: _Heatmap(dash: dash, history: history))),
            Gap.v32,
            const SectionHeader('Insights'),
            _Insights(dash: dash),
          ]),
        ),
      ],
    );
  }
}

class _WeightHeader extends StatelessWidget {
  const _WeightHeader({required this.dash, required this.imperial, required this.hide});
  final Dashboard dash;
  final bool imperial;
  final bool hide;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final latest = dash.trend.latest!;
    final unit = imperial ? 'lb' : 'kg';
    final v = imperial ? latest / kgPerLb : latest;
    final goal = dash.profile.goalWeightKg;
    return Semantics(
      label: hide ? 'Weight trend hidden' : 'Trend weight ${v.toStringAsFixed(1)} $unit',
      excludeSemantics: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Trend weight', style: FcType.footnote.tint(c.textSecondary)),
        Gap.v4,
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          if (hide)
            Text('Hidden', style: FcType.display.tint(c.textPrimary))
          else ...[
            CountUp(v, decimals: 1, style: FcType.display.tint(c.textPrimary)),
            Gap.h4,
            Text(unit, style: FcType.body.tint(c.textSecondary)),
          ],
          Gap.h8,
          Expanded(
            child: goal != null && !hide
                ? Text('Goal ${Fmt.weight(goal, imperial: imperial)}', textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: FcType.subhead.tabular.tint(c.textSecondary))
                : const SizedBox.shrink(),
          ),
        ]),
      ]),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, this.line = false, this.dashed = false});
  final Color color;
  final String label;
  final bool line;
  final bool dashed;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        if (line)
          SizedBox(
            width: Space.x4,
            height: Space.x2,
            child: Row(children: [
              for (var i = 0; i < (dashed ? 2 : 1); i++) ...[
                if (i > 0) const SizedBox(width: 2),
                Expanded(child: Container(height: 2, color: color)),
              ],
            ]),
          )
        else
          Container(width: Space.x2 + 2, height: Space.x2 + 2, decoration: BoxDecoration(color: color, borderRadius: Radii.circular(3))),
        Gap.h4,
        Text(label, style: FcType.caption.tint(context.fc.textSecondary)),
      ]);
}

class _WeightStats extends StatelessWidget {
  const _WeightStats({required this.dash, required this.imperial});
  final Dashboard dash;
  final bool imperial;

  @override
  Widget build(BuildContext context) {
    final p = dash.profile;
    final hide = p.hideWeight;
    final rate = dash.trend.rate(14, dash.today);
    final latest = dash.trend.latest!;
    final goal = p.goalWeightKg;
    var eta = '—';
    final r28 = dash.trend.rate(28, dash.today)?.kgPerWeek ?? rate?.kgPerWeek;
    if (goal != null && r28 != null) {
      final remaining = goal - latest;
      if (remaining.abs() < 0.3) {
        eta = 'At goal';
      } else if (r28 != 0 && remaining.sign == r28.sign) {
        final w = remaining / r28;
        final lo = (w / 1.25).round();
        final hi = (w / 0.75).round();
        eta = hi > 104 ? '> 2 years' : '$lo–$hi wk';
      } else {
        eta = 'Not converging';
      }
    }
    final pct = rate?.pctPerWeek;
    final band = _tdeeBand(dash.tdee.confidence);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: StatTile(
          label: 'Rate · 14 d',
          value: rate == null ? '—' : hide ? '${pct! >= 0 ? '+' : ''}${pct.toStringAsFixed(2)}%' : Fmt.rate(rate.kgPerWeek, imperial: imperial).replaceAll('/wk', ''),
          sub: rate == null ? null : 'per week',
        ),
      ),
      Gap.h12,
      Expanded(child: StatTile(label: 'Goal ETA', value: eta, sub: goal == null ? 'Set a goal weight' : 'range')),
      Gap.h12,
      Expanded(child: StatTile(label: 'TDEE', value: Fmt.number(dash.tdee.tdee), sub: '± ${band.round()} kcal · ${dash.tdee.confidence.name}')),
    ]);
  }
}

class _WeightChart extends StatelessWidget {
  const _WeightChart({required this.dash, required this.days, required this.imperial, required this.hide});
  final Dashboard dash;
  final int days;
  final bool imperial;
  final bool hide;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final from = addDays(dash.today, -days);
    final pts = dash.trend.points.where((p) => !p.day.isBefore(from)).toList();
    if (pts.isEmpty) return Center(child: Text('No weigh-ins in this range', style: FcType.subhead.tint(c.textSecondary)));
    final origin = pts.first.day;
    double conv(double kg) => imperial ? kg / kgPerLb : kg;
    final ys = [for (final p in pts) ...[conv(p.raw), conv(p.trend)]];
    final lo = ys.reduce(math.min);
    final hi = ys.reduce(math.max);
    final pad = math.max(0.5, (hi - lo) * 0.15);
    final span = math.max(1, daysBetween(origin, pts.last.day));
    final minY = lo - pad;
    final maxY = hi + pad;
    final yStep = _niceStep((maxY - minY) / 4);
    final xStep = math.max(1, (span / 4).ceil()).toDouble();
    final goal = dash.profile.goalWeightKg == null ? null : conv(dash.profile.goalWeightKg!);
    final bandHalf = imperial ? 0.5 / kgPerLb : 0.5;
    final showGoal = goal != null && goal + bandHalf >= minY && goal - bandHalf <= maxY;
    final label = FcType.caption.tabular.tint(c.textTertiary);
    return Semantics(
      label: 'Weight trend chart, ${pts.length} weigh-ins${showGoal ? ', goal band visible' : ''}',
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(drawVerticalLine: false, horizontalInterval: yStep, getDrawingHorizontalLine: (_) => FlLine(color: c.border, strokeWidth: Elevation.hairline)),
          borderData: FlBorderData(show: false),
          rangeAnnotations: RangeAnnotations(horizontalRangeAnnotations: [
            if (showGoal) HorizontalRangeAnnotation(y1: math.max(minY, goal - bandHalf), y2: math.min(maxY, goal + bandHalf), color: c.soft(c.win)),
          ]),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            leftTitles: const AxisTitles(),
            rightTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: !hide,
                reservedSize: Space.x8 + Space.x1,
                interval: yStep,
                getTitlesWidget: (v, m) {
                  final onGrid = ((v / yStep) - (v / yStep).round()).abs() < 1e-6;
                  if (!onGrid) return const SizedBox.shrink();
                  return SideTitleWidget(meta: m, child: Text(v.toStringAsFixed(yStep < 1 ? 1 : 0), style: label));
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: Space.x6,
                interval: xStep,
                getTitlesWidget: (v, m) {
                  if (v % xStep != 0) return const SizedBox.shrink();
                  return SideTitleWidget(meta: m, fitInside: SideTitleFitInsideData.fromTitleMeta(m), child: Text(Fmt.shortDay(addDays(origin, v.round())), style: label));
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            enabled: !hide,
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => c.textPrimary,
              // One item per spot (null hides the raw-dot tooltip), so no if-element.
              getTooltipItems: (spots) => [
                // ignore: prefer_if_elements_to_conditional_expressions
                for (final s in spots) s.barIndex == 1 ? LineTooltipItem('${s.y.toStringAsFixed(1)} ${imperial ? 'lb' : 'kg'}', FcType.footnote.semibold.tabular.tint(c.bg)) : null,
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [for (final p in pts) FlSpot(daysBetween(origin, p.day).toDouble(), conv(p.raw))],
              barWidth: 0,
              color: Colors.transparent,
              dotData: FlDotData(getDotPainter: (s, _, _, _) => FlDotCirclePainter(radius: 2.5, color: c.textTertiary.withValues(alpha: 0.55), strokeWidth: 0)),
            ),
            LineChartBarData(
              spots: [for (final p in pts) FlSpot(daysBetween(origin, p.day).toDouble(), conv(p.trend))],
              isCurved: true,
              curveSmoothness: 0.3,
              barWidth: 3,
              isStrokeCapRound: true,
              color: c.accent,
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
        duration: Motion.slow,
        curve: Motion.emphasized,
      ),
    );
  }
}

class _EnergyChart extends StatelessWidget {
  const _EnergyChart({required this.dash, required this.history});
  final Dashboard dash;
  final Map<int, DaySummary> history;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    const n = 28;
    final from = addDays(dash.today, -(n - 1));
    final snaps = {for (final s in dash.snapshots) s.date: s};
    final tdeeBy = {for (final e in dash.tdeeHistory) dateKey(e.day): e.tdee};
    double? targetOn(int k) {
      final keys = snaps.keys.where((x) => x <= k).toList();
      if (keys.isEmpty) return null;
      return snaps[keys.reduce(math.max)]!.targetKcal;
    }

    final groups = <BarChartGroupData>[];
    final target = <FlSpot>[];
    final tdee = <FlSpot>[];
    var maxY = 0.0;
    var anyIntake = false;
    for (var i = 0; i < n; i++) {
      final d = addDays(from, i);
      final k = dateKey(d);
      final kcal = history[k]?.kcal ?? 0;
      maxY = math.max(maxY, kcal);
      if (kcal > 0) anyIntake = true;
      groups.add(BarChartGroupData(x: i, barRods: [
        BarChartRodData(toY: kcal, color: c.accent.withValues(alpha: sameDay(d, dash.today) ? 0.2 : 0.35), width: Space.x1 + 2, borderRadius: Radii.circular(Space.x1 / 2)),
      ]));
      final tg = targetOn(k);
      if (tg != null) {
        target.add(FlSpot(i.toDouble(), tg));
        maxY = math.max(maxY, tg);
      }
      if (tdeeBy[k] != null) {
        tdee.add(FlSpot(i.toDouble(), tdeeBy[k]!));
        maxY = math.max(maxY, tdeeBy[k]!);
      }
    }
    if (!anyIntake) return Center(child: Text('Log a few days to see intake vs target.', style: FcType.subhead.tint(c.textSecondary)));
    final label = FcType.caption.tabular.tint(c.textTertiary);
    final titles = FlTitlesData(
      topTitles: const AxisTitles(),
      leftTitles: const AxisTitles(),
      rightTitles: AxisTitles(
        sideTitles: SideTitles(showTitles: true, reservedSize: Space.x8, interval: 1000, getTitlesWidget: (v, m) => v % 1000 != 0 ? const SizedBox.shrink() : SideTitleWidget(meta: m, child: Text(v == 0 ? '0' : '${(v / 1000).toStringAsFixed(0)}k', style: label))),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: Space.x6,
          getTitlesWidget: (v, m) => v.round() % 7 != 0
              ? const SizedBox.shrink()
              : SideTitleWidget(meta: m, fitInside: SideTitleFitInsideData.fromTitleMeta(m), child: Text(Fmt.shortDay(addDays(from, v.round())), style: label)),
        ),
      ),
    );
    final top = maxY * 1.1;
    return Semantics(
      label: 'Calorie intake for the last 28 days with target and estimated expenditure',
      child: Stack(children: [
        BarChart(BarChartData(
          maxY: top,
          minY: 0,
          barGroups: groups,
          titlesData: titles,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(drawVerticalLine: false, horizontalInterval: 1000, getDrawingHorizontalLine: (_) => FlLine(color: c.border, strokeWidth: Elevation.hairline)),
          barTouchData: const BarTouchData(enabled: false),
        )),
        IgnorePointer(
          child: LineChart(LineChartData(
            minX: -0.5,
            maxX: n - 0.5,
            minY: 0,
            maxY: top,
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              leftTitles: const AxisTitles(),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: Space.x8, getTitlesWidget: (_, m) => const SizedBox.shrink())),
              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: Space.x6, getTitlesWidget: (_, m) => const SizedBox.shrink())),
            ),
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            lineTouchData: const LineTouchData(enabled: false),
            lineBarsData: [
              LineChartBarData(spots: target, color: c.textPrimary, barWidth: 1.5, dotData: const FlDotData(show: false), isStepLineChart: true),
              LineChartBarData(spots: tdee, color: c.textSecondary, barWidth: 1.5, isCurved: true, dotData: const FlDotData(show: false), dashArray: const [4, 4]),
            ],
          )),
        ),
      ]),
    );
  }
}

class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.dash, required this.history});
  final Dashboard dash;
  final Map<int, DaySummary> history;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final keys = NutrientCatalog.codex.where((n) => (dash.nutrientTargets[n.key]?.value ?? 0) > 0).toList();
    final days = [for (var i = 13; i >= 0; i--) addDays(dash.today, -i)];
    Widget cell(double? r) => r == null
        ? DecoratedBox(decoration: BoxDecoration(borderRadius: Radii.circular(3), border: Border.all(color: c.border)))
        : DecoratedBox(decoration: BoxDecoration(color: c.heat(r), borderRadius: Radii.circular(3)));
    final small = FcType.caption.tint(c.textSecondary);
    return Column(children: [
      for (final n in keys)
        Padding(
          padding: Insets.v(1.5),
          child: Row(children: [
            SizedBox(width: Space.x10 + Space.x8, child: Text(n.shortName, style: small, overflow: TextOverflow.ellipsis)),
            for (final d in days)
              Expanded(
                child: Padding(
                  padding: Insets.h(1.5),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Builder(builder: (_) {
                      final s = history[dateKey(d)];
                      final known = s != null && s.totals.knownCount(n.key) > 0;
                      final r = known ? s.totals.get(n.key) / dash.nutrientTargets[n.key]!.value : null;
                      return Tooltip(message: '${n.name} ${Fmt.shortDay(d)}: ${r == null ? 'no data' : Fmt.pct(r)}', child: cell(r));
                    }),
                  ),
                ),
              ),
          ]),
        ),
      Gap.v12,
      Row(children: [
        SizedBox.square(dimension: Space.x3, child: cell(null)),
        Gap.h4,
        Text('No data', style: small),
        const Spacer(),
        Text('0%', style: small),
        Gap.h4,
        for (final r in [0.0, 0.33, 0.66, 1.0]) Padding(padding: Insets.h(1), child: SizedBox.square(dimension: Space.x3, child: cell(r))),
        Gap.h4,
        Text('Target', style: small),
      ]),
    ]);
  }
}

class _Insights extends StatelessWidget {
  const _Insights({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final stateColor = switch (dash.drift.state) {
      DriftState.onTrack => c.win,
      DriftState.plateau || DriftState.driftingSlow || DriftState.driftingFast => c.warning,
      DriftState.driftingWrongWay || DriftState.adherenceProblem => c.loss,
      DriftState.insufficientData => c.textSecondary,
    };
    return FcCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TourAnchor(target: TourTarget.progressTdee, child: _Insight(title: 'Estimated TDEE', value: '${Fmt.number(dash.tdee.tdee)} kcal', detail: dash.tdee.reason)),
        if (dash.tdeeExplanation != null) _Insight(title: 'Why it changed', detail: dash.tdeeExplanation!),
        TourAnchor(target: TourTarget.progressEngineState, child: _Insight(title: 'Engine state', tag: FcTag(dash.drift.state.label, color: stateColor), detail: dash.drift.reason)),
        if (dash.healthInputs.isEmpty)
          Text('Connect Apple Health to see sleep, resting heart rate and activity inputs here.', style: FcType.footnote.tint(c.textTertiary))
        else ...[
          Divider(height: Space.x6, color: c.border),
          Text('Health inputs', style: FcType.footnote.semibold.tint(c.textSecondary)),
          Gap.v8,
          for (final h in dash.healthInputs)
            Padding(
              padding: Insets.v(Space.x1),
              child: Row(children: [
                Expanded(child: Text(h.label, style: FcType.subhead.tint(c.textPrimary))),
                Flexible(child: Text(h.value, textAlign: TextAlign.right, style: FcType.subhead.semibold.tabular.tint(c.textPrimary))),
              ]),
            ),
        ],
      ]),
    );
  }
}

class _Insight extends StatelessWidget {
  const _Insight({required this.title, required this.detail, this.value, this.tag});
  final String title;
  final String? value;
  final Widget? tag;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Padding(
      padding: Insets.only(b: Space.x4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(title, style: FcType.subhead.semibold.tint(c.textPrimary))),
          if (value != null) Text(value!, style: FcType.subhead.semibold.tabular.tint(c.textPrimary)),
          ?tag,
        ]),
        Gap.v4,
        Text(detail, style: FcType.footnote.tint(c.textSecondary)),
      ]),
    );
  }
}

/// 0.1 / 0.2 / 0.25 / 0.5 / 1 / 2 / 5 … step close to [raw].
double _niceStep(double raw) {
  if (raw <= 0) return 1;
  final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  for (final m in const [1.0, 2.0, 2.5, 5.0, 10.0]) {
    if (raw <= m * mag) return m * mag;
  }
  return 10 * mag;
}

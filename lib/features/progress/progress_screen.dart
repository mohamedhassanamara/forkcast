import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/progress/weekly_review_screen.dart';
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

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});
  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  _Range _range = _Range.d30;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final dash = ref.watch(dashboardProvider).value;
    final history = ref.watch(historyProvider).value ?? const {};
    if (dash == null) return const Scaffold(body: SafeArea(child: Padding(padding: EdgeInsets.all(16), child: LoadingBlock(height: 300))));
    final imperial = dash.profile.units == 'imperial';
    final hide = dash.profile.hideWeight;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text('Progress', style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Weight trend',
              icon: Icons.show_chart,
              child: dash.trend.isEmpty
                  ? const EmptyState(art: EmptyArt.scale, title: 'No weigh-ins yet', message: 'Weigh in a few mornings a week. The trend line smooths out water swings.', compact: true)
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<_Range>(
                style: const ButtonStyle(visualDensity: VisualDensity.compact, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                showSelectedIcon: false,
                segments: [for (final r in _Range.values) ButtonSegment(value: r, label: Text(r.label, style: const TextStyle(fontSize: 11)))],
                selected: {_range},
                onSelectionChanged: (s) => setState(() => _range = s.first),
              ),
                      ),
                      const SizedBox(height: 12),
                      _WeightStats(dash: dash, imperial: imperial, hide: hide),
                      const SizedBox(height: 12),
                      SizedBox(height: 200, child: _WeightChart(dash: dash, days: _range.days, imperial: imperial, hide: hide)),
                    ]),
            ),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Energy',
              icon: Icons.local_fire_department_outlined,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Wrap(spacing: 12, children: [
                  _Legend(color: FcColors.ember, label: 'Intake'),
                  _Legend(color: FcColors.win, label: 'Target'),
                  _Legend(color: FcColors.violet, label: 'Estimated TDEE'),
                ]),
                const SizedBox(height: 10),
                SizedBox(height: 180, child: _EnergyChart(dash: dash, history: history)),
              ]),
            ),
            const SizedBox(height: 12),
            ListTile(
              tileColor: t.colorScheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              leading: const Icon(Icons.summarize_outlined),
              title: const Text('Weekly review'),
              subtitle: const Text('Verdict, intake vs target, top sources, next week’s plan'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WeeklyReviewScreen())),
            ),
            const SizedBox(height: 12),
            SectionCard(title: 'Micronutrients · last 14 days', icon: Icons.grid_on, child: _Heatmap(dash: dash, history: history)),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Insights',
              icon: Icons.insights,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Insight('Estimated TDEE', '${Fmt.number(dash.tdee.tdee)} kcal (${dash.tdee.confidence.name} confidence)', dash.tdee.reason),
                if (dash.tdeeExplanation != null) _Insight('Why it changed', '', dash.tdeeExplanation!),
                _Insight('Engine state', dash.drift.state.label, dash.drift.reason),
                if (dash.healthInputs.isEmpty)
                  Text('Connect Apple Health to see sleep, resting heart rate and activity inputs here.', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant))
                else ...[
                  const SizedBox(height: 8),
                  Text('Health inputs', style: t.textTheme.titleSmall),
                  for (final h in dash.healthInputs)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [
                        Expanded(child: Text(h.label)),
                        Flexible(child: Text(h.value, textAlign: TextAlign.right, style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
                      ]),
                    ),
                ],
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Insight extends StatelessWidget {
  const _Insight(this.title, this.value, this.detail);
  final String title;
  final String value;
  final String detail;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(title, style: t.textTheme.titleSmall)),
          if (value.isNotEmpty) Text(value, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.primary)),
        ]),
        Text(detail, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
      ]),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ]);
}

class _WeightStats extends StatelessWidget {
  const _WeightStats({required this.dash, required this.imperial, required this.hide});
  final Dashboard dash;
  final bool imperial;
  final bool hide;

  @override
  Widget build(BuildContext context) {
    final p = dash.profile;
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
    return Row(children: [
      Expanded(child: StatTile(label: 'Trend', value: hide ? '••' : Fmt.weight(latest, imperial: imperial))),
      const SizedBox(width: 12),
      Expanded(
        child: StatTile(
          label: 'Rate (14 d)',
          value: rate == null ? '—' : hide ? '${pct! >= 0 ? '+' : ''}${pct.toStringAsFixed(2)}%/wk' : Fmt.rate(rate.kgPerWeek, imperial: imperial),
          color: rate == null ? null : (p.goal == GoalType.gain ? rate.kgPerWeek >= 0 : rate.kgPerWeek <= 0) ? FcColors.win : FcColors.gold,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(child: StatTile(label: 'Goal ETA', value: eta)),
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
    final t = Theme.of(context);
    final from = addDays(dash.today, -days);
    final pts = dash.trend.points.where((p) => !p.day.isBefore(from)).toList();
    if (pts.isEmpty) return const Center(child: Text('No weigh-ins in this range'));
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
    return Semantics(
      label: 'Weight trend chart, ${pts.length} weigh-ins',
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(drawVerticalLine: false, horizontalInterval: yStep, getDrawingHorizontalLine: (_) => FlLine(color: t.colorScheme.outlineVariant.withValues(alpha: 0.4), strokeWidth: 1)),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: !hide,
                reservedSize: 40,
                interval: yStep,
                getTitlesWidget: (v, m) {
                  // fl_chart also labels the axis ends; skip them when off-grid.
                  final onGrid = ((v / yStep) - (v / yStep).round()).abs() < 1e-6;
                  if (!onGrid) return const SizedBox.shrink();
                  return SideTitleWidget(meta: m, child: Text(v.toStringAsFixed(yStep < 1 ? 1 : 0), style: t.textTheme.labelSmall));
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: xStep,
                getTitlesWidget: (v, m) {
                  // Skip the forced end label when it would crowd the last tick.
                  if (v % xStep != 0) return const SizedBox.shrink();
                  return SideTitleWidget(meta: m, fitInside: SideTitleFitInsideData.fromTitleMeta(m), child: Text(Fmt.shortDay(addDays(origin, v.round())), style: t.textTheme.labelSmall));
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(enabled: !hide),
          lineBarsData: [
            LineChartBarData(
              spots: [for (final p in pts) FlSpot(daysBetween(origin, p.day).toDouble(), conv(p.raw))],
              barWidth: 0,
              color: Colors.transparent,
              dotData: FlDotData(getDotPainter: (s, _, _, _) => FlDotCirclePainter(radius: 2.5, color: t.colorScheme.onSurfaceVariant.withValues(alpha: 0.6), strokeWidth: 0)),
            ),
            LineChartBarData(
              spots: [for (final p in pts) FlSpot(daysBetween(origin, p.day).toDouble(), conv(p.trend))],
              isCurved: true,
              barWidth: 3,
              color: t.colorScheme.primary,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(show: true, gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [t.colorScheme.primary.withValues(alpha: 0.25), Colors.transparent])),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 400),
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
    final t = Theme.of(context);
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
    for (var i = 0; i < n; i++) {
      final d = addDays(from, i);
      final k = dateKey(d);
      final kcal = history[k]?.kcal ?? 0;
      maxY = math.max(maxY, kcal);
      groups.add(BarChartGroupData(x: i, barRods: [BarChartRodData(toY: kcal, color: FcColors.ember.withValues(alpha: sameDay(d, dash.today) ? 0.5 : 0.9), width: 6, borderRadius: BorderRadius.circular(2))]));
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
    if (maxY == 0) return const Center(child: Text('Log a few days to see intake vs target.'));
    final titles = FlTitlesData(
      topTitles: const AxisTitles(),
      rightTitles: const AxisTitles(),
      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, interval: 1000, getTitlesWidget: (v, m) => SideTitleWidget(meta: m, child: Text('${(v / 1000).toStringAsFixed(0)}k', style: t.textTheme.labelSmall)))),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 22,
          // Bar charts label every group; keep one label a week.
          getTitlesWidget: (v, m) => v.round() % 7 != 0
              ? const SizedBox.shrink()
              : SideTitleWidget(meta: m, fitInside: SideTitleFitInsideData.fromTitleMeta(m), child: Text(Fmt.shortDay(addDays(from, v.round())), style: t.textTheme.labelSmall)),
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
          gridData: FlGridData(drawVerticalLine: false, horizontalInterval: 1000, getDrawingHorizontalLine: (_) => FlLine(color: t.colorScheme.outlineVariant.withValues(alpha: 0.4), strokeWidth: 1)),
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
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (_, m) => const SizedBox.shrink())),
              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 22, getTitlesWidget: (_, m) => const SizedBox.shrink())),
            ),
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            lineTouchData: const LineTouchData(enabled: false),
            lineBarsData: [
              LineChartBarData(spots: target, color: FcColors.win, barWidth: 2, dotData: const FlDotData(show: false), isStepLineChart: true),
              LineChartBarData(spots: tdee, color: FcColors.violet, barWidth: 2, isCurved: true, dotData: const FlDotData(show: false), dashArray: [5, 4]),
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
    final t = Theme.of(context);
    final keys = NutrientCatalog.codex.where((n) => (dash.nutrientTargets[n.key]?.value ?? 0) > 0).toList();
    final days = [for (var i = 13; i >= 0; i--) addDays(dash.today, -i)];
    Color cell(double? r) {
      if (r == null) return t.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5);
      if (r >= 1) return FcColors.win;
      if (r >= 0.66) return FcColors.win.withValues(alpha: 0.55);
      if (r >= 0.33) return FcColors.gold.withValues(alpha: 0.6);
      return FcColors.loss.withValues(alpha: 0.5);
    }

    return Column(children: [
      for (final n in keys)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 1.5),
          child: Row(children: [
            SizedBox(width: 64, child: Text(n.shortName, style: t.textTheme.labelSmall, overflow: TextOverflow.ellipsis)),
            for (final d in days)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Builder(builder: (_) {
                      final s = history[dateKey(d)];
                      final known = s != null && s.totals.knownCount(n.key) > 0;
                      final r = known ? s.totals.get(n.key) / dash.nutrientTargets[n.key]!.value : null;
                      return Tooltip(
                        message: '${n.name} ${Fmt.shortDay(d)}: ${r == null ? 'no data' : Fmt.pct(r)}',
                        child: DecoratedBox(decoration: BoxDecoration(color: cell(r), borderRadius: BorderRadius.circular(3))),
                      );
                    }),
                  ),
                ),
              ),
          ]),
        ),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        Text('< ⅓', style: t.textTheme.labelSmall),
        const SizedBox(width: 4),
        for (final r in [0.1, 0.4, 0.7, 1.0]) Container(width: 12, height: 12, margin: const EdgeInsets.symmetric(horizontal: 1), decoration: BoxDecoration(color: cell(r), borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4),
        Text('target', style: t.textTheme.labelSmall),
      ]),
    ]);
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

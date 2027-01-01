import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';
import 'package:forkcast/domain/engine/target_story.dart';
import 'package:forkcast/domain/engine/tdee.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/pantry/pantry_screen.dart';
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
      return const LargeTitlePage(
        title: 'Progress',
        showBack: false,
        slivers: [
          SliverPadding(padding: Insets.screenList, sliver: SliverToBoxAdapter(child: Skeleton(height: Space.x20 * 4))),
        ],
      );
    }
    final c = context.fc;
    final imperial = dash.profile.units == 'imperial';
    final hide = dash.profile.hideWeight;
    final needs = DataNeeds(weighIns: dash.weighIns14, completeDays: dash.completeDays14);
    final loggedDays = history.values.where((s) => s.kcal > 0).length;
    return LargeTitlePage(
      title: 'Progress',
      showBack: false,
      actions: const [TourHelpButton(TourHelpTopic.progress)],
      onRefresh: () => ref.read(appActionsProvider).foreground(),
      slivers: [
        SliverPadding(
          padding: Insets.screenList,
          sliver: SliverList.list(children: [
            if (dash.trend.isEmpty)
              Padding(
                padding: Insets.v(Space.x6),
                child: EmptyState(
                  art: EmptyArt.scale,
                  title: 'Start with one weigh-in',
                  message: 'Then a few mornings a week. Forkcast draws a calm line through the daily ups and downs.',
                  action: FcButton(label: 'Weigh in', expand: false, icon: FcIcons.scale, onPressed: () => unawaited(showWeightSheet(context, ref))),
                ),
              )
            else ...[
              TourAnchor(target: TourTarget.progressStats, child: _Hero(dash: dash, days: _range.days, imperial: imperial, hide: hide)),
              Gap.v20,
              TourAnchor(
                target: TourTarget.progressChart,
                child: SizedBox(height: Space.x20 * 3.2, child: _WeightChart(dash: dash, days: _range.days, imperial: imperial, hide: hide)),
              ),
              Gap.v12,
              FcSegmented<_Range>(values: _Range.values, selected: _range, label: (r) => r.label, onChanged: (r) => setState(() => _range = r)),
              Gap.v8,
              Text('Dots are single mornings, the line is the trend. It moves slowly on purpose: one morning shifts it by about a tenth.', style: FcType.footnote.tint(c.textSecondary)),
            ],
            const SizedBox(height: Space.x12),
            TourAnchor(target: TourTarget.progressEngineState, child: needs.met ? _Burn(dash: dash) : _Needs(needs: needs)),
            if (loggedDays > 0) ...[
              const SizedBox(height: Space.x12),
              _Intake(dash: dash, history: history),
            ],
            if (loggedDays >= 3) ...[
              const SizedBox(height: Space.x12),
              TourAnchor(target: TourTarget.progressWeeklyReview, child: _ReviewTile(dash: dash)),
              const SizedBox(height: Space.x12),
              const SectionHeader('Jars over two weeks', padding: Insets.none),
              Text('One square a day. The stronger the color, the fuller the jar.', style: FcType.subhead.tint(c.textSecondary)),
              Gap.v16,
              TourAnchor(target: TourTarget.progressHeatmap, child: _Heatmap(dash: dash, history: history)),
            ],
            if (dash.healthInputs.isNotEmpty) ...[
              const SizedBox(height: Space.x12),
              SectionHeader('From ${Phone.health}', padding: Insets.none),
              for (final h in dash.healthInputs)
                Padding(
                  padding: Insets.v(Space.x2),
                  child: Row(children: [
                    Expanded(child: Text(h.label, style: FcType.body.tint(c.textPrimary))),
                    Gap.h12,
                    Flexible(child: Text(h.value, textAlign: TextAlign.right, style: FcType.body.semibold.tabular.tint(c.textPrimary))),
                  ]),
                ),
            ],
          ]),
        ),
      ],
    );
  }
}

/// The last reading as the scale gave it, then the trend and what it means
/// for the goal. The trend barely moves in a day, so it never stands alone.
class _Hero extends StatelessWidget {
  const _Hero({required this.dash, required this.days, required this.imperial, required this.hide});
  final Dashboard dash;
  final int days;
  final bool imperial;
  final bool hide;

  static String verdict(DriftState s) => switch (s) {
        DriftState.onTrack => 'Right on plan',
        DriftState.plateau => 'Holding steady for a while',
        DriftState.driftingSlow => 'A little slower than planned',
        DriftState.driftingFast => 'Faster than planned',
        DriftState.driftingWrongWay => 'Moving away from the plan',
        DriftState.adherenceProblem => 'More full days will clear this up',
        DriftState.insufficientData => 'Your trend is taking shape',
      };

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final p = dash.profile;
    final latest = dash.trend.latest!;
    final reading = dash.latestWeighIn!;
    final when = sameDay(reading.at, dash.today) ? 'Today at ${Fmt.time(reading.at)}' : Fmt.day(reading.at);
    final unit = imperial ? 'lb' : 'kg';
    double conv(double kg) => imperial ? kg / kgPerLb : kg;
    final from = addDays(dash.today, -days);
    final inRange = dash.trend.points.where((x) => !x.day.isBefore(from)).toList();
    final change = inRange.length < 2 ? null : latest - inRange.first.trend;
    final since = days > 1000 ? 'since you started' : 'in $days days';
    final changeText = change == null
        ? 'Weigh in again tomorrow and the line begins.'
        : hide
            ? '${(change / inRange.first.trend * 100).abs().toStringAsFixed(1)}% ${change <= 0 ? 'down' : 'up'} $since'
            : conv(change).abs() < .05
                ? 'No change $since'
                : '${conv(change).abs().toStringAsFixed(1)} $unit ${change < 0 ? 'down' : 'up'} $since';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(
        label: hide ? 'Weight hidden' : 'Last weigh-in ${conv(reading.kg).toStringAsFixed(1)} $unit, $when',
        excludeSemantics: true,
        child: hide
            ? Text(verdict(dash.drift.state), style: FcType.display.tint(c.textPrimary))
            : Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: CountUp(conv(reading.kg), decimals: 1, style: FcType.hero.tint(c.textPrimary)))),
                Gap.h8,
                Text(unit, style: FcType.title2.tint(c.textSecondary)),
              ]),
      ),
      if (!hide) ...[
        ExcludeSemantics(child: Text('$when${reading.source == 'health' ? ', from ${Phone.health}' : ''}', style: FcType.subhead.tint(c.textSecondary))),
        Gap.v8,
        Text('Trend ${conv(latest).toStringAsFixed(1)} $unit', style: FcType.headline.tabular.tint(c.textPrimary)),
      ],
      AnimatedSwitcher(
        duration: Motion.base,
        layoutBuilder: (child, old) => Stack(alignment: Alignment.topLeft, children: [...old, ?child]),
        child: Text(changeText, key: ValueKey(changeText), style: FcType.headline.tint(c.textPrimary)),
      ),
      Gap.v4,
      Text([if (!hide) '${verdict(dash.drift.state)}.', ?_goal(p.goalWeightKg, latest)].join(' '), style: FcType.body.tint(c.textSecondary)),
    ]);
  }

  String? _goal(double? goal, double latest) {
    if (goal == null || dash.profile.goal == GoalType.maintain) return null;
    final left = goal - latest;
    if (left.abs() < .3) return 'You are at your goal.';
    final r = dash.trend.rate(28, dash.today)?.kgPerWeek ?? dash.trend.rate(14, dash.today)?.kgPerWeek;
    final name = hide ? 'Your goal' : Fmt.weight(goal, imperial: imperial);
    if (r == null || r == 0 || left.sign != r.sign) return null;
    final w = left / r;
    if (w > 80) return null;
    final lo = (w / 1.25).round();
    final hi = (w / .75).round();
    return lo == hi ? '$name is about ${plural(hi, 'week')} away.' : '$name is $lo to $hi weeks away at this pace.';
  }
}

/// What the engine still needs, as a row of marks that fill up.
class _Needs extends StatelessWidget {
  const _Needs({required this.needs});
  final DataNeeds needs;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    Widget row(String label, int have, int need) => Padding(
          padding: Insets.only(t: Space.x4),
          child: Semantics(
            label: '$label: $have of $need',
            excludeSemantics: true,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(label, style: FcType.headline.tint(c.textPrimary))),
                Text(have >= need ? 'Done' : '$have of $need', style: FcType.subhead.tabular.tint(c.textSecondary)),
              ]),
              Gap.v8,
              Row(children: [
                for (var i = 0; i < need; i++) ...[
                  if (i > 0) Gap.h4,
                  Expanded(child: AnimatedContainer(duration: Motion.of(context, Motion.slow), height: Space.x3, decoration: BoxDecoration(color: i < have ? c.accent : c.surface2, borderRadius: Radii.pillR))),
                ],
              ]),
            ]),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SectionHeader('Learning your body', padding: Insets.none),
      Text('Until these are in, your target comes from a formula. After that it comes from you.', style: FcType.body.tint(c.textSecondary)),
      row('Weigh-ins, last 14 days', needs.weighIns, DataNeeds.needWeighIns),
      row('Fully logged days, last 14 days', needs.completeDays, DataNeeds.needDays),
    ]);
  }
}

/// The smart part: what the body uses, the target it gives, and every change
/// with its reason.
class _Burn extends StatefulWidget {
  const _Burn({required this.dash});
  final Dashboard dash;
  @override
  State<_Burn> createState() => _BurnState();
}

class _BurnState extends State<_Burn> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final d = widget.dash;
    final changes = TargetStory.changes([
      for (final s in d.snapshots)
        PlanPoint(
          day: fromDateKey(s.date),
          target: s.targetKcal,
          tdee: s.tdeeEstimate,
          floor: s.floorKcal,
          data: s.tdeeReason,
          trendKcal: ((jsonDecode(s.extrasJson) as Map<String, dynamic>)['kcal_adjust'] as num?)?.toDouble() ?? 0,
        ),
    ]);
    final gap = d.targets.kcal - d.tdee.tdee;
    final sure = switch (d.tdee.confidence) {
      Confidence.high => 'Give or take ${_tdeeBand(d.tdee.confidence).round()}. The data is solid.',
      Confidence.medium => 'Give or take ${_tdeeBand(d.tdee.confidence).round()}. More full days will sharpen it.',
      Confidence.low => 'An early guess, give or take ${_tdeeBand(d.tdee.confidence).round()}.',
    };
    final shown = _all ? changes : changes.take(2).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SectionHeader('What your body uses', padding: Insets.none),
      TourAnchor(
        target: TourTarget.progressTdee,
        child: MergeSemantics(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              CountUp(d.tdee.tdee, style: FcType.display.tint(c.textPrimary)),
              Gap.h8,
              Flexible(child: Text('kcal a day', style: FcType.headline.tint(c.textSecondary))),
            ]),
            Text(sure, style: FcType.body.tint(c.textSecondary)),
            Gap.v4,
            Text(
              gap.abs() < 30
                  ? 'Your target of ${Fmt.number(d.targets.kcal)} matches it.'
                  : 'Your target is ${Fmt.number(d.targets.kcal)}, which is ${gap.abs().round()} ${gap < 0 ? 'under' : 'over'}.',
              style: FcType.body.tint(c.textPrimary),
            ),
          ]),
        ),
      ),
      if (changes.isNotEmpty) ...[
        Gap.v24,
        Text('Why your target changed', style: FcType.headline.tint(c.textPrimary)),
        AnimatedSize(
          duration: Motion.of(context, Motion.slow),
          curve: Motion.emphasized,
          alignment: Alignment.topCenter,
          child: Column(children: [for (final x in shown) _Change(x)]),
        ),
        if (changes.length > 2) Align(alignment: Alignment.centerLeft, child: FcButton.tertiary(label: _all ? 'Show fewer' : 'Earlier changes', onPressed: () => setState(() => _all = !_all))),
      ] else ...[
        Gap.v8,
        Text('Next check in ${plural(d.nextCheckInDays, 'day')}. One heavy morning never moves your target.', style: FcType.subhead.tint(c.textSecondary)),
      ],
    ]);
  }
}

class _Change extends StatelessWidget {
  const _Change(this.x);
  final TargetChange x;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final up = x.delta > 0;
    return MergeSemantics(
      child: Padding(
        padding: Insets.only(t: Space.x4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: Space.x20 + Space.x4,
            child: Text('${up ? '+' : '−'}${x.delta.abs().round()}', semanticsLabel: '${up ? 'Up' : 'Down'} ${x.delta.abs().round()} kcal', style: FcType.title1.tabular.tint(c.accent)),
          ),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${Fmt.shortDay(x.day)}: ${Fmt.number(x.from)} to ${Fmt.number(x.to)}', style: FcType.subhead.semibold.tabular.tint(c.textPrimary)),
              Text(x.why, style: FcType.body.tint(c.textPrimary)),
              Text('From ${x.data}', style: FcType.footnote.tint(c.textSecondary)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Intake extends StatelessWidget {
  const _Intake({required this.dash, required this.history});
  final Dashboard dash;
  final Map<int, DaySummary> history;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final past = [
      for (var i = 1; i <= 28; i++)
        if ((history[dateKey(addDays(dash.today, -i))]?.kcal ?? 0) > 0) history[dateKey(addDays(dash.today, -i))]!.kcal,
    ];
    final avg = past.isEmpty ? null : past.reduce((a, b) => a + b) / past.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SectionHeader('What you ate', padding: Insets.none),
      if (avg != null) Text('${Fmt.number(avg)} kcal on an average logged day, over the last four weeks.', style: FcType.body.tint(c.textSecondary)),
      Gap.v16,
      SizedBox(height: Space.x20 * 2.2, child: _EnergyChart(dash: dash, history: history)),
      Gap.v12,
      Wrap(spacing: Space.x4, runSpacing: Space.x1, children: [
        _Legend(color: c.accent, label: 'Eaten'),
        _Legend(color: c.textPrimary, label: 'Target', line: true),
        _Legend(color: c.textSecondary, label: 'Used by your body', line: true, dashed: true),
      ]),
    ]);
  }
}

/// Last week, one tap away. The seven results are already on the cover.
class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Pressable(
      semanticLabel: 'Open your week in review',
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => const WeeklyReviewScreen())),
      child: Container(
        padding: Insets.all(Space.x5),
        decoration: BoxDecoration(color: c.accent, borderRadius: Radii.cardR),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your week', style: FcType.title1.tint(c.onAccent)),
              Text('A one-minute story, and a plan for the next.', style: FcType.body.tint(c.onAccent)),
            ]),
          ),
          Gap.h12,
          Icon(FcIcons.chevron, size: Sizes.iconLarge, color: c.onAccent),
        ]),
      ),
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
                reservedSize: Space.x10 + Space.x1,
                interval: yStep,
                getTitlesWidget: (v, m) {
                  final onGrid = ((v / yStep) - (v / yStep).round()).abs() < 1e-6;
                  if (!onGrid) return const SizedBox.shrink();
                  return SideTitleWidget(meta: m, child: Text(v.toStringAsFixed(yStep < 1 ? 1 : 0), style: label, softWrap: false));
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
              barWidth: 5,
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
        BarChartRodData(toY: kcal, color: c.accent.withValues(alpha: sameDay(d, dash.today) ? 0.45 : 1), width: Space.x1 + 2, borderRadius: Radii.circular(Space.x1 / 2)),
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
    final hues = {for (final j in JarView.all(dash, c)) j.nutrient.key: j.color};
    Widget cell(double? r, [Color? hue]) => r == null
        ? DecoratedBox(decoration: BoxDecoration(borderRadius: Radii.circular(3), border: Border.all(color: c.border)))
        : DecoratedBox(decoration: BoxDecoration(color: Color.lerp(c.surface2, hue ?? c.textPrimary, r.clamp(0.0, 1.0)), borderRadius: Radii.circular(3)));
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
                      final known = s != null && s.totals.isKnown(n.key);
                      final r = known ? s.totals.get(n.key) / dash.nutrientTargets[n.key]!.value : null;
                      return Tooltip(message: '${n.name} ${Fmt.shortDay(d)}: ${r == null ? 'no data' : Fmt.pct(r)}', child: cell(r, hues[n.key]));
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

/// 0.1 / 0.2 / 0.25 / 0.5 / 1 / 2 / 5 … step close to [raw].
double _niceStep(double raw) {
  if (raw <= 0) return 1;
  final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  for (final m in const [1.0, 2.0, 2.5, 5.0, 10.0]) {
    if (raw <= m * mag) return m * mag;
  }
  return 10 * mag;
}

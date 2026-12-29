import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/app/ui_prefs.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/pantry/pantry_screen.dart';
import 'package:material_ui/material_ui.dart';

/// The week as a short story of five pages that ends with a plan.
class WeeklyReviewScreen extends ConsumerStatefulWidget {
  const WeeklyReviewScreen({super.key});
  @override
  ConsumerState<WeeklyReviewScreen> createState() => _WeeklyReviewScreenState();
}

class _WeeklyReviewScreenState extends ConsumerState<WeeklyReviewScreen> {
  final _pages = PageController();
  int _at = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int i, int count) {
    if (i >= count) {
      Navigator.of(context).maybePop();
      return;
    }
    if (i < 0) return;
    Haptics.tap();
    if (Motion.reduced(context)) {
      _pages.jumpToPage(i);
    } else {
      _pages.animateToPage(i, duration: Motion.slow, curve: Motion.emphasized);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final review = ref.watch(weeklyReviewProvider);
    final dash = ref.watch(dashboardProvider).value;
    final prefs = ref.watch(uiPrefsProvider);
    final r = review.value;
    if (r == null || dash == null) {
      return FcDetailPage(
        title: 'Your week',
        closeIcon: true,
        body: review.isLoading ? ListView(padding: Insets.screenList, children: const [Skeleton(height: Space.x20 * 4)]) : const Center(child: EmptyState(art: EmptyArt.chart, title: 'Your first week is still being written', message: 'Log for a few days and the story appears here.')),
      );
    }
    final pages = <Widget>[
      _Cover(r: r, dash: dash, prefs: prefs),
      _Food(r: r),
      if (r.trendStart != null && r.trendEnd != null || r.tdeeEnd != null) _Body(r: r, dash: dash),
      if (r.lowNutrients.isNotEmpty) _Jars(r: r, dash: dash),
      _Plan(r: r, prefs: prefs),
    ];
    final last = _at >= pages.length - 1;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: Insets.fromLTRB(Space.screen, Space.x2, Space.x2, 0),
            child: Row(children: [
              Expanded(
                child: Semantics(
                  label: 'Page ${_at + 1} of ${pages.length}',
                  child: Row(children: [
                    for (var i = 0; i < pages.length; i++) ...[
                      if (i > 0) Gap.h4,
                      Expanded(child: AnimatedContainer(duration: Motion.of(context, Motion.base), height: Space.x1, decoration: BoxDecoration(color: i <= _at ? c.textPrimary : c.surface2, borderRadius: Radii.pillR))),
                    ],
                  ]),
                ),
              ),
              Gap.h8,
              FcIconButton(icon: FcIcons.close, label: 'Close', onPressed: () => Navigator.pop(context)),
            ]),
          ),
          Expanded(
            child: PageView(
              controller: _pages,
              onPageChanged: (i) => setState(() => _at = i),
              children: [
                for (final p in pages)
                  LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      padding: Insets.fromLTRB(Space.x6, Space.x4, Space.x6, Space.x6),
                      child: ConstrainedBox(constraints: BoxConstraints(minHeight: box.maxHeight - Space.x10), child: Align(alignment: Alignment.centerLeft, child: p)),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: Insets.fromLTRB(Space.screen, 0, Space.screen, Space.x4),
            child: FcButton(label: last ? 'Start the week' : 'Next', onPressed: () => _go(_at + 1, pages.length)),
          ),
        ]),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.r, required this.dash, required this.prefs});
  final WeeklyReview r;
  final Dashboard dash;
  final UiPrefs prefs;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final n = r.record;
    final title = switch (r.verdict) {
      WeeklyVerdict.win => 'You won the week',
      WeeklyVerdict.draw => 'A steady week',
      WeeklyVerdict.loss => 'A week to learn from',
      WeeklyVerdict.unknown => n.w >= 4 ? 'A strong week' : 'Your week',
    };
    final text = switch (r.verdict) {
      WeeklyVerdict.win => 'Your trend moved the way you wanted.',
      WeeklyVerdict.draw => 'Your trend held still. Steady weeks are part of every plan.',
      WeeklyVerdict.loss => 'Your trend went the other way. One week says little; the next one starts fresh.',
      WeeklyVerdict.unknown => 'Three weigh-ins a week are enough to read your trend.',
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (prefs.companion) RiseIn(child: FigView(mood: r.verdict == WeeklyVerdict.win ? FigMood.celebrate : FigMood.happy, outfit: prefs.outfit, size: Space.x20 * 2)),
      Gap.v24,
      Text('${Fmt.shortDay(r.from)} to ${Fmt.shortDay(r.to)}', style: FcType.headline.tint(c.textSecondary)),
      Gap.v4,
      Semantics(header: true, child: Text(title, style: FcType.hero.tint(c.textPrimary))),
      Gap.v12,
      Text(text, style: FcType.title2.tint(c.textSecondary)),
      Gap.v32,
      Row(children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(builder: (context) {
              final d = addDays(r.from, i);
              final m = dash.results[dateKey(d)];
              final win = m == MatchResult.win;
              return Semantics(
                label: '${Fmt.weekdayLong(d)}: ${m?.label ?? 'no result'}',
                excludeSemantics: true,
                child: RiseIn(
                  order: i,
                  child: Column(children: [
                    Container(
                      width: Space.x10,
                      height: Space.x10,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: win ? c.win : m == null ? null : c.surface2, border: m == null ? Border.all(color: c.border, width: 2) : null),
                      child: m == null ? null : Icon(MatchBadge.iconOf(m), size: Sizes.iconSmall, color: win ? c.bg : c.textPrimary),
                    ),
                    Gap.v4,
                    Text(Fmt.weekday(d).substring(0, 1), style: FcType.footnote.semibold.tint(c.textSecondary)),
                  ]),
                ),
              );
            }),
          ),
      ]),
    ]);
  }
}

class _Food extends ConsumerWidget {
  const _Food({required this.r});
  final WeeklyReview r;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final off = r.avgIntake - r.avgTarget;
    final weekend = r.weekdayAvg == null || r.weekendAvg == null ? 0.0 : r.weekendAvg! - r.weekdayAvg!;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(child: PlateView(items: [for (final s in r.topSources.take(5)) PlateItem(id: s.name, art: ref.foodIcons.of(s.name, foodId: s.foodId), weight: s.kcal)], progress: r.avgTarget <= 0 ? 0 : r.avgIntake / r.avgTarget, size: Space.x20 * 3)),
      Gap.v24,
      CountUp(r.avgIntake, style: FcType.hero.tint(c.textPrimary)),
      Text('kcal a day on average', style: FcType.headline.tint(c.textSecondary)),
      Gap.v12,
      Text(off.abs() < 100 ? 'Right around your target of ${Fmt.number(r.avgTarget)}.' : '${off.abs().round()} ${off > 0 ? 'over' : 'under'} your target of ${Fmt.number(r.avgTarget)}.', style: FcType.title2.tint(c.textPrimary)),
      if (weekend.abs() > 200) ...[
        Gap.v8,
        Text('Weekends ran ${weekend.abs().round()} kcal ${weekend > 0 ? 'higher' : 'lower'} than weekdays.', style: FcType.body.tint(c.textSecondary)),
      ],
      if (r.topSources.isNotEmpty) ...[
        Gap.v8,
        Text('Most of it came from ${_list([for (final s in r.topSources.take(3)) s.name.split(',').first.toLowerCase()])}.', style: FcType.body.tint(c.textSecondary)),
      ],
    ]);
  }
}

String _list(List<String> x) => x.length < 2 ? x.join() : '${x.sublist(0, x.length - 1).join(', ')} and ${x.last}';

class _Body extends StatelessWidget {
  const _Body({required this.r, required this.dash});
  final WeeklyReview r;
  final Dashboard dash;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final imperial = dash.profile.units == 'imperial';
    final a = r.trendStart;
    final b = r.trendEnd;
    final burn = r.tdeeEnd == null || r.tdeeStart == null ? 0.0 : r.tdeeEnd! - r.tdeeStart!;
    String? big;
    var small = '';
    if (a != null && b != null) {
      final diff = b - a;
      final v = dash.profile.hideWeight ? (diff / a * 100) : (imperial ? diff / kgPerLb : diff);
      big = '${v > 0.049 ? '+' : v < -0.049 ? '−' : ''}${v.abs().toStringAsFixed(1)}';
      small = dash.profile.hideWeight ? 'percent on your trend' : '${imperial ? 'lb' : 'kg'} on your trend';
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (big != null) ...[
        Text(big, style: FcType.hero.tint(c.textPrimary)),
        Text(small, style: FcType.headline.tint(c.textSecondary)),
        Gap.v32,
      ],
      if (r.tdeeEnd != null) ...[
        Text('Your body used about ${Fmt.number(r.tdeeEnd!)} kcal a day.', style: FcType.title2.tint(c.textPrimary)),
        Gap.v8,
        Text(burn.abs() < 25 ? 'Nearly the same as the week before.' : '${burn.abs().round()} ${burn > 0 ? 'more' : 'less'} than at the start of the week.', style: FcType.body.tint(c.textSecondary)),
      ],
      if (r.avgSleepMin != null) ...[
        Gap.v24,
        Text('You slept ${(r.avgSleepMin! / 60).toStringAsFixed(1)} hours a night.', style: FcType.title2.tint(c.textPrimary)),
        if (r.avgSleepMin! < 390) ...[Gap.v8, Text('Short nights raise appetite and hold water, which can hide your trend.', style: FcType.body.tint(c.textSecondary))],
      ],
    ]);
  }
}

class _Jars extends StatelessWidget {
  const _Jars({required this.r, required this.dash});
  final WeeklyReview r;
  final Dashboard dash;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final views = {for (final j in JarView.all(dash, c)) j.nutrient.key: j};
    final low = r.lowNutrients.take(3).toList();
    final name = NutrientCatalog.byKey[low.first.$1]?.name ?? '';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$name ran low most often', style: FcType.display.tint(c.textPrimary)),
      Gap.v8,
      Text('Tap a jar to see foods that fill it.', style: FcType.body.tint(c.textSecondary)),
      Gap.v32,
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final (k, days) in low)
          if (views[k] case final j?)
            Expanded(
              child: Pressable(
                semanticLabel: '${j.nutrient.name}, low on ${plural(days, 'day')}',
                onTap: () => unawaited(showJarSheet(context, k)),
                child: Column(children: [
                  NutrientJar(color: j.color, ratio: (7 - days) / 7, tier: j.tier, width: Space.x20),
                  Gap.v8,
                  Text(j.nutrient.shortName, style: FcType.headline.tint(c.textPrimary)),
                  Text('low ${plural(days, 'day')}', style: FcType.footnote.tint(c.textSecondary)),
                ]),
              ),
            ),
      ]),
    ]);
  }
}

class _Plan extends StatelessWidget {
  const _Plan({required this.r, required this.prefs});
  final WeeklyReview r;
  final UiPrefs prefs;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final low = r.lowNutrients.firstOrNull;
    final change = r.nextTarget - r.avgTarget;
    final steps = [
      ('${Fmt.number(r.nextTarget)} kcal a day', change.abs() < 10 ? 'The same as last week.' : '${change.abs().round()} ${change > 0 ? 'more' : 'less'} than last week.'),
      ('${Fmt.number(r.nextStepGoal)} steps a day', 'A short walk after a meal is the easy way there.'),
      if (low != null) ('One food for ${NutrientCatalog.byKey[low.$1]?.name ?? low.$1}', 'Pick one from the Pantry and have it three times.'),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Semantics(header: true, child: Text('Next week', style: FcType.hero.tint(c.textPrimary)))),
        if (prefs.companion) FigView(mood: FigMood.cheer, outfit: prefs.outfit),
      ]),
      Gap.v24,
      for (final (i, (title, sub)) in steps.indexed)
        RiseIn(
          order: i,
          child: Padding(
            padding: Insets.only(b: Space.x6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: Space.x10, child: Text('${i + 1}', style: FcType.display.copyWith(height: 1).tint(c.accent))),
              Gap.h8,
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: FcType.title2.tint(c.textPrimary)),
                  Text(sub, style: FcType.body.tint(c.textSecondary)),
                ]),
              ),
            ]),
          ),
        ),
    ]);
  }
}

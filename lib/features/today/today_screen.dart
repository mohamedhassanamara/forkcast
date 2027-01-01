import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/app/ui_prefs.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/companion/companion.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/game/quest_tile.dart';
import 'package:forkcast/features/log/log_actions.dart';
import 'package:forkcast/features/pantry/pantry_screen.dart';
import 'package:forkcast/features/settings/settings_screen.dart';
import 'package:forkcast/features/today/close_day.dart';
import 'package:forkcast/features/today/coach.dart';
import 'package:forkcast/features/today/day_screen.dart';
import 'package:forkcast/features/today/entry_sheets.dart';
import 'package:forkcast/features/today/meal_list.dart';
import 'package:forkcast/features/today/next_up.dart';
import 'package:forkcast/features/today/water.dart';
import 'package:forkcast/features/today/weight_sheet.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/features/tour/tour_entry.dart';
import 'package:material_ui/material_ui.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(dashboardProvider)) {
        AsyncValue(value: final Dashboard d) => _TodayBody(dash: ref.watch(underTheLidProvider) ?? d),
        AsyncError(:final error) => LargeTitlePage(
            title: 'Today',
            slivers: [SliverToBoxAdapter(child: EmptyState(art: EmptyArt.chart, title: 'Today could not be worked out', message: 'Your log is safe. Pull down or restart the app to try again.\n\n$error'))],
          ),
        _ => const _TodaySkeleton(),
      };
}

/// The empty table while the first numbers are worked out.
class _TodaySkeleton extends StatelessWidget {
  const _TodaySkeleton();
  @override
  Widget build(BuildContext context) => ColoredBox(
        color: context.fc.bg,
        child: SafeArea(child: Center(child: PlateView(items: const [], progress: 0, size: _plateSize(context)))),
      );
}

class _TodayBody extends ConsumerWidget {
  const _TodayBody({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final d = dash;
    final top = MediaQuery.paddingOf(context).top;
    var order = 0;
    Widget section(Widget child, {double top = Space.x10}) => SliverPadding(
          padding: Insets.fromLTRB(Space.screen, top, Space.screen, 0),
          sliver: SliverToBoxAdapter(child: RiseIn(order: math.min(order++, 6), child: child)),
        );
    // Quests wait for the first meal: one thing at a time.
    final showQuests = d.quests.isNotEmpty && (d.summary.entries.isNotEmpty || d.game.closedDays > 0);
    return RefreshIndicator.adaptive(
      color: c.accent,
      edgeOffset: top,
      onRefresh: () => ref.read(appActionsProvider).foreground(),
      child: CustomScrollView(
        scrollCacheExtent: FcBuildAhead.of(context) ? const ScrollCacheExtent.pixels(FcBuildAhead.extent) : null,
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: [
          SliverPersistentHeader(pinned: true, delegate: _BarDelegate(top: top, color: c.bg, height: Space.touch * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5), child: _TopBar(dash: d))),
          SliverPadding(
            padding: Insets.fromLTRB(Space.screen, Space.x1, Space.screen, 0),
            sliver: SliverToBoxAdapter(child: _Week(dash: d)),
          ),
          const SliverPadding(padding: Insets.screen, sliver: SliverToBoxAdapter(child: TourHint())),
          section(_Hero(dash: d), top: Space.x6),
          section(_FigCorner(dash: d), top: Space.x8),
          section(TourAnchor(target: TourTarget.todayMicros, child: JarShelfPreview(dash: d))),
          section(WaterSection(dash: d)),
          if (showQuests) section(TourAnchor(target: TourTarget.todayQuests, child: _Quests(dash: d))),
          section(MealList(entries: d.summary.entries, day: d.today)),
          section(_Steps(dash: d), top: Space.x6),
          section(d.dayClosed ? _Closed(dash: d) : _CloseDay(dash: d)),
          const SliverToBoxAdapter(child: Gap.v40),
        ],
      ),
    );
  }
}

class _BarDelegate extends SliverPersistentHeaderDelegate {
  _BarDelegate({required this.top, required this.color, required this.height, required this.child});
  final double top;
  final Color color;
  final double height;
  final Widget child;

  @override
  double get minExtent => top + height;
  @override
  double get maxExtent => top + height;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) =>
      ColoredBox(color: color, child: Padding(padding: Insets.fromLTRB(Space.screen, top, Space.x2, 0), child: SizedBox(height: height, child: child)));
  @override
  bool shouldRebuild(covariant _BarDelegate old) => true;
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    return Row(children: [
      Expanded(
        child: Semantics(header: true, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(Fmt.weekdayDate(dash.today), style: FcType.title2.tint(c.textPrimary), maxLines: 1))),
      ),
      FcIconButton(
        icon: FcIcons.scale,
        label: dash.weighedInToday ? 'Weighed in today. Weigh in again' : 'Weigh in',
        color: dash.weighedInToday ? c.win : c.textPrimary,
        onPressed: () => unawaited(showWeightSheet(context, ref)),
      ),
      TourAnchor(target: TourTarget.todayDayMenu, child: _DayMenu(dash: dash)),
      FcIconButton(icon: FcIcons.settings, label: 'Settings', onPressed: () => unawaited(openSettings(context))),
    ]);
  }
}

class _DayMenu extends ConsumerWidget {
  const _DayMenu({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopupMenuButton<String>(
        tooltip: 'Day options',
        icon: Icon(FcIcons.more, color: context.fc.textPrimary),
        onSelected: (v) async {
          final days = ref.read(dayServiceProvider);
          final app = ref.read(appActionsProvider);
          final toast = Toaster.of(context);
          switch (v) {
            case 'quick':
              return showQuickAddSheet(context, ref, day: dash.today);
            case 'rest':
              if (!await days.setRestDay(dash.today, !dash.restDay)) toast.show('You’ve used all 3 rest days this month.');
            case 'reopen':
              await days.reopenDay(dash.today);
          }
          app.changed();
        },
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'quick', child: Text('Quick calories')),
          PopupMenuItem(value: 'rest', child: Text(dash.restDay ? 'Not a rest day after all' : 'Rest or sick day')),
          if (dash.dayClosed) const PopupMenuItem(value: 'reopen', child: Text('Reopen today')),
        ],
      );
}

/// This week as seven small plates, each stamped with its result.
class _Week extends StatelessWidget {
  const _Week({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final today = dash.today;
    final monday = addDays(today, 1 - today.weekday);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: Row(children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(builder: (context) {
              final day = addDays(monday, i);
              final isToday = sameDay(day, today);
              final future = day.isAfter(today);
              final r = dash.results[dateKey(day)];
              final ink = isToday ? c.textPrimary : c.textSecondary;
              return Pressable(
                onTap: future || isToday ? null : () => unawaited(openDay(context, day)),
                semanticLabel: '${Fmt.day(day)}${r == null ? '' : ', ${r.label}'}${isToday ? ', today' : ''}',
                child: SizedBox(
                  height: Space.touch + Space.x4,
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(Fmt.weekday(day).substring(0, 1), style: FcType.footnote.semibold.tint(future ? c.textTertiary : ink)),
                    Gap.v4,
                    Container(
                      width: Space.x6 + 2,
                      height: Space.x6 + 2,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: r == null ? Colors.transparent : c.soft(MatchBadge.colorOf(c, r)),
                        border: r == null ? Border.all(color: isToday ? c.textPrimary : c.border, width: isToday ? 2.5 : 1.5) : null,
                      ),
                      child: r == null ? null : Icon(MatchBadge.iconOf(r), size: Sizes.iconSmall - 1, color: MatchBadge.colorOf(c, r)),
                    ),
                  ]),
                ),
              );
            }),
          ),
      ]),
    );
  }
}

/// As large as it can be while calories and macros stay in the first screenful,
/// on every phone.
double _plateSize(BuildContext context) {
  final screen = MediaQuery.sizeOf(context);
  return math.min<double>(math.min(Sizes.plate, screen.height * Sizes.plateOfHeight), screen.width - Space.screen * 2);
}

class _Hero extends ConsumerWidget {
  const _Hero({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final d = dash;
    final target = d.kcalTarget;
    final eaten = d.summary.kcal;
    final left = target - eaten;
    final over = left < 0;
    final onTarget = over && eaten <= target * 1.05 && d.projection.projected == MatchResult.win;
    final size = _plateSize(context);
    return Column(children: [
      TourAnchor(
        target: TourTarget.todayRing,
        child: Column(children: [
          PlateView(
            items: plateItems(d.summary.entries, ref.foodIcons),
            progress: target <= 0 ? 0 : eaten / target,
            overBy: target <= 0 ? 0 : (eaten - target) / target,
            size: size,
            semanticLabel: 'Your plate today: ${d.summary.entries.isEmpty ? 'empty' : plural(d.summary.entries.length, 'food')}. ${eaten.round()} of ${target.round()} calories.',
          ),
          Gap.v16,
          // A few bites past the target is on target, not over it.
          CountUp(onTarget ? eaten : left.abs(), style: FcType.hero.tint(c.textPrimary)),
          Text(onTarget ? 'kcal, right on target' : over ? 'kcal over your target' : 'kcal left today', style: FcType.headline.tint(c.textSecondary)),
          Gap.v4,
          Text(
            onTarget ? 'Target ${Fmt.number(target)}' : '${Fmt.number(eaten)} eaten of ${Fmt.number(target)}',
            key: const Key('today-eaten'),
            textAlign: TextAlign.center,
            style: FcType.headline.tabular.tint(c.textPrimary),
          ),
        ]),
      ),
      Gap.v8,
      if (!d.dayClosed)
        TourAnchor(
          target: TourTarget.todayProjection,
          child: TourAnchor(
            target: TourTarget.todayMatch,
            child: Text(_outlook(d), textAlign: TextAlign.center, style: FcType.subhead.tint(c.textSecondary)),
          ),
        ),
      if (d.activityAdjustment != 0)
        Text('Includes ${d.activityAdjustment > 0 ? '+' : ''}${d.activityAdjustment.round()} kcal for activity', style: FcType.footnote.tint(c.textSecondary)),
      Gap.v20,
      TourAnchor(
        target: TourTarget.todayMacros,
        child: MacroTrio(items: [
          (label: 'Protein', value: d.summary.protein, target: d.targets.proteinG, color: c.protein),
          (label: 'Carbs', value: d.summary.totals.get(NutrientKeys.carbs), target: d.targets.carbsG, color: c.carbs),
          (label: 'Fat', value: d.summary.totals.get(NutrientKeys.fat), target: d.targets.fatG, color: c.fat),
        ]),
      ),
    ]);
  }
}

/// Fig and the one thing worth doing now.
class _FigCorner extends ConsumerStatefulWidget {
  const _FigCorner({required this.dash});
  final Dashboard dash;
  @override
  ConsumerState<_FigCorner> createState() => _FigCornerState();
}

class _FigCornerState extends ConsumerState<_FigCorner> {
  FigLine? _tapped;

  @override
  void didUpdateWidget(_FigCorner old) {
    super.didUpdateWidget(old);
    if (old.dash.summary.entries.length != widget.dash.summary.entries.length) _tapped = null;
  }

  void _tap() {
    final today = widget.dash.today;
    final n = ref.read(uiPrefsProvider.notifier);
    final l = n.line(FigSituation.tapped, today, fresh: true);
    if (l == null) return;
    n.remember(l, today);
    setState(() => _tapped = l);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.dash;
    final prefs = ref.watch(uiPrefsProvider);
    final next = NextUp.of(d);
    Widget says(String text, {String? detail, FigMood mood = FigMood.idle, Widget? action, VoidCallback? onTap}) => FigSays(
          text: _tapped?.text ?? text,
          detail: _tapped == null ? detail : null,
          mood: _tapped == null ? mood : FigMood.happy,
          outfit: prefs.outfit,
          showFig: prefs.companion,
          action: action,
          onTap: onTap,
          onFigTap: _tap,
        );
    Widget button(String label, VoidCallback onTap, {IconData? icon}) =>
        Align(alignment: Alignment.centerLeft, child: FcButton(label: label, icon: icon, size: FcButtonSize.small, expand: false, onPressed: onTap));

    switch (next) {
      case NextNote(:final text):
        return says('Let’s eat a bit more this week.', detail: text, mood: FigMood.happy);
      case NextWalk(:final quest):
        final end = quest.spec.windowEnd!;
        final left = math.max(1, end.difference(d.now).inMinutes);
        return says('Walking weather. $left min to go.', detail: 'Keep moving until ${Fmt.time(end)}. ${Phone.health} ticks it off for you.', mood: FigMood.cheer);
      case NextUsual(:final slot, :final meal):
        final names = meal.entries.map((e) => e.name.split(',').first).take(3).join(', ');
        return says('Your usual ${slot.label.toLowerCase()}?', detail: '$names · ${Fmt.kcal(meal.kcal)}', mood: FigMood.curious, action: button('Add it', () => unawaited(LogActions(ref, context).logUsual(meal, slot, d.today)), icon: FcIcons.add));
      case NextAdvice(:final advice):
        return says(advice.title, detail: advice.why, onTap: () => unawaited(showCoachSheet(context, d)));
      case NextGap(:final gap):
        final s = gap.suggestions.first;
        final name = NutrientCatalog.byKey[gap.key]!.name;
        return says(
          '$name is running low.',
          detail: '${s.grams.round()} g ${s.name.split(',').first.toLowerCase()} adds ${Fmt.nutrient(gap.key, s.amount)} for ${s.kcal.round()} kcal.',
          mood: FigMood.curious,
          action: button('Add ${s.grams.round()} g', () => unawaited(addSuggestion(context, ref, s, d.today)), icon: FcIcons.add),
        );
      case NextChat(:final situation):
        final notifier = ref.read(uiPrefsProvider.notifier);
        final l = notifier.line(situation, d.today);
        if (l == null && _tapped == null) {
          return prefs.companion ? Align(alignment: Alignment.centerLeft, child: FigView(outfit: prefs.outfit, size: Sizes.fig, onTap: _tap)) : const SizedBox.shrink();
        }
        if (l != null) WidgetsBinding.instance.addPostFrameCallback((_) => notifier.remember(l, d.today));
        return says(
          l?.text ?? '',
          mood: switch (situation) {
            FigSituation.lateNight || FigSituation.restDay || FigSituation.dayClosed => FigMood.sleepy,
            FigSituation.walkDone || FigSituation.streakGoing || FigSituation.jarFilled => FigMood.celebrate,
            FigSituation.morningEmpty || FigSituation.middayEmpty || FigSituation.eveningEmpty => FigMood.curious,
            _ => FigMood.happy,
          },
        );
    }
  }
}

class _Quests extends StatelessWidget {
  const _Quests({required this.dash});
  final Dashboard dash;
  @override
  Widget build(BuildContext context) {
    final done = dash.quests.where((q) => q.status.name == 'done').length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionHeader('Quests', trailing: '$done of ${dash.quests.length}', padding: Insets.none),
      for (final q in dash.quests) QuestTile(quest: q),
    ]);
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.dash});
  final Dashboard dash;

  static String _workout(String raw) {
    final s = raw.replaceAll('_', ' ').replaceAllMapped(RegExp('([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}').toLowerCase();
    return s.isEmpty ? 'Workout' : s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final steps = dash.stepsToday;
    if (steps == null && dash.workoutsToday.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (steps != null) ...[
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          CountUp(steps.toDouble(), style: FcType.title1.tint(c.textPrimary)),
          Gap.h8,
          Expanded(child: Text('of ${Fmt.number(dash.stepGoal)} steps', style: FcType.subhead.tint(c.textSecondary))),
        ]),
        Gap.v8,
        FcProgressBar(value: steps / dash.stepGoal, color: c.fiber, height: Sizes.barThick),
      ],
      for (final w in dash.workoutsToday) ...[
        Gap.v12,
        Row(children: [
          Icon(FcIcons.workout, size: Sizes.icon, color: c.textSecondary),
          Gap.h8,
          Expanded(child: Text('${_workout(w.activityType)} · ${w.end.difference(w.start).inMinutes} min${w.kcal != null ? ' · ${w.kcal!.round()} kcal' : ''}', style: FcType.subhead.tint(c.textPrimary))),
        ]),
      ],
    ]);
  }
}

class _CloseDay extends ConsumerWidget {
  const _CloseDay({required this.dash});
  final Dashboard dash;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final evening = dash.now.hour >= 18;
    void close() => unawaited(closeDayAndReveal(context, ref, dash));
    return TourAnchor(
      target: TourTarget.todayCloseDay,
      child: Column(children: [
        const ClocheView(size: Sizes.fig + Space.x5),
        Gap.v12,
        if (evening)
          FcButton(key: const Key('close-day'), label: 'Close the day', onPressed: close)
        else
          FcButton.secondary(key: const Key('close-day'), label: 'Close the day', onPressed: close),
        Gap.v8,
        Text('Done eating? Lift the lid on today’s result.', style: FcType.footnote.tint(c.textSecondary), textAlign: TextAlign.center),
      ]),
    );
  }
}

class _Closed extends StatelessWidget {
  const _Closed({required this.dash});
  final Dashboard dash;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final r = MatchResult.values.asNameMap()[dash.status?.matchResult] ?? MatchResult.pending;
    final score = dash.status?.score;
    return Column(children: [
      MatchBadge(r, large: true),
      Gap.v8,
      Text('Today is closed${score != null ? ' with ${score.round()} points' : ''}. See you tomorrow.', textAlign: TextAlign.center, style: FcType.subhead.tint(c.textSecondary)),
    ]);
  }
}

/// Is today being won? One short line; the engine's projection decides.
String _outlook(Dashboard d) {
  final protein = d.targets.proteinG > 0 && d.summary.protein < d.targets.proteinG * .9;
  if (d.summary.entries.isEmpty) return 'Your first meal starts the day.';
  if (d.now.hour >= 20 && d.summary.kcal < d.targets.floorKcal) return 'Have something more before you close the day. Your body needs it.';
  return switch (d.projection.projected) {
    MatchResult.win => protein ? 'On course for a win. Protein is what’s missing.' : 'On course for a win.',
    MatchResult.draw => 'A little over. A draw is still yours.',
    MatchResult.loss => 'Over today. Log it all the same, tomorrow starts fresh.',
    _ => 'Plenty of day left.',
  };
}

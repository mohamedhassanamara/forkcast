import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
import 'package:forkcast/features/game/quest_tile.dart';
import 'package:forkcast/features/today/close_day.dart';
import 'package:forkcast/features/today/coach.dart';
import 'package:forkcast/features/today/entry_sheets.dart';
import 'package:forkcast/features/today/weight_sheet.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/features/tour/tour_entry.dart';
import 'package:material_ui/material_ui.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(dashboardProvider);
    return switch (dash) {
      AsyncValue(value: final Dashboard d) => _TodayBody(dash: d),
      AsyncError(:final error) => LargeTitlePage(
        title: 'Today',
        slivers: [
          SliverToBoxAdapter(
            child: EmptyState(
              art: EmptyArt.chart,
              title: 'Something went wrong',
              message: '$error',
            ),
          ),
        ],
      ),
      _ => const LargeTitlePage(
        title: 'Today',
        slivers: [SliverToBoxAdapter(child: _TodaySkeleton())],
      ),
    };
  }
}

class _TodaySkeleton extends StatelessWidget {
  const _TodaySkeleton();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: Insets.screen,
    child: Column(
      children: [
        Skeleton(height: Space.x10 + Space.x5),
        Gap.v24,
        Skeleton(height: Sizes.ring, width: Sizes.ring, radius: Radii.pill),
        Gap.v24,
        Skeleton(height: Space.x10 + Space.x4),
        Gap.v16,
        Skeleton(height: Space.x10 * 2),
      ],
    ),
  );
}

class _TodayBody extends ConsumerWidget {
  const _TodayBody({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = dash;
    final name = d.profile.displayName.trim();
    final hour = d.now.hour;
    final greet = hour < 12
        ? 'Good morning'
        : hour < 18
        ? 'Good afternoon'
        : 'Good evening';
    Widget section(Widget child, {double top = Space.x8}) => SliverPadding(
      padding: Insets.fromLTRB(Space.screen, top, Space.screen, 0),
      sliver: SliverToBoxAdapter(child: child),
    );

    return LargeTitlePage(
      title: name.isEmpty ? greet : '$greet, $name',
      subtitle: Fmt.day(d.today).toUpperCase(),
      onRefresh: () => ref.read(appActionsProvider).foreground(),
      actions: [
        FcIconButton(
          icon: FcIcons.scale,
          label: d.weighedInToday ? 'Weighed in today' : 'Weigh in',
          color: d.weighedInToday ? context.fc.textTertiary : null,
          onPressed: () => unawaited(showWeightSheet(context, ref)),
        ),
        TourAnchor(
          target: TourTarget.todayDayMenu,
          child: _DayMenu(dash: d),
        ),
      ],
      bottomBar: d.dayClosed ? null : _ActionBar(dash: d),
      slivers: [
        section(_WeekStrip(dash: d), top: Space.x2),
        const SliverPadding(
          padding: Insets.screen,
          sliver: SliverToBoxAdapter(child: TourHint()),
        ),
        if (d.underFuelNote != null)
          section(
            _Note(icon: FcIcons.heart, text: d.underFuelNote!),
            top: Space.x4,
          ),
        if (d.restDay)
          section(
            const _Note(
              icon: FcIcons.rest,
              text: 'Rest / sick day: your streak is protected and today is not scored. Log if you can, rest if you need.',
            ),
            top: Space.x4,
          ),
        section(_Hero(dash: d), top: Space.x6),
        section(
          TourAnchor(
            target: TourTarget.todayMicros,
            child: MicroStrip(dash: d),
          ),
        ),
        section(CoachCard(dash: d), top: Space.x6),
        if (d.quests.isNotEmpty)
          section(
            TourAnchor(
              target: TourTarget.todayQuests,
              child: _Quests(dash: d),
            ),
          ),
        section(const SectionHeader('Meals', padding: Insets.none)),
        for (final slot in MealSlot.values)
          section(
            _Meal(
              slot: slot,
              entries: d.summary.entries
                  .where((e) => e.mealSlot == slot)
                  .toList(),
              day: d.today,
            ),
            top: Space.x4,
          ),
        section(_Activity(dash: d)),
        section(
          d.dayClosed ? _ClosedBanner(dash: d) : _CloseDayButton(dash: d),
          top: Space.x6,
        ),
      ],
    );
  }
}

class _DayMenu extends ConsumerWidget {
  const _DayMenu({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    return PopupMenuButton<String>(
      tooltip: 'Day options',
      icon: Icon(FcIcons.more, color: c.textPrimary),
      onSelected: (v) async {
        final days = ref.read(dayServiceProvider);
        if (v == 'rest') {
          final ok = await days.setRestDay(dash.today, !dash.restDay);
          if (!ok && context.mounted) {
            showToast(context, 'You’ve used all 3 rest days this month.');
          }
        } else if (v == 'reopen') {
          await days.reopenDay(dash.today);
        } else if (v == 'quick') {
          if (context.mounted) {
            unawaited(showQuickAddSheet(context, ref, day: dash.today));
          }
          return;
        }
        ref.read(appActionsProvider).changed();
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'quick', child: Text('Quick add calories')),
        PopupMenuItem(
          value: 'rest',
          child: Text(
            dash.restDay ? 'Undo rest / sick day' : 'Mark rest / sick day',
          ),
        ),
        if (dash.dayClosed)
          const PopupMenuItem(value: 'reopen', child: Text('Reopen day')),
      ],
    );
  }
}

/// This week; tapping a past day opens Log for that day.
class _WeekStrip extends ConsumerWidget {
  const _WeekStrip({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final today = dash.today;
    final monday = addDays(today, -(today.weekday - 1));
    final days = [for (var i = 0; i < 7; i++) addDays(monday, i)];
    final closed = dash.dayClosed
        ? MatchResult.values.asNameMap()[dash.status?.matchResult]
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DateStrip(
          days: days,
          selected: today,
          today: today,
          weekday: (d) => Fmt.weekday(d).substring(0, 1),
          onSelect: (d) {
            if (d.isAfter(today) || sameDay(d, today)) return;
            ref
                .read(logTargetProvider.notifier)
                .set(LogTarget(d, MealSlot.lunch));
            ref.read(tabProvider.notifier).go(AppTab.log);
          },
        ),
        Gap.v16,
        Wrap(
          spacing: Space.x2,
          runSpacing: Space.x2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TourAnchor(
              target: TourTarget.todayMatch,
              child: closed != null
                  ? MatchBadge(closed)
                  : MatchBadge(dash.projection.projected, live: true),
            ),
            if (dash.game.loggingStreak > 1)
              FcTag(
                '${dash.game.loggingStreak}-day streak',
                icon: FcIcons.streak,
                color: c.textSecondary,
              ),
            FcTag(
              dash.game.rank.label,
              icon: FcIcons.medal,
              color: c.textSecondary,
            ),
          ],
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return FcCard(
      color: c.surface2,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: Sizes.icon - 2, color: c.textSecondary),
          Gap.h12,
          Expanded(
            child: Text(text, style: FcType.subhead.tint(c.textPrimary)),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final d = dash;
    final target = d.kcalTarget;
    final eaten = d.summary.kcal;
    final left = target - eaten;
    final over = left < 0;
    return Column(
      children: [
        Center(
          child: TourAnchor(
            target: TourTarget.todayRing,
            child: MetricRing(
              value: eaten,
              target: target,
              onTargetHit: Haptics.light,
              semanticLabel:
                  '${eaten.round()} of ${target.round()} calories eaten, ${left.round().abs()} ${over ? 'over' : 'left'}',
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CountUp(
                    left.abs(),
                    style: FcType.display.tint(c.textPrimary),
                  ),
                  Text(
                    over ? 'kcal over' : 'kcal left',
                    style: FcType.subhead.tint(c.textSecondary),
                  ),
                  Gap.v4,
                  Text(
                    '${Fmt.number(eaten)} of ${Fmt.number(target)}',
                    style: FcType.footnote.tabular.tint(c.textTertiary),
                  ),
                ],
              ),
            ),
          ),
        ),
        Gap.v8,
        if (!d.dayClosed)
          TourAnchor(
            target: TourTarget.todayProjection,
            child: Text(
              d.projection.text,
              textAlign: TextAlign.center,
              style: FcType.footnote.tint(c.textSecondary),
            ),
          ),
        if (d.activityAdjustment != 0)
          Padding(
            padding: Insets.only(t: Space.x1),
            child: Text(
              'Includes ${d.activityAdjustment > 0 ? '+' : ''}${d.activityAdjustment.round()} kcal activity adjustment',
              style: FcType.caption.tint(c.textTertiary),
            ),
          ),
        Gap.v24,
        TourAnchor(
          target: TourTarget.todayMacros,
          child: Builder(
            builder: (context) {
              final bars = [
                MacroBar(
                  label: 'Protein',
                  value: d.summary.protein,
                  target: d.targets.proteinG,
                  color: c.protein,
                ),
                MacroBar(
                  label: 'Carbs',
                  value: d.summary.totals.get(NutrientKeys.carbs),
                  target: d.targets.carbsG,
                  color: c.carbs,
                ),
                MacroBar(
                  label: 'Fat',
                  value: d.summary.totals.get(NutrientKeys.fat),
                  target: d.targets.fatG,
                  color: c.fat,
                ),
              ];
              // Large text: one macro per row so the numbers stay whole.
              if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
                return Column(
                  children: [
                    for (final b in bars)
                      Padding(
                        padding: Insets.only(b: Space.x3),
                        child: b,
                      ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, b) in bars.indexed) ...[
                    if (i > 0) Gap.h16,
                    Expanded(child: b),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Quests extends StatelessWidget {
  const _Quests({required this.dash});
  final Dashboard dash;
  @override
  Widget build(BuildContext context) {
    final done = dash.quests.where((q) => q.status.name == 'done').length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader('Quests', trailing: '$done of ${dash.quests.length}'),
        FcCard(
          padding: Insets.hv(Space.x4, Space.x1),
          child: Column(
            children: [for (final q in dash.quests) QuestTile(quest: q)],
          ),
        ),
      ],
    );
  }
}

class _ActionBar extends ConsumerWidget {
  const _ActionBar({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bg,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: Padding(
        padding: Insets.fromLTRB(
          Space.screen,
          Space.x3,
          Space.screen,
          Space.x3,
        ),
        child: Builder(
          builder: (context) {
            final paste = TourAnchor(
              target: TourTarget.todayPaste,
              child: FcButton(
                key: const Key('paste-capture'),
                label: 'Paste capture',
                icon: FcIcons.paste,
                onPressed: () =>
                    unawaited(PasteFlow.fromClipboard(context, ref)),
              ),
            );
            final add = TourAnchor(
              target: TourTarget.todayAddFood,
              child: FcButton.secondary(
                key: const Key('today-add-food'),
                label: 'Add food',
                onPressed: () {
                  final now = ref.read(clockProvider)();
                  ref
                      .read(logTargetProvider.notifier)
                      .set(LogTarget(dash.today, MealSlot.fromTime(now)));
                  ref.read(tabProvider.notifier).go(AppTab.log);
                },
              ),
            );
            // Large text: stack the two actions so neither label truncates.
            if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [paste, Gap.v8, add],
              );
            }
            return Row(
              children: [
                Expanded(flex: 3, child: paste),
                Gap.h12,
                Expanded(flex: 2, child: add),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Meal extends ConsumerWidget {
  const _Meal({required this.slot, required this.entries, required this.day});
  final MealSlot slot;
  final List<LogEntry> entries;
  final DateTime day;

  static FoodOrigin? _origin(LogEntry e) {
    if (e.external) return FoodOrigin.health;
    if (e.captureConfidence != null) return FoodOrigin.ai;
    if (e.recipeId != null) return FoodOrigin.recipe;
    if (e.inline || e.foodId == null) return FoodOrigin.custom;
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    return MealSection(
      title: slot.label,
      onAdd: () {
        ref.read(logTargetProvider.notifier).set(LogTarget(day, slot));
        ref.read(tabProvider.notifier).go(AppTab.log);
      },
      menu: PopupMenuButton<String>(
        tooltip: '${slot.label} options',
        icon: Icon(FcIcons.more, color: c.textSecondary),
        onSelected: (v) async {
          if (v == 'copy') {
            final n = await ref
                .read(logRepoProvider)
                .copyMeal(
                  from: day,
                  slot: slot,
                  to: day.add(const Duration(days: 1)),
                );
            if (context.mounted) {
              showToast(
                context,
                'Copied $n item(s) to tomorrow',
                icon: FcIcons.copy,
              );
            }
          } else if (v == 'template') {
            await ref
                .read(foodRepoProvider)
                .saveTemplate(
                  '${slot.label} · ${Fmt.shortDay(day)}',
                  slot,
                  entries,
                );
            if (context.mounted) {
              showToast(
                context,
                'Saved as a meal template',
                icon: FcIcons.template,
              );
            }
          }
          ref.read(appActionsProvider).changed();
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'copy', child: Text('Copy to tomorrow')),
          PopupMenuItem(value: 'template', child: Text('Save as template')),
        ],
      ),
      entries: [
        for (final e in entries)
          MealEntryView(
            id: e.id,
            name: e.name,
            meta: [
              if (e.grams > 0) Fmt.grams(e.grams),
              'P ${(e.nutrients[NutrientKeys.protein] ?? 0).round()} g',
              if (e.external) 'Apple Health',
            ].join(' · '),
            kcal: e.kcal,
            origin: _origin(e),
            deletable: !e.external,
            onTap: () => unawaited(showEditEntrySheet(context, ref, e)),
            onDelete: () async {
              final logs = ref.read(logRepoProvider);
              final draft = LogDraft(
                name: e.name,
                slot: e.mealSlot,
                eatenAt: e.eatenAt,
                grams: e.grams,
                nutrients: e.nutrients,
                foodId: e.foodId,
                recipeId: e.recipeId,
                inline: e.inline,
              );
              await logs.delete(e.id);
              ref.read(appActionsProvider).changed();
              if (context.mounted) {
                showToast(
                  context,
                  'Deleted ${e.name}',
                  action: 'Undo',
                  onAction: () async {
                    await logs.add(draft);
                    ref.read(appActionsProvider).changed();
                  },
                );
              }
            },
          ),
      ],
    );
  }
}

class _Activity extends StatelessWidget {
  const _Activity({required this.dash});
  final Dashboard dash;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final steps = dash.stepsToday;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Activity'),
        FcCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (steps == null)
                Row(
                  children: [
                    Icon(
                      FcIcons.steps,
                      size: Sizes.icon,
                      color: c.textTertiary,
                    ),
                    Gap.h12,
                    Expanded(
                      child: Text(
                        'Connect Apple Health in Settings to track steps, sleep and workouts automatically.',
                        style: FcType.subhead.tint(c.textSecondary),
                      ),
                    ),
                  ],
                )
              else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Fmt.number(steps),
                      style: FcType.title2.tabular.tint(c.textPrimary),
                    ),
                    Gap.h4,
                    Padding(
                      padding: Insets.only(b: 2),
                      child: Text(
                        'of ${Fmt.number(dash.stepGoal)} steps',
                        style: FcType.footnote.tint(c.textTertiary),
                      ),
                    ),
                  ],
                ),
                Gap.v8,
                FcProgressBar(value: steps / dash.stepGoal, color: c.fiber),
              ],
              for (final w in dash.workoutsToday) ...[
                Gap.v12,
                Row(
                  children: [
                    Icon(
                      FcIcons.workout,
                      size: Sizes.iconSmall + 2,
                      color: c.textSecondary,
                    ),
                    Gap.h8,
                    Expanded(
                      child: Text(
                        '${_workoutName(w.activityType)} · ${w.end.difference(w.start).inMinutes} min${w.kcal != null ? ' · ${w.kcal!.round()} kcal' : ''}',
                        style: FcType.subhead.tint(c.textPrimary),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static String _workoutName(String raw) {
    final s = raw
        .replaceAll('_', ' ')
        .replaceAllMapped(RegExp('([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
        .toLowerCase();
    return s.isEmpty ? 'Workout' : s[0].toUpperCase() + s.substring(1);
  }
}

class _CloseDayButton extends ConsumerWidget {
  const _CloseDayButton({required this.dash});
  final Dashboard dash;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    return Column(
      children: [
        TourAnchor(
          target: TourTarget.todayCloseDay,
          child: FcButton.secondary(
            key: const Key('close-day'),
            label: 'Close day',
            icon: FcIcons.quest,
            onPressed: () => unawaited(closeDayAndReveal(context, ref, dash)),
          ),
        ),
        Gap.v8,
        Text(
          'Scores today and reveals your match result.',
          style: FcType.footnote.tint(c.textTertiary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ClosedBanner extends StatelessWidget {
  const _ClosedBanner({required this.dash});
  final Dashboard dash;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final r =
        MatchResult.values.asNameMap()[dash.status?.matchResult] ??
        MatchResult.pending;
    return FcCard(
      child: Row(
        children: [
          MatchBadge(r, large: true),
          Gap.h12,
          Expanded(
            child: Text(
              'Day closed${dash.status?.score != null ? ' · ${dash.status!.score!.round()} pts' : ''}. See you tomorrow.',
              style: FcType.subhead.tint(c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

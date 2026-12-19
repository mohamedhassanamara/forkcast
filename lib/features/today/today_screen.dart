import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/core/widgets/ring.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/engine/targets.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
import 'package:forkcast/features/game/quest_tile.dart';
import 'package:forkcast/features/today/close_day.dart';
import 'package:forkcast/features/today/coach.dart';
import 'package:forkcast/features/today/entry_sheets.dart';
import 'package:forkcast/features/today/weight_sheet.dart';
import 'package:material_ui/material_ui.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(dashboardProvider);
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(appActionsProvider).foreground(),
          child: switch (dash) {
            AsyncValue(value: final Dashboard d) => _TodayBody(dash: d),
            AsyncError(:final error) => ListView(children: [EmptyState(art: EmptyArt.chart, title: 'Something went wrong', message: '$error')]),
            _ => ListView(padding: const EdgeInsets.all(16), children: const [LoadingBlock(height: 260), SizedBox(height: 12), LoadingBlock()]),
          },
        ),
      ),
    );
  }
}

class _TodayBody extends ConsumerWidget {
  const _TodayBody({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final d = dash;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _Header(dash: d),
        const SizedBox(height: 12),
        if (d.underFuelNote != null) ...[
          _Note(icon: Icons.favorite_outline, color: FcColors.info, text: d.underFuelNote!),
          const SizedBox(height: 12),
        ],
        if (d.restDay) ...[
          const _Note(icon: Icons.hotel, color: FcColors.violet, text: 'Rest / sick day: your streak is protected and today is not scored. Log if you can, rest if you need.'),
          const SizedBox(height: 12),
        ],
        _Hero(dash: d),
        const SizedBox(height: 12),
        _QuickActions(dash: d),
        const SizedBox(height: 12),
        CoachCard(dash: d),
        if (d.quests.isNotEmpty) ...[
          const SizedBox(height: 12),
          SectionCard(
            title: 'Quests',
            icon: Icons.flag_outlined,
            trailing: Text('${d.quests.where((q) => q.status.name == 'done').length}/${d.quests.length}', style: t.textTheme.labelLarge),
            child: Column(children: [for (final q in d.quests) QuestTile(quest: q)]),
          ),
        ],
        if (d.gaps.isNotEmpty && !d.dayClosed) ...[
          const SizedBox(height: 12),
          GapFixerCard(gaps: d.gaps, day: d.today),
        ],
        const SizedBox(height: 12),
        MicroStrip(dash: d),
        const SizedBox(height: 12),
        for (final slot in MealSlot.values) ...[
          _MealSection(slot: slot, entries: d.summary.entries.where((e) => e.mealSlot == slot).toList(), day: d.today),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 4),
        _Activity(dash: d),
        const SizedBox(height: 16),
        if (!d.dayClosed)
          FilledButton.icon(
            key: const Key('close-day'),
            onPressed: () => unawaited(closeDayAndReveal(context, ref, d)),
            icon: const Icon(Icons.sports_score),
            label: const Text('Close day'),
          )
        else
          _ClosedBanner(dash: d),
      ],
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final name = dash.profile.displayName.trim();
    final hour = dash.now.hour;
    final greet = hour < 12 ? 'Good morning' : hour < 18 ? 'Good afternoon' : 'Good evening';
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(Fmt.day(dash.today).toUpperCase(), style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant, letterSpacing: 1.2)),
          Text(name.isEmpty ? greet : '$greet, $name', style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        ]),
      ),
      Pill(dash.game.rank.label, color: FcColors.violet, icon: Icons.military_tech),
      PopupMenuButton<String>(
        tooltip: 'Day options',
        onSelected: (v) async {
          final days = ref.read(dayServiceProvider);
          if (v == 'rest') {
            final ok = await days.setRestDay(dash.today, !dash.restDay);
            if (!ok && context.mounted) showSnack(context, 'You’ve used all 3 rest days this month.');
          } else if (v == 'reopen') {
            await days.reopenDay(dash.today);
          }
          ref.read(appActionsProvider).changed();
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'rest', child: Text(dash.restDay ? 'Undo rest / sick day' : 'Mark rest / sick day')),
          if (dash.dayClosed) const PopupMenuItem(value: 'reopen', child: Text('Reopen day')),
        ],
      ),
    ]);
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.color, required this.text});
  final IconData icon;
  final Color color;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ]),
      );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final d = dash;
    final target = d.kcalTarget;
    final eaten = d.summary.kcal;
    final band = TargetEngine.band(target, d.profile.goal);
    final left = target - eaten;
    final proj = d.projection;
    return SectionCard(
      child: Column(children: [
        Row(children: [
          CalorieRing(
            consumed: eaten,
            target: target,
            bandLo: band.lo,
            bandHi: band.hi,
            size: 168,
            child: Semantics(
              label: '${eaten.round()} of ${target.round()} calories eaten, ${left.round().abs()} ${left >= 0 ? 'left' : 'over'}',
              excludeSemantics: true,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                AnimatedCount(left.abs(), style: t.textTheme.headlineMedium),
                Text(left >= 0 ? 'kcal left' : 'kcal over', style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text('${Fmt.number(eaten)} / ${Fmt.number(target)}', style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ]),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(children: [
              _Macro(label: 'Protein', value: d.summary.protein, target: d.targets.proteinG, color: FcColors.protein),
              _Macro(label: 'Carbs', value: d.summary.totals.get(NutrientKeys.carbs), target: d.targets.carbsG, color: FcColors.carbs),
              _Macro(label: 'Fat', value: d.summary.totals.get(NutrientKeys.fat), target: d.targets.fatG, color: FcColors.fat),
              _Macro(label: 'Fiber', value: d.summary.totals.get(NutrientKeys.fiber), target: d.targets.fiberG, color: FcColors.fiber),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: t.colorScheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Pill(d.dayClosed ? (MatchResult.values.asNameMap()[d.status?.matchResult]?.label ?? 'Closed') : 'Projected ${proj.projected.label}', color: FcColors.result(d.dayClosed ? (MatchResult.values.asNameMap()[d.status?.matchResult] ?? MatchResult.pending) : proj.projected)),
            const SizedBox(width: 10),
            Expanded(child: Text(d.dayClosed ? 'Day closed. See you tomorrow.' : proj.text, style: t.textTheme.bodySmall)),
          ]),
        ),
        if (d.activityAdjustment != 0) ...[
          const SizedBox(height: 8),
          Text('Includes ${d.activityAdjustment > 0 ? '+' : ''}${d.activityAdjustment.round()} kcal activity adjustment', style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ],
      ]),
    );
  }
}

class _Macro extends StatelessWidget {
  const _Macro({required this.label, required this.value, required this.target, required this.color});
  final String label;
  final double value;
  final double target;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Semantics(
      label: '$label ${value.round()} of ${target.round()} grams',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Flexible(child: Text(label, style: t.textTheme.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 4),
            const Spacer(),
            Flexible(
              flex: 3,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text('${value.round()}/${target.round()} g', style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ),
            ),
          ]),
          const SizedBox(height: 4),
          ThinBar(value: target <= 0 ? 0 : value / target, color: color, height: 6),
        ]),
      ),
    );
  }
}

class _QuickActions extends ConsumerWidget {
  const _QuickActions({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hide = dash.profile.hideWeight;
    return Row(children: [
      Expanded(
        flex: 3,
        child: FilledButton.icon(
          key: const Key('paste-capture'),
          onPressed: () => unawaited(PasteFlow.fromClipboard(context, ref)),
          icon: const Icon(Icons.content_paste_go),
          label: const Text('Paste capture'),
        ),
      ),
      const SizedBox(width: 8),
      _Square(icon: Icons.bolt, label: 'Quick add', onTap: () => unawaited(showQuickAddSheet(context, ref, day: dash.today))),
      const SizedBox(width: 8),
      _Square(
        icon: dash.weighedInToday ? Icons.check : Icons.monitor_weight_outlined,
        label: dash.weighedInToday ? (hide ? 'Weighed' : Fmt.weight(dash.trend.points.last.raw, imperial: dash.profile.units == 'imperial')) : 'Weigh in',
        onTap: () => unawaited(showWeightSheet(context, ref)),
      ),
    ]);
  }
}

class _Square extends StatelessWidget {
  const _Square({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: t.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: SizedBox(
            width: 76,
            height: 52,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 20),
              Text(label, style: t.textTheme.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
        ),
      ),
    );
  }
}

class _MealSection extends ConsumerWidget {
  const _MealSection({required this.slot, required this.entries, required this.day});
  final MealSlot slot;
  final List<LogEntry> entries;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final kcal = entries.fold<double>(0, (a, e) => a + e.kcal);
    void addFood() {
      ref.read(logTargetProvider.notifier).set(LogTarget(day, slot));
      ref.read(tabProvider.notifier).go(AppTab.log);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        child: Column(children: [
          Row(children: [
            Flexible(child: Text(slot.label, style: t.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            if (entries.isNotEmpty) Flexible(child: Text(Fmt.kcal(kcal), maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant))),
            const Spacer(),
            if (entries.isNotEmpty)
              PopupMenuButton<String>(
                tooltip: '${slot.label} options',
                icon: const Icon(Icons.more_horiz),
                onSelected: (v) async {
                  if (v == 'copy') {
                    final n = await ref.read(logRepoProvider).copyMeal(from: day, slot: slot, to: day.add(const Duration(days: 1)));
                    if (context.mounted) showSnack(context, 'Copied $n item(s) to tomorrow');
                  } else if (v == 'template') {
                    await ref.read(foodRepoProvider).saveTemplate('${slot.label} · ${Fmt.shortDay(day)}', slot, entries);
                    if (context.mounted) showSnack(context, 'Saved as a meal template');
                  }
                  ref.read(appActionsProvider).changed();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'copy', child: Text('Copy to tomorrow')),
                  PopupMenuItem(value: 'template', child: Text('Save as template')),
                ],
              ),
            IconButton(tooltip: 'Add to ${slot.label}', onPressed: addFood, icon: const Icon(Icons.add_circle_outline)),
          ]),
          for (final e in entries)
            Dismissible(
              key: ValueKey('entry-${e.id}'),
              direction: e.external ? DismissDirection.none : DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                color: FcColors.loss.withValues(alpha: 0.2),
                child: const Icon(Icons.delete_outline, color: FcColors.loss),
              ),
              onDismissed: (_) async {
                final logs = ref.read(logRepoProvider);
                final draft = LogDraft(name: e.name, slot: e.mealSlot, eatenAt: e.eatenAt, grams: e.grams, nutrients: e.nutrients, foodId: e.foodId, recipeId: e.recipeId, inline: e.inline);
                await logs.delete(e.id);
                ref.read(appActionsProvider).changed();
                if (context.mounted) {
                  showSnack(context, 'Deleted ${e.name}', action: SnackBarAction(label: 'Undo', onPressed: () async {
                    await logs.add(draft);
                    ref.read(appActionsProvider).changed();
                  }));
                }
              },
              child: ListTile(
                contentPadding: const EdgeInsets.only(right: 12),
                dense: true,
                onTap: () => unawaited(showEditEntrySheet(context, ref, e)),
                title: Text(e.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text([
                  if (e.grams > 0) Fmt.grams(e.grams),
                  'P ${(e.nutrients[NutrientKeys.protein] ?? 0).round()} g',
                  if (e.external) 'Apple Health',
                  if (e.captureConfidence != null) 'AI',
                ].join(' · ')),
                trailing: Text(Fmt.number(e.kcal), style: t.textTheme.titleSmall),
              ),
            ),
          if (entries.isEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('Nothing yet', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ),
            ),
        ]),
      ),
    );
  }
}

class _Activity extends StatelessWidget {
  const _Activity({required this.dash});
  final Dashboard dash;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final steps = dash.stepsToday;
    return SectionCard(
      title: 'Activity',
      icon: Icons.directions_walk,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (steps == null)
          Text('Connect Apple Health in Settings to track steps, sleep and workouts automatically.', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant))
        else ...[
          Row(children: [
            Text(Fmt.number(steps), style: t.textTheme.titleLarge),
            Text(' / ${Fmt.number(dash.stepGoal)} steps', style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ]),
          const SizedBox(height: 6),
          ThinBar(value: steps / dash.stepGoal, color: FcColors.win),
        ],
        for (final w in dash.workoutsToday) ...[
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.fitness_center, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text('${_workoutName(w.activityType)} · ${w.end.difference(w.start).inMinutes} min${w.kcal != null ? ' · ${w.kcal!.round()} kcal' : ''}')),
          ]),
        ],
      ]),
    );
  }

  static String _workoutName(String raw) {
    final s = raw.replaceAll('_', ' ').replaceAllMapped(RegExp('([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}').toLowerCase();
    return s.isEmpty ? 'Workout' : s[0].toUpperCase() + s.substring(1);
  }
}

class _ClosedBanner extends StatelessWidget {
  const _ClosedBanner({required this.dash});
  final Dashboard dash;
  @override
  Widget build(BuildContext context) {
    final r = MatchResult.values.asNameMap()[dash.status?.matchResult] ?? MatchResult.pending;
    return SectionCard(
      child: Row(children: [
        Icon(Icons.sports_score, color: FcColors.result(r)),
        const SizedBox(width: 12),
        Expanded(child: Text('Day closed: ${r.label}${dash.status?.score != null ? ' · ${dash.status!.score!.round()} pts' : ''}')),
      ]),
    );
  }
}

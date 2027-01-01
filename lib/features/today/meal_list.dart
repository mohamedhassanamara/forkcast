import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/log/log_actions.dart';
import 'package:forkcast/features/log/log_screen.dart';
import 'package:forkcast/features/today/entry_sheets.dart';
import 'package:material_ui/material_ui.dart';

/// The day's entries as foods for the plate, biggest first by energy.
List<PlateItem> plateItems(Iterable<LogEntry> entries, FoodIcons icons) => [
      for (final e in entries) PlateItem(id: e.id, art: icons.of(e.name, foodId: e.foodId), weight: e.kcal),
    ];

/// Meals of one day (today or a past one) with add, edit, delete and undo.
class MealList extends StatelessWidget {
  const MealList({required this.entries, required this.day, super.key});
  final List<LogEntry> entries;
  final DateTime day;

  @override
  Widget build(BuildContext context) => Column(children: [
        for (final slot in MealSlot.values)
          Padding(
            padding: Insets.only(b: Space.x3),
            child: _Meal(slot: slot, day: day, entries: [for (final e in entries) if (e.mealSlot == slot) e]),
          ),
      ]);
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
    final today = dayOf(ref.read(clockProvider)());
    final icons = ref.foodIcons;
    return MealSection(
      title: slot.label,
      onAdd: () => unawaited(openLog(context, LogTarget(day, slot))),
      menu: PopupMenuButton<String>(
        tooltip: '${slot.label} options',
        icon: Icon(FcIcons.more, color: c.textSecondary),
        onSelected: (v) async {
          if (v == 'template') {
            await ref.read(foodRepoProvider).saveTemplate('${slot.label} · ${Fmt.shortDay(day)}', slot, entries);
            ref.read(appActionsProvider).changed();
            if (context.mounted) showToast(context, 'Saved. Find it under Your meals when you add food.', icon: FcIcons.template);
            return;
          }
          final to = v == 'today' ? today : addDays(day, 1);
          await LogActions(ref, context).copyMeal(day, slot, to, sameDay(to, today) ? 'today' : sameDay(to, addDays(today, 1)) ? 'tomorrow' : Fmt.shortDay(to));
        },
        itemBuilder: (_) => [
          if (!sameDay(day, today)) const PopupMenuItem(value: 'today', child: Text('Copy to today')),
          PopupMenuItem(value: 'copy', child: Text(sameDay(day, today) ? 'Copy to tomorrow' : 'Copy to the next day')),
          const PopupMenuItem(value: 'template', child: Text('Save as a meal')),
        ],
      ),
      entries: [
        for (final e in entries)
          MealEntryView(
            id: e.id,
            name: e.name,
            meta: [
              if (e.grams > 0) Fmt.grams(e.grams),
              '${(e.nutrients[NutrientKeys.protein] ?? 0).round()} g protein',
              if (e.external) 'from ${Phone.health}',
            ].join(' · '),
            kcal: e.kcal,
            art: icons.of(e.name, foodId: e.foodId),
            origin: _origin(e),
            deletable: !e.external,
            onTap: () => unawaited(showEditEntrySheet(context, ref, e)),
            onDelete: () => unawaited(LogActions(ref, context).delete(e)),
          ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:material_ui/material_ui.dart';

/// Every way of adding, changing or removing an entry goes through here, so
/// all of them can be undone the same way. Holds no [WidgetRef]: undo still
/// works after the screen that started it has closed.
class LogActions {
  LogActions(WidgetRef ref, BuildContext context)
      : _logs = ref.read(logRepoProvider),
        _app = ref.read(appActionsProvider),
        _now = ref.read(clockProvider),
        _toast = Toaster.of(context);

  final LogRepository _logs;
  final AppActions _app;
  final DateTime Function() _now;
  final Toaster _toast;

  /// The time to store for an entry on [day]: now for today, the usual meal
  /// time for other days. After midnight, a meal booked on the evening before
  /// keeps its real time.
  DateTime timeFor(DateTime day, MealSlot slot) {
    final now = _now();
    if (sameDay(day, now) || isLateFor(day, now)) return now;
    return atMinute(dayOf(day), slot.defaultMinuteOfDay);
  }

  /// Between midnight and 4 am the evening before is still "today" for many.
  static bool isLateFor(DateTime day, DateTime now) => now.hour < 4 && sameDay(day, addDays(dayOf(now), -1));

  void _undoable(String message, Future<void> Function() undo, {IconData icon = FcIcons.check}) => _toast.show(
        message,
        icon: icon,
        action: 'Undo',
        onAction: () => unawaited(undo().then((_) => _app.changed())),
      );

  Future<List<int>> add(List<LogDraft> drafts, {String? message, bool quiet = false}) async {
    final ids = [for (final d in drafts) await _logs.add(d)];
    _app.changed();
    Haptics.success();
    Sounds.play(Sfx.plate);
    if (!quiet) _undoable(message ?? 'Added ${drafts.length == 1 ? drafts.first.name : '${drafts.length} foods'}', () => _logs.deleteAll(ids));
    return ids;
  }

  Future<void> logUsual(UsualMeal meal, MealSlot slot, DateTime day) async {
    final ids = await _logs.logAgain(meal.entries, at: timeFor(day, slot), slot: slot, day: day);
    _app.changed();
    Haptics.success();
    Sounds.play(Sfx.plate);
    _undoable('Added your usual ${slot.label.toLowerCase()}', () => _logs.deleteAll(ids));
  }

  Future<void> copyMeal(DateTime from, MealSlot slot, DateTime to, String label) async {
    final ids = await _logs.copyMeal(from: from, slot: slot, to: to);
    _app.changed();
    _undoable('Copied ${plural(ids.length, 'food')} to $label', () => _logs.deleteAll(ids), icon: FcIcons.copy);
  }

  Future<void> edit(LogEntry before, {double? grams, MealSlot? slot, DateTime? eatenAt, DateTime? day}) async {
    await _logs.update(before.id, grams: grams, slot: slot, eatenAt: eatenAt, day: day);
    _app.changed();
    _undoable('Changed ${before.name}', () => _logs.restore([before]));
  }

  Future<void> delete(LogEntry e) async {
    // The row as it is now, so undo brings back exactly this.
    final current = await _logs.get(e.id);
    if (current == null) return;
    await _logs.delete(e.id);
    _app.changed();
    _undoable('Deleted ${e.name}', () => _logs.restore([current]), icon: FcIcons.delete);
  }
}

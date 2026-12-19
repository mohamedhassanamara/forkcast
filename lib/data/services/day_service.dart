import 'package:drift/drift.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/quest_generator.dart';

/// Day lifecycle: close day, rest/sick day toggle, reveal, manual quests.
class DayService {
  DayService(this.db);
  final AppDatabase db;

  /// Rest/sick days allowed per calendar month.
  static const maxRestDaysPerMonth = 3;

  Future<DayStatus?> status(DateTime day) =>
      (db.select(db.dayStatuses)..where((s) => s.date.equals(dateKey(day)))).getSingleOrNull();

  Future<void> _upsert(DateTime day, DayStatusesCompanion c) => db.into(db.dayStatuses).insert(
        c.copyWith(date: Value(dateKey(day))),
        onConflict: DoUpdate((_) => c),
      );

  /// Mark the day complete. Scoring happens on the next engine refresh.
  Future<void> closeDay(DateTime day, {DateTime? at}) =>
      _upsert(day, DayStatusesCompanion(markedComplete: const Value(true), closedAt: Value(at ?? DateTime.now()), revealed: const Value(false)));

  Future<void> reopenDay(DateTime day) => _upsert(
        day,
        const DayStatusesCompanion(markedComplete: Value(false), closedAt: Value(null), matchResult: Value(null), score: Value(null)),
      );

  Future<void> markRevealed(DateTime day) => _upsert(day, const DayStatusesCompanion(revealed: Value(true)));

  Future<int> restDaysInMonth(DateTime day) async {
    final from = dateKey(DateTime(day.year, day.month));
    final to = dateKey(DateTime(day.year, day.month + 1, 0));
    final rows = await (db.select(db.dayStatuses)..where((s) => s.date.isBetweenValues(from, to) & s.restDay.equals(true))).get();
    return rows.length;
  }

  /// Returns false when the monthly allowance is used up.
  Future<bool> setRestDay(DateTime day, bool on) async {
    final current = await status(day);
    if (on && !(current?.restDay ?? false) && await restDaysInMonth(day) >= maxRestDaysPerMonth) return false;
    await _upsert(day, DayStatusesCompanion(restDay: Value(on)));
    return true;
  }

  /// Self-reported quest completion (only for manual-verification quests).
  Future<void> completeManualQuest(String id) async {
    final q = await (db.select(db.quests)..where((x) => x.id.equals(id))).getSingleOrNull();
    if (q == null || q.verification != QuestVerification.manual.name) return;
    await (db.update(db.quests)..where((x) => x.id.equals(id))).write(const QuestsCompanion(manualDone: Value(true)));
  }
}

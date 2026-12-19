import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';

NutrientMap decodeNutrients(String json) {
  final m = jsonDecode(json) as Map<String, dynamic>;
  return {for (final e in m.entries) e.key: (e.value as num?)?.toDouble()};
}

String encodeNutrients(NutrientMap m) => jsonEncode(m);

extension LogEntryX on LogEntry {
  NutrientMap get nutrients => decodeNutrients(nutrientsJson);
  MealSlot get mealSlot => MealSlot.tryParse(slot) ?? MealSlot.snack;
  double get kcal => nutrients[NutrientKeys.energy] ?? 0;
}

class LogDraft {
  const LogDraft({
    required this.name,
    required this.slot,
    required this.eatenAt,
    required this.grams,
    required this.nutrients,
    this.foodId,
    this.recipeId,
    this.inline = false,
    this.external = false,
    this.captureConfidence,
    this.captureBatchId,
    this.externalUuid,
  });

  final String name;
  final MealSlot slot;
  final DateTime eatenAt;
  final double grams;

  /// Nutrients for the logged amount (snapshot).
  final NutrientMap nutrients;
  final int? foodId;
  final int? recipeId;
  final bool inline;
  final bool external;
  final double? captureConfidence;
  final int? captureBatchId;
  final String? externalUuid;
}

/// Per-day intake summary used by the engines.
class DaySummary {
  const DaySummary({required this.day, required this.entries, required this.totals});
  final DateTime day;
  final List<LogEntry> entries;
  final NutrientTotals totals;

  double get kcal => totals.get(NutrientKeys.energy);
  double get protein => totals.get(NutrientKeys.protein);
  Set<MealSlot> get slots => entries.map((e) => e.mealSlot).toSet();
  int get slotCount => slots.length;
}

class LogRepository {
  LogRepository(this.db, {this.onChanged});
  final AppDatabase db;

  /// Called after every write with the affected entry id and op
  /// (`upsert` / `delete`), used to enqueue Health sync.
  final Future<void> Function(int id, String op)? onChanged;

  Future<int> add(LogDraft d) async {
    final id = await db.into(db.logEntries).insert(LogEntriesCompanion.insert(
          date: dateKey(d.eatenAt),
          slot: d.slot.name,
          eatenAt: d.eatenAt,
          loggedAt: DateTime.now(),
          foodId: Value(d.foodId),
          recipeId: Value(d.recipeId),
          inline: Value(d.inline),
          external: Value(d.external),
          name: d.name,
          grams: d.grams,
          nutrientsJson: encodeNutrients(d.nutrients),
          captureConfidence: Value(d.captureConfidence),
          captureBatchId: Value(d.captureBatchId),
          externalUuid: Value(d.externalUuid),
          healthSyncState: Value(d.external ? 'external' : 'pending'),
        ));
    if (!d.external) await onChanged?.call(id, 'upsert');
    return id;
  }

  Future<LogEntry?> get(int id) => (db.select(db.logEntries)..where((e) => e.id.equals(id))).getSingleOrNull();

  /// Change grams (rescales the snapshot), slot or time.
  Future<void> update(int id, {double? grams, MealSlot? slot, DateTime? eatenAt, String? name}) async {
    final e = await get(id);
    if (e == null || e.external) return;
    var nutrients = e.nutrients;
    if (grams != null && grams > 0 && e.grams > 0 && grams != e.grams) {
      nutrients = NutrientMath.scale(nutrients, grams / e.grams);
    }
    await (db.update(db.logEntries)..where((x) => x.id.equals(id))).write(LogEntriesCompanion(
          grams: Value(grams ?? e.grams),
          slot: Value((slot ?? e.mealSlot).name),
          eatenAt: Value(eatenAt ?? e.eatenAt),
          date: Value(dateKey(eatenAt ?? e.eatenAt)),
          name: Value(name ?? e.name),
          nutrientsJson: Value(encodeNutrients(nutrients)),
          healthSyncState: const Value('pending'),
        ));
    await onChanged?.call(id, 'upsert');
  }

  Future<void> delete(int id) async {
    final e = await get(id);
    if (e == null) return;
    // Enqueue first so the Health sample UUIDs are captured before the row
    // disappears.
    if (!e.external) await onChanged?.call(id, 'delete');
    await (db.delete(db.logEntries)..where((x) => x.id.equals(id))).go();
  }

  Future<List<LogEntry>> forDay(DateTime day) => (db.select(db.logEntries)
        ..where((e) => e.date.equals(dateKey(day)))
        ..orderBy([(e) => OrderingTerm(expression: e.eatenAt)]))
      .get();

  Future<List<LogEntry>> between(DateTime from, DateTime to) => (db.select(db.logEntries)
        ..where((e) => e.date.isBetweenValues(dateKey(from), dateKey(to)))
        ..orderBy([(e) => OrderingTerm(expression: e.eatenAt)]))
      .get();

  Future<Map<int, DaySummary>> summaries(DateTime from, DateTime to) async {
    final entries = await between(from, to);
    final byDay = <int, List<LogEntry>>{};
    for (final e in entries) {
      byDay.putIfAbsent(e.date, () => []).add(e);
    }
    return {
      for (final e in byDay.entries)
        e.key: DaySummary(day: fromDateKey(e.key), entries: e.value, totals: NutrientTotals.of(e.value.map((x) => x.nutrients))),
    };
  }

  Future<DaySummary> summary(DateTime day) async {
    final entries = await forDay(day);
    return DaySummary(day: dayOf(day), entries: entries, totals: NutrientTotals.of(entries.map((x) => x.nutrients)));
  }

  /// Copy every entry of [slot] on [from] to [toSlot] on [to].
  Future<int> copyMeal({required DateTime from, required MealSlot slot, required DateTime to, MealSlot? toSlot}) async {
    final src = (await forDay(from)).where((e) => e.mealSlot == slot && !e.external).toList();
    for (final e in src) {
      final t = DateTime(to.year, to.month, to.day, e.eatenAt.hour, e.eatenAt.minute);
      await add(LogDraft(
        name: e.name,
        slot: toSlot ?? slot,
        eatenAt: t,
        grams: e.grams,
        nutrients: e.nutrients,
        foodId: e.foodId,
        recipeId: e.recipeId,
        inline: e.inline,
      ));
    }
    return src.length;
  }

  Future<int> countAll() async {
    final c = db.logEntries.id.count();
    return (await (db.selectOnly(db.logEntries)..addColumns([c])).getSingle()).read(c) ?? 0;
  }

  /// Top calorie sources between two days.
  Future<List<({String name, double kcal})>> topSources(DateTime from, DateTime to, {int limit = 5}) async {
    final entries = await between(from, to);
    final by = <String, double>{};
    for (final e in entries) {
      by[e.name] = (by[e.name] ?? 0) + e.kcal;
    }
    final list = by.entries.map((e) => (name: e.key, kcal: e.value)).toList()..sort((a, b) => b.kcal.compareTo(a.kcal));
    return list.take(limit).toList();
  }
}

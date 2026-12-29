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
    this.day,
  });

  /// The day this counts towards when it differs from [eatenAt]'s date: a
  /// meal at 00:40 can belong to the evening before.
  final DateTime? day;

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

/// A meal the user keeps coming back to.
class UsualMeal {
  const UsualMeal(this.entries, this.days, this.lastDate);
  final List<LogEntry> entries;

  /// How many of the last 28 days had it.
  final int days;
  final int lastDate;

  double get kcal => entries.fold(0, (a, e) => a + e.kcal);
}

/// Per-day intake summary used by the engines.
class DaySummary {
  const DaySummary({required this.day, required this.entries, required this.totals, this.supplements = const []});
  final DateTime day;
  final List<LogEntry> entries;

  /// Doses taken that day, oldest first. Their nutrients are in [totals].
  final List<SupplementEntry> supplements;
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
          date: dateKey(d.day ?? d.eatenAt),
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

  /// Change grams (rescales the snapshot), slot or time. The entry keeps its
  /// day unless [eatenAt] or [day] is given: re-deriving it from the stored
  /// instant would move entries around after a time-zone change.
  Future<void> update(int id, {double? grams, MealSlot? slot, DateTime? eatenAt, DateTime? day, String? name}) async {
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
          date: Value(day != null ? dateKey(day) : (eatenAt == null ? e.date : dateKey(eatenAt))),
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
    // Remember removed imports, or the next Health sync would bring them back.
    if (e.externalUuid != null) {
      await db.into(db.ignoredSamples).insertOnConflictUpdate(IgnoredSamplesCompanion.insert(uuid: e.externalUuid!));
    }
    await (db.delete(db.logEntries)..where((x) => x.id.equals(id))).go();
  }

  /// Undo: put [entries] back exactly as they were, same id included. Works
  /// for deleted and for edited entries. Health samples are rewritten.
  Future<void> restore(List<LogEntry> entries) async {
    for (final e in entries) {
      final current = await get(e.id);
      await db.into(db.logEntries).insertOnConflictUpdate(e.copyWith(
            healthSyncState: e.external ? 'external' : 'pending',
            // Samples of a deleted entry are already queued for removal.
            healthUuidsJson: e.external ? e.healthUuidsJson : (current?.healthUuidsJson ?? '[]'),
          ));
      if (e.externalUuid != null) await (db.delete(db.ignoredSamples)..where((x) => x.uuid.equals(e.externalUuid!))).go();
      if (!e.external) await onChanged?.call(e.id, 'upsert');
    }
  }

  /// Undo for adds.
  Future<void> deleteAll(Iterable<int> ids) async {
    for (final id in ids) {
      await delete(id);
    }
  }

  Future<List<LogEntry>> forDay(DateTime day) => (db.select(db.logEntries)
        ..where((e) => e.date.equals(dateKey(day)))
        ..orderBy([(e) => OrderingTerm(expression: e.eatenAt)]))
      .get();

  Future<List<LogEntry>> between(DateTime from, DateTime to) => (db.select(db.logEntries)
        ..where((e) => e.date.isBetweenValues(dateKey(from), dateKey(to)))
        ..orderBy([(e) => OrderingTerm(expression: e.eatenAt)]))
      .get();

  Future<List<SupplementEntry>> _supplements(DateTime from, DateTime to) => (db.select(db.supplementEntries)
        ..where((e) => e.date.isBetweenValues(dateKey(from), dateKey(to)))
        ..orderBy([(e) => OrderingTerm(expression: e.at), (e) => OrderingTerm(expression: e.id)]))
      .get();

  static DaySummary _summary(DateTime day, List<LogEntry> entries, List<SupplementEntry> supplements) => DaySummary(
        day: day,
        entries: entries,
        supplements: supplements,
        totals: NutrientTotals.of(entries.map((x) => x.nutrients), supplements: supplements.map((x) => decodeNutrients(x.nutrientsJson))),
      );

  /// Every day with food. A day with nothing but a supplement is not a logged
  /// day, so it is left out here; [summary] always has it.
  Future<Map<int, DaySummary>> summaries(DateTime from, DateTime to) async {
    final entries = await between(from, to);
    final pills = <int, List<SupplementEntry>>{};
    for (final s in await _supplements(from, to)) {
      pills.putIfAbsent(s.date, () => []).add(s);
    }
    final byDay = <int, List<LogEntry>>{};
    for (final e in entries) {
      byDay.putIfAbsent(e.date, () => []).add(e);
    }
    return {
      for (final e in byDay.entries)
        e.key: _summary(fromDateKey(e.key), e.value, pills[e.key] ?? const []),
    };
  }

  Future<DaySummary> summary(DateTime day) async => _summary(dayOf(day), await forDay(day), await _supplements(day, day));

  /// Copy every entry of [slot] on [from] to [toSlot] on [to]. Returns the new
  /// entry ids, for undo.
  Future<List<int>> copyMeal({required DateTime from, required MealSlot slot, required DateTime to, MealSlot? toSlot}) async {
    final src = (await forDay(from)).where((e) => e.mealSlot == slot && !e.external).toList();
    final ids = <int>[];
    for (final e in src) {
      final t = DateTime(to.year, to.month, to.day, e.eatenAt.hour, e.eatenAt.minute);
      ids.add(await add(LogDraft(
        name: e.name,
        slot: toSlot ?? slot,
        eatenAt: t,
        day: to,
        captureConfidence: e.captureConfidence,
        grams: e.grams,
        nutrients: e.nutrients,
        foodId: e.foodId,
        recipeId: e.recipeId,
        inline: e.inline,
      )));
    }
    return ids;
  }

  /// The meal usually eaten in [slot]: the set of foods that came back most
  /// often over the last four weeks, with the amounts of the latest time.
  /// Null until something was repeated.
  Future<UsualMeal?> usualMeal(MealSlot slot, DateTime today) async {
    final rows = await between(addDays(today, -28), addDays(today, -1));
    final byDay = <int, List<LogEntry>>{};
    for (final e in rows) {
      if (e.mealSlot == slot && !e.external && e.kcal > 0) byDay.putIfAbsent(e.date, () => []).add(e);
    }
    String key(LogEntry e) => e.foodId != null ? 'f${e.foodId}' : (e.recipeId != null ? 'r${e.recipeId}' : 'n${e.name.toLowerCase()}');
    UsualMeal? best;
    void consider(List<LogEntry> entries, int days, int last) {
      final b = best;
      // A spoon of oil on its own is not a meal.
      if (days < 2 || entries.fold<double>(0, (a, e) => a + e.kcal) < 100) return;
      // Prefer the whole meal; among equals the more recent one.
      final score = days * 10 + entries.length * 4;
      final bScore = b == null ? -1 : b.days * 10 + b.entries.length * 4;
      if (score > bScore || (score == bScore && last > b!.lastDate)) best = UsualMeal(entries, days, last);
    }

    final meals = <String, List<int>>{};
    final foods = <String, List<int>>{};
    for (final e in byDay.entries) {
      final ids = {for (final x in e.value) key(x)}.toList()..sort();
      meals.putIfAbsent(ids.join('+'), () => []).add(e.key);
      for (final id in ids) {
        foods.putIfAbsent(id, () => []).add(e.key);
      }
    }
    for (final m in meals.values) {
      consider(byDay[m.last]!, m.length, m.last);
    }
    // Nothing repeats exactly: the foods that are there on most days.
    final core = [for (final f in foods.entries) if (f.value.length >= 3 && f.value.length >= byDay.length * .4) f]..sort((a, b) => b.value.length.compareTo(a.value.length));
    if (best == null && core.isNotEmpty) {
      final entries = [for (final f in core.take(5)) byDay[f.value.last]!.firstWhere((x) => key(x) == f.key)];
      consider(entries, core.first.value.length, core.first.value.last);
    }
    return best;
  }

  /// Log copies of [entries] at [at]; returns the new ids for undo.
  Future<List<int>> logAgain(List<LogEntry> entries, {required DateTime at, required MealSlot slot, DateTime? day}) async => [
        for (final e in entries)
          await add(LogDraft(
            name: e.name,
            slot: slot,
            eatenAt: at,
            day: day,
            grams: e.grams,
            nutrients: e.nutrients,
            foodId: e.foodId,
            recipeId: e.recipeId,
            inline: e.inline,
            captureConfidence: e.captureConfidence,
          )),
      ];

  Future<int> countAll() async {
    final c = db.logEntries.id.count();
    return (await (db.selectOnly(db.logEntries)..addColumns([c])).getSingle()).read(c) ?? 0;
  }

  /// Top calorie sources between two days.
  Future<List<({String name, double kcal, int? foodId})>> topSources(DateTime from, DateTime to, {int limit = 5}) async {
    final entries = await between(from, to);
    final by = <String, double>{};
    final ids = <String, int?>{};
    for (final e in entries) {
      by[e.name] = (by[e.name] ?? 0) + e.kcal;
      ids[e.name] = e.foodId ?? ids[e.name];
    }
    final list = by.entries.map((e) => (name: e.key, kcal: e.value, foodId: ids[e.key])).toList()..sort((a, b) => b.kcal.compareTo(a.kcal));
    return list.take(limit).toList();
  }
}

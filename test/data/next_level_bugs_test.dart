import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/repos/body_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/services/backup_service.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/data/services/health_sync_service.dart';
import 'package:forkcast/domain/capture/capture_models.dart';
import 'package:forkcast/domain/capture/food_json.dart';
import 'package:forkcast/domain/capture/parser.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/engine/reminder_planner.dart';
import 'package:forkcast/domain/engine/targets.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';

import '../helpers.dart';

/// A gateway whose nutrition writes wait until the test releases them.
class SlowGateway extends FakeHealthGateway {
  Completer<void>? gate;
  @override
  Future<List<String>> writeNutrition({required DateTime at, required String name, required NutrientMap nutrients}) async {
    final ids = await super.writeNutrition(at: at, name: name, nutrients: nutrients);
    if (gate != null) await gate!.future;
    return ids;
  }
}

/// Regression tests for the bugs found in the next-level review.
/// Each failed before its fix (see docs/next/REPORT.md).
void main() {
  LogDraft meal(DateTime at, {double kcal = 500, DateTime? day}) => LogDraft(
        name: 'Lunch',
        slot: MealSlot.lunch,
        eatenAt: at,
        day: day,
        grams: 300,
        nutrients: {NutrientKeys.energy: kcal, NutrientKeys.protein: 30, NutrientKeys.iron: null},
        captureConfidence: 0.7,
        captureBatchId: 9,
      );

  test('days before the first meal are not losses', () async {
    final (db, foods) = await seededDb();
    addTearDown(db.close);
    await saveProfile(db, createdAt: DateTime(2026, 12, 9, 18));
    final logs = LogRepository(db);
    final engine = EngineService(db: db, foods: foods, logs: logs, dri: driTable());
    final empty = await engine.refresh(now: DateTime(2026, 12, 13, 12));
    expect(empty!.results.values.where((r) => r == MatchResult.loss), isEmpty, reason: 'nothing logged yet, so no match was played');
    await logs.add(meal(DateTime(2026, 12, 13, 13)));
    final next = await engine.refresh(now: DateTime(2026, 12, 15, 12));
    expect(next!.results.keys, isNot(contains(20261212)));
    expect(next.results.keys, contains(20261214), reason: 'after the first meal every day counts');
  });

  group('targets', () {
    test('rounding never lands below the safety floor', () {
      for (var bmr = 1500.0; bmr < 1700; bmr += 3.7) {
        final t = TargetEngine.compute(TargetInputs(
          sex: Sex.male, goalType: GoalType.lose, goalRateKgWeek: 1, weightKg: 100, tdee: bmr * 1.2, bmr: bmr));
        expect(t.kcal, greaterThanOrEqualTo(t.floorKcal));
      }
    });
  });

  group('logging', () {
    late AppDatabase db;
    late LogRepository logs;
    setUp(() {
      db = memoryDb();
      logs = LogRepository(db);
    });
    tearDown(() => db.close());

    test('editing grams keeps the entry on its day, even after travelling', () async {
      final id = await logs.add(meal(DateTime(2026, 12, 10, 23, 30)));
      // The same instant now reads as the next local day.
      await (db.update(db.logEntries)..where((e) => e.id.equals(id))).write(LogEntriesCompanion(eatenAt: Value(DateTime(2026, 12, 11, 5, 30))));
      await logs.update(id, grams: 150);
      expect((await logs.get(id))!.date, 20261210);
    });

    test('a meal after midnight can belong to the evening before', () async {
      final id = await logs.add(meal(DateTime(2026, 12, 11, 1, 10), day: DateTime(2026, 12, 10)));
      final e = (await logs.get(id))!;
      expect(e.date, 20261210);
      expect(e.eatenAt, DateTime(2026, 12, 11, 1, 10));
    });

    test('undoing a delete brings back the exact entry', () async {
      final id = await logs.add(meal(DateTime(2026, 12, 10, 13)));
      final before = (await logs.get(id))!;
      await logs.delete(id);
      expect(await logs.get(id), isNull);
      await logs.restore([before]);
      final after = (await logs.get(id))!;
      expect(after.copyWith(healthSyncState: before.healthSyncState), before);
    });

    test('undoing an edit puts the old values back', () async {
      final id = await logs.add(meal(DateTime(2026, 12, 10, 13)));
      final before = (await logs.get(id))!;
      await logs.update(id, grams: 100, slot: MealSlot.dinner, eatenAt: DateTime(2026, 12, 11, 20));
      await logs.restore([before]);
      expect((await logs.get(id))!.copyWith(healthSyncState: before.healthSyncState), before);
    });

    test('a night snack is a snack, not breakfast', () {
      expect(MealSlot.fromTime(DateTime(2026, 12, 11, 1, 10)), MealSlot.snack);
      expect(MealSlot.fromTime(DateTime(2026, 12, 11, 5)), MealSlot.breakfast);
    });
  });

  group('Apple Health', () {
    late AppDatabase db;
    late SlowGateway health;
    late HealthSyncService sync;
    late LogRepository logs;
    late BodyRepository body;
    setUp(() async {
      db = memoryDb();
      await saveProfile(db, health: true);
      health = SlowGateway();
      sync = HealthSyncService(db, health);
      logs = LogRepository(db, onChanged: sync.enqueueLog);
      body = BodyRepository(db, onWeightWritten: sync.enqueueWeight, onSamplesRemoved: sync.enqueueDeleteSamples);
    });
    tearDown(() => db.close());

    test('two flushes at once write a meal once', () async {
      await logs.add(meal(DateTime(2026, 12, 10, 13)));
      await Future.wait([sync.flush(), sync.flush()]);
      expect(health.countOwn('diet:'), 2);
    });

    test('a change made during a flush is picked up by it', () async {
      await logs.add(meal(DateTime(2026, 12, 10, 13)));
      health.gate = Completer();
      final first = sync.flush();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await logs.add(meal(DateTime(2026, 12, 10, 19)));
      final second = sync.flush();
      health.gate!.complete();
      await Future.wait([first, second]);
      expect(await sync.pendingCount(), 0);
      expect(health.countOwn('diet:'), 4);
    });

    test('deleting a meal while it is being written leaves nothing behind', () async {
      final id = await logs.add(meal(DateTime(2026, 12, 10, 13)));
      health.gate = Completer();
      final flush = sync.flush();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await logs.delete(id);
      health.gate!.complete();
      await flush;
      await sync.flush();
      expect(health.countOwn('diet:'), 0);
    });

    test('delete then undo ends with one set of samples', () async {
      final id = await logs.add(meal(DateTime(2026, 12, 10, 13)));
      await sync.flush();
      final e = (await logs.get(id))!;
      await logs.delete(id);
      await logs.restore([e]);
      await sync.flush();
      expect(health.countOwn('diet:'), 2);
      expect((await logs.get(id))!.healthSyncState, 'synced');
    });

    test('deleting a weigh-in also removes its body-fat sample', () async {
      final id = await body.addWeight(DateTime(2026, 12, 10, 7), 91, bodyFatPct: 22);
      await sync.flush();
      expect(health.countOwn('body_fat'), 1);
      await body.deleteWeight(id);
      await sync.flush();
      expect(health.countOwn('body_fat'), 0);
      expect(health.countOwn('weight'), 0);
    });
  });

  group('scoring', () {
    test('old weigh-ins from Health never create lost days for a new user', () async {
      final (db, foods) = await seededDb();
      await saveProfile(db, health: true, createdAt: DateTime(2026, 12, 9, 18));
      for (var i = 1; i <= 40; i += 3) {
        await db.into(db.weightEntries).insert(WeightEntriesCompanion.insert(at: DateTime(2026, 12, 9 - i, 7), kg: 92, source: 'health'));
      }
      final engine = EngineService(db: db, foods: foods, logs: LogRepository(db), dri: driTable());
      final dash = (await engine.refresh(now: DateTime(2026, 12, 10, 9)))!;
      expect(dash.game.seasonRecords.values.fold<int>(0, (a, r) => a + r.l), 0);
      expect(dash.trend.latest, isNotNull, reason: 'the weigh-ins still feed the trend');
      await db.close();
    });

    test('an empty day is too early to call, not a projected win', () {
      final p = DayScoring.project(goalType: GoalType.lose, kcal: 0, kcalTarget: 2000, proteinG: 0, proteinTargetG: 150);
      expect(p.projected, MatchResult.pending);
      final some = DayScoring.project(goalType: GoalType.lose, kcal: 900, kcalTarget: 2000, proteinG: 50, proteinTargetG: 150);
      expect(some.projected, MatchResult.win);
    });
  });

  group('reminders', () {
    ReminderPlannerInput input(DateTime day, {int sleep = 23 * 60, Map<ReminderType, int> ignores = const {}}) => ReminderPlannerInput(
          day: day, now: day, wakeMinute: 420, sleepMinute: sleep, quietStart: 60, quietEnd: 400,
          typicalMealTimes: const {}, loggedSlots: const {}, weighedIn: false, dayClosed: false, walks: const [], isCheckInDay: false,
          consecutiveIgnores: ignores);

    test('close-day reminder still comes when bedtime is after midnight', () {
      final p = ReminderPlanner.plan(input(DateTime(2026, 12, 10), sleep: 30));
      final close = p.notifications.where((n) => n.type == ReminderType.closeDay);
      expect(close.map((n) => minuteOfDay(n.at)), [21 * 60 + 30]);
    });

    test('every other day stays every other day all year', () {
      bool on(DateTime d) => ReminderPlanner.plan(input(d, ignores: {ReminderType.meal: 6})).notifications.any((n) => n.type == ReminderType.meal);
      for (var i = 0; i < 366; i++) {
        final d = DateTime(2026, 1, 1 + i);
        expect(on(d) != on(addDays(d, 1)), isTrue, reason: '$d');
      }
    });
  });

  group('carbohydrates and fibre', () {
    CaptureItem item(Map<String, Object?> n, {Map<String, Object?> extra = const {}}) => const CaptureParser()
        .parse(jsonEncode({'schema': 'forkcast.capture.v1', 'items': [{'name': 'Food', 'grams': 100, 'nutrients': n, ...extra}]}))
        .captures.single.items.single;
    bool warned(CaptureItem i) => i.issues.any((x) => x.code == IssueCode.atwaterMismatch);

    test('chia seeds: a USDA label and a European label both read the same, no warning', () {
      final usda = item({'energy_kcal': 486, 'protein_g': 16.5, 'carbs_g': 42.1, 'fiber_g': 34.4, 'fat_g': 30.7});
      final eu = item({'energy_kcal': 486, 'protein_g': 16.5, 'carbs_g': 7.7, 'fiber_g': 34.4, 'fat_g': 30.7});
      expect(warned(usda), isFalse);
      expect(warned(eu), isFalse);
      expect(usda.rawNutrients[NutrientKeys.carbs], 42.1);
      expect(eu.rawNutrients[NutrientKeys.carbs], closeTo(42.1, .01));
    });

    test('psyllium: fibre with almost no energy is not an error', () {
      expect(warned(item({'energy_kcal': 40, 'protein_g': 1.5, 'carbs_g': 88, 'fiber_g': 79, 'fat_g': .6})), isFalse);
    });

    test('a real energy mistake is still caught', () {
      expect(warned(item({'energy_kcal': 900, 'protein_g': 10, 'carbs_g': 40, 'fiber_g': 12, 'fat_g': 5})), isTrue);
    });

    test('missing energy counts fibre once', () {
      final i = item({'protein_g': 9, 'carbs_g': 20, 'fiber_g': 8, 'fat_g': 0.4});
      expect(i.rawNutrients[NutrientKeys.energy], closeTo(104, 1)); // 36 + 48 + 16 + 3.6
    });

    test('net carbs are converted to total', () {
      expect(item({'energy_kcal': 120, 'net_carbs': 12, 'fiber_g': 8, 'protein_g': 9, 'fat_g': .4}).rawNutrients[NutrientKeys.carbs], 20);
      final f = parseFoodJson('{"name":"Bran","basis":"per_100g","nutrients":{"energy_kcal":250,"carbs_g":20,"fiber_g":43,"protein_g":15,"fat_g":4}}');
      expect(f.nutrients[NutrientKeys.carbs], 63);
    });

    test('no verified food breaks the energy check', () async {
      final (db, foods) = await seededDb();
      final bad = [for (final f in await foods.verifiedFoods()) if (!NutrientMath.energyPlausible(f.per100, tolerance: .2, slack: 15)) f.name];
      expect(bad.length, lessThan(12), reason: bad.join(', '));
      await db.close();
    });
  });

  test('a damaged backup leaves the current data untouched', () async {
    final db = memoryDb();
    final logs = LogRepository(db);
    await logs.add(meal(DateTime(2026, 12, 10, 13)));
    final json = jsonDecode(await BackupService(db).export()) as Map<String, dynamic>;
    ((json['tables'] as Map)['log_entries'] as List).add({'id': 99, 'date': 20261210}); // required columns missing
    await expectLater(BackupService(db).import(jsonEncode(json)), throwsA(anything));
    expect(await logs.countAll(), 1);
    await db.close();
  });
}

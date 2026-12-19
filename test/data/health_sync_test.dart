import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/repos/body_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/data/services/health_sync_service.dart';
import 'package:forkcast/domain/engine/walk_planner.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeHealthGateway health;
  late HealthSyncService sync;
  late LogRepository logs;
  late BodyRepository body;
  final now = DateTime(2026, 12, 10, 12);

  setUp(() async {
    db = memoryDb();
    await saveProfile(db, health: true);
    health = FakeHealthGateway();
    sync = HealthSyncService(db, health);
    logs = LogRepository(db, onChanged: sync.enqueueLog);
    body = BodyRepository(db, onWeightWritten: sync.enqueueWeight, onSamplesRemoved: sync.enqueueDeleteSamples);
  });
  tearDown(() => db.close());

  LogDraft meal({double kcal = 500}) => LogDraft(
        name: 'Lunch',
        slot: MealSlot.lunch,
        eatenAt: DateTime(2026, 12, 10, 13),
        grams: 300,
        nutrients: {NutrientKeys.energy: kcal, NutrientKeys.protein: 30, NutrientKeys.iron: null},
      );

  test('log write → samples with UUIDs; nulls are not written', () async {
    final id = await logs.add(meal());
    final r = await sync.flush();
    expect(r.written, 2);
    final e = (await logs.get(id))!;
    expect(e.healthSyncState, 'synced');
    expect(health.countOwn('diet:'), 2);
    expect(await sync.pendingCount(), 0);
  });

  test('edit replaces samples; delete removes them', () async {
    final id = await logs.add(meal());
    await sync.flush();
    await logs.update(id, grams: 600);
    await sync.flush();
    expect(health.countOwn('diet:'), 2);
    final energy = health.samples.values.firstWhere((s) => s.type == 'diet:${NutrientKeys.energy}');
    expect(energy.value, 1000);
    await logs.delete(id);
    await sync.flush();
    expect(health.countOwn('diet:'), 0);
  });

  test('failed writes stay in the outbox and retry', () async {
    health.failWrites = true;
    final id = await logs.add(meal());
    var r = await sync.flush();
    expect(r.failed, 1);
    expect(await sync.pendingCount(), 1);
    expect((await logs.get(id))!.healthSyncState, 'pending');
    health.failWrites = false;
    r = await sync.flush();
    expect(r.failed, 0);
    expect(await sync.pendingCount(), 0);
    expect((await logs.get(id))!.healthSyncState, 'synced');
  });

  test('delete before the first flush still cleans up after a later write', () async {
    final id = await logs.add(meal());
    await logs.delete(id);
    await sync.flush();
    expect(health.countOwn('diet:'), 0);
  });

  test('nutrition writes respect the toggle', () async {
    await ProfileRepository(db).update(const UserProfilesCompanion(healthWriteNutrition: Value(false)));
    final id = await logs.add(meal());
    await sync.flush();
    expect(health.countOwn('diet:'), 0);
    expect((await logs.get(id))!.healthSyncState, 'disabled');
  });

  test('Health off: outbox kept, nothing written', () async {
    await ProfileRepository(db).update(const UserProfilesCompanion(healthEnabled: Value(false)));
    await logs.add(meal());
    await sync.flush();
    expect(health.samples, isEmpty);
    expect(await sync.pendingCount(), 1);
  });

  test('weights: own samples skipped on import, duplicates de-duplicated', () async {
    final wid = await body.addWeight(DateTime(2026, 12, 10, 7), 90.2);
    await sync.flush();
    expect(health.countOwn('weight'), 1);
    // A smart scale wrote the same weigh-in 20 min later, and a new one next day.
    health
      ..addExternalWeight(DateTime(2026, 12, 10, 7, 20), 90.25)
      ..addExternalWeight(DateTime(2026, 12, 11, 7), 89.9);
    final r = await sync.syncIn(now: DateTime(2026, 12, 11, 9));
    expect(r.weightsImported, 1);
    final rows = await db.select(db.weightEntries).get();
    expect(rows, hasLength(2));
    expect(rows.where((w) => w.source == 'health').single.kg, 89.9);
    // Syncing again imports nothing new.
    expect((await sync.syncIn(now: DateTime(2026, 12, 11, 10))).weightsImported, 0);
    // Deleting the manual weigh-in removes its Health sample.
    await body.deleteWeight(wid);
    await sync.flush();
    expect(health.countOwn('weight'), 0);
  });

  test('covariates land in the cache tables', () async {
    health.hourly.addAll([HourlySteps(DateTime(2026, 12, 9), 8, 1200), HourlySteps(DateTime(2026, 12, 9), 18, 3000)]);
    health.stepSamples.add(StepSample(DateTime(2026, 12, 10, 10), DateTime(2026, 12, 10, 10, 15), 1500));
    health.daily[HealthMetric.sleepMin] = {20261209: 420};
    health.daily[HealthMetric.restingHr] = {20261209: 58};
    health.workouts.add(HealthWorkout(uuid: 'w1', start: DateTime(2026, 12, 9, 18), end: DateTime(2026, 12, 9, 19), type: 'TRADITIONAL_STRENGTH_TRAINING', kcal: 300));
    await sync.syncIn(now: now);
    expect(await body.dailySteps(DateTime(2026, 12, 9), DateTime(2026, 12, 9)), {20261209: 4200});
    expect(await db.select(db.stepIntervals).get(), hasLength(1));
    expect((await db.select(db.healthDaily).get()).length, 2);
    expect((await db.select(db.workouts).get()).single.activityType, contains('STRENGTH'));
    final states = await db.select(db.healthSyncStates).get();
    expect(states.every((s) => s.status == 'ok'), isTrue);
  });

  test('external dietary import only when enabled, and never our own samples', () async {
    health.meals.addAll([
      ExternalMeal(uuid: 'm1', at: DateTime(2026, 12, 10, 9), name: 'MyFitnessPal breakfast', nutrients: const {NutrientKeys.energy: 400}, sourceId: 'com.mfp'),
      ExternalMeal(uuid: 'm2', at: DateTime(2026, 12, 10, 9), name: 'ours', nutrients: const {NutrientKeys.energy: 400}, sourceId: health.ownSourceId),
    ]);
    expect((await sync.syncIn(now: now)).mealsImported, 0);
    await ProfileRepository(db).update(const UserProfilesCompanion(healthImportDietary: Value(true)));
    expect((await sync.syncIn(now: now)).mealsImported, 1);
    expect((await sync.syncIn(now: now)).mealsImported, 0);
    final e = (await logs.forDay(now)).single;
    expect(e.external, isTrue);
    // External entries are never written back to Health.
    await sync.flush();
    expect(health.countOwn('diet:'), 0);
  });

  test('a failing data type is reported without breaking the rest', () async {
    final failing = _FailingSteps();
    final s = HealthSyncService(db, failing);
    failing.daily[HealthMetric.sleepMin] = {20261209: 400};
    await s.syncIn(now: now);
    final states = {for (final r in await db.select(db.healthSyncStates).get()) r.dataType: r};
    expect(states['steps']!.status, 'error');
    expect(states['sleep_min']!.status, 'ok');
  });
}

class _FailingSteps extends FakeHealthGateway {
  @override
  Future<List<HourlySteps>> readHourlySteps(DateTime from, DateTime to) => throw StateError('denied');
}

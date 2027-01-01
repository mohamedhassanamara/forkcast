import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/data/services/health_sync_service.dart';
import 'package:forkcast/domain/engine/dates.dart';

import '../helpers.dart';

/// 107 kg two weeks ago, 109 kg this morning.
void main() {
  final before = DateTime(2026, 12, 15, 8);
  final today = DateTime(2026, 12, 29, 8);

  Future<double> protein({required Map<DateTime, double> lean, Map<DateTime, double> fat = const {}}) async {
    final (db, foods) = await seededDb();
    addTearDown(db.close);
    await saveProfile(db, weight: 107, health: true, createdAt: DateTime(2026, 12));
    await db.update(db.userProfiles).write(const UserProfilesCompanion(sex: Value('male')));
    final health = FakeHealthGateway()
      ..addExternalWeight(before, 107)
      ..addExternalWeight(today, 109);
    await HealthSyncService(db, health).syncIn(now: today.add(const Duration(hours: 1)));
    for (final (metric, values) in [(HealthMetric.leanMassKg, lean), (HealthMetric.bodyFatPct, fat)]) {
      for (final e in values.entries) {
        await db.into(db.healthDaily).insertOnConflictUpdate(HealthDailyCompanion.insert(date: dateKey(e.key), metric: metric.key, value: e.value));
      }
    }
    final engine = EngineService(db: db, foods: foods, logs: LogRepository(db), dri: driTable());
    return (await engine.refresh(now: today.add(const Duration(hours: 2))))!.targets.proteinG;
  }

  test('lean mass older than the newest weigh-in gives way to weight and body fat', () async {
    expect(await protein(lean: {before: 73.9}, fat: {before: 30.9, today: 31.4}), 160);
    expect(await protein(lean: {before: 73.9}, fat: {before: 30.9}), 160);
  });

  test('lean mass from the newest weigh-in is used as it is', () async {
    expect(await protein(lean: {before: 73.9, today: 72}, fat: {today: 31.4}), 150);
  });

  test('without a body fat reading, old lean mass is still used', () async {
    expect(await protein(lean: {before: 73.9}), 155);
  });
}

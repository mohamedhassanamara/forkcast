import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/supplement_repository.dart';
import 'package:forkcast/data/services/backup_service.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/data/services/health_sync_service.dart';
import 'package:forkcast/domain/capture/food_json.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/nutrients/nutrient_targets.dart';
import 'package:forkcast/domain/nutrients/supplements.dart';

import '../helpers.dart';

void main() {
  final day = DateTime(2026, 12, 10);
  final now = atMinute(day, 12 * 60);

  group('upper limits', () {
    final targets = NutrientTargets.build(dri: driTable(), sex: Sex.male, age: 35, kcal: 2300);
    bool over(String key, {double food = 0, double pill = 0}) =>
        targets[key]!.exceedsUl(NutrientTotals.of([if (food > 0) {key: food}], supplements: [{key: pill}]));

    test('magnesium: only the supplement counts', () {
      expect(over(NutrientKeys.magnesium, food: 900), isFalse);
      expect(over(NutrientKeys.magnesium, food: 900, pill: 350), isFalse);
      expect(over(NutrientKeys.magnesium, pill: 400), isTrue);
    });
    test('zinc: food and supplement count together', () {
      expect(over(NutrientKeys.zinc, food: 20, pill: 15), isFalse);
      expect(over(NutrientKeys.zinc, food: 20, pill: 25), isTrue);
    });
    test('folate is measured in folic acid, as the limit is', () {
      expect(over(NutrientKeys.folate, pill: 1000 * folicAcidToDfe), isFalse);
      expect(over(NutrientKeys.folate, pill: 1100 * folicAcidToDfe), isTrue);
    });
    test('B12 has none', () => expect(over(NutrientKeys.b12, pill: 1000), isFalse));
    test('too much costs points instead of earning them', () {
      double score(double pill) => NutrientScorer.score(NutrientTotals.of([{NutrientKeys.magnesium: 300}], supplements: [{NutrientKeys.magnesium: pill}]), targets).score;
      expect(score(200), greaterThan(score(0)));
      expect(score(600), lessThan(score(200)));
    });
  });

  test('units on labels', () {
    double f(String key, String unit) => SupplementFacts.units(key).firstWhere((u) => u.label == unit).factor;
    expect(1000 * f(NutrientKeys.vitaminD, 'IU'), 25);
    expect(400 * f(NutrientKeys.folate, 'µg folic acid'), 680);
    for (final n in SupplementFacts.nutrients) {
      expect(SupplementFacts.units(n.key).where((u) => u.factor == 1), hasLength(1), reason: n.key);
    }
    expect(SupplementFacts.nutrients.map((n) => n.key), isNot(contains(NutrientKeys.sodium)));
  });

  test('an answer from an AI chat keeps vitamins and minerals only', () {
    final r = SupplementFacts.parse('Here you go:\n```json\n{"name":"Multi","basis":"per_dose","nutrients":{"vitamin_d_mcg":"1000 IU","zinc_mg":10,"iron_mg":null,"energy_kcal":5}}\n```');
    expect(r.name, 'Multi');
    expect(r.nutrients, {NutrientKeys.vitaminD: 25, NutrientKeys.zinc: 10});
    expect(() => SupplementFacts.parse('{"name":"x","nutrients":{"energy_kcal":5}}'), throwsA(isA<FoodJsonException>()));
    expect(() => SupplementFacts.parse(SupplementFacts.jsonTemplate), throwsA(isA<FoodJsonException>()));
  });

  group('taking', () {
    late AppDatabase db;
    late EngineService engine;
    late HealthSyncService sync;
    late FakeHealthGateway health;
    late SupplementRepository pills;
    late LogRepository logs;

    setUp(() async {
      final (d, foods) = await seededDb();
      db = d;
      await saveProfile(db, health: true, createdAt: DateTime(2026, 12, 9));
      health = FakeHealthGateway();
      sync = HealthSyncService(db, health);
      logs = LogRepository(db);
      pills = SupplementRepository(db, onTaken: sync.enqueueSupplement, onSamplesRemoved: sync.enqueueDeleteSamples);
      engine = EngineService(db: db, foods: foods, logs: logs, dri: driTable());
    });
    tearDown(() => db.close());

    Future<Supplement> d3([double mcg = 25]) async => (await pills.get(await pills.create('D3', {NutrientKeys.vitaminD: mcg}, now: now)))!;
    Future<void> eat(DateTime at) => logs.add(LogDraft(name: 'Rice', slot: MealSlot.lunch, eatenAt: at, grams: 200, nutrients: const {NutrientKeys.energy: 260, NutrientKeys.iron: 1}));

    test('fills the jar without being a meal', () async {
      await eat(now);
      final before = (await engine.refresh(now: now))!;
      await pills.take(await d3(), now);
      final s = (await engine.refresh(now: now))!.summary;
      expect(s.totals.get(NutrientKeys.vitaminD), 25);
      expect(s.totals.isKnown(NutrientKeys.vitaminD), isTrue);
      expect((s.kcal, s.slotCount, s.entries.length), (before.summary.kcal, 1, 1));
      expect(s.totals.completeness(NutrientKeys.iron), 1, reason: 'a tablet does not make the foods look incomplete');
      expect(s.totals.completeness(NutrientKeys.vitaminD), 0);
    });

    test('before breakfast it counts today; alone it never makes a logged day', () async {
      final s = await d3();
      await pills.take(s, now);
      await pills.take(s, addDays(now, -1));
      expect((await engine.refresh(now: now))!.summary.totals.get(NutrientKeys.vitaminD), 25);
      expect(await logs.summaries(addDays(day, -3), day), isEmpty);
      await eat(addDays(now, -1));
      expect((await logs.summaries(addDays(day, -3), day)).values.single.totals.get(NutrientKeys.vitaminD), 25);
    });

    test('changing or deleting it leaves the days it was taken alone', () async {
      final s = await d3();
      await pills.take(s, now);
      await pills.update(s.id, 'D3 strong', {NutrientKeys.vitaminD: 50});
      await pills.setArchived(s.id, archived: true);
      expect(await pills.all(), isEmpty);
      final e = (await logs.summary(day)).supplements.single;
      expect((e.name, e.nutrients[NutrientKeys.vitaminD]), ('D3', 25));
      await pills.setArchived(s.id, archived: false);
      expect((await pills.all()).single.name, 'D3 strong');
    });

    test('goes to Apple Health once; taking it back removes it', () async {
      final id = await pills.take(await d3(), now);
      await sync.flush();
      await sync.flush();
      expect(health.countOwn('diet:${NutrientKeys.vitaminD}'), 1);
      await pills.remove(id);
      await sync.flush();
      expect(health.countOwn('diet:${NutrientKeys.vitaminD}'), 0);
      expect(await sync.pendingCount(), 0);
      await pills.remove(await pills.take(await d3(), now)); // before any sync
      await sync.flush();
      expect(health.samples, isEmpty);
    });

    test('is part of the backup and of "Delete all data"', () async {
      await pills.take(await d3(), now);
      final json = await BackupService(db).export();
      expect((jsonDecode(json) as Map)['schemaVersion'], db.schemaVersion);
      final fresh = memoryDb();
      await BackupService(fresh).import(json);
      expect((await LogRepository(fresh).summary(day)).supplements.single.name, 'D3');
      await fresh.close();
      await db.wipe();
      expect(await db.select(db.supplements).get(), isEmpty);
      expect(await db.select(db.supplementEntries).get(), isEmpty);
    });
  });
}

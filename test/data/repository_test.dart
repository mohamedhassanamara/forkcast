import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/services/backup_service.dart';
import 'package:forkcast/data/services/day_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FoodRepository foods;

  setUp(() async {
    (db, foods) = await seededDb();
  });
  tearDown(() => db.close());

  Future<int> foodId(String name) async =>
      (await (db.select(db.foods)..where((f) => f.name.equals(name))).getSingle()).id;

  group('schema', () {
    test('nutrient catalog seeded and foods loaded', () async {
      final n = await db.select(db.nutrients).get();
      expect(n.length, NutrientCatalog.all.length);
      expect(await foods.countVerified(), greaterThan(300));
    });

    test('food detail exposes per-100 g nutrients and portions', () async {
      final d = (await foods.detail(await foodId('Banana')))!;
      expect(d.per100[NutrientKeys.energy], closeTo(89, 1));
      expect(d.portions, isNotEmpty);
    });
  });

  group('search', () {
    test('FTS finds by prefix and ranks the name match first', () async {
      final hits = await foods.search('chick');
      expect(hits, isNotEmpty);
      expect(hits.first.name.toLowerCase(), startsWith('chick'));
      expect(hits.every((h) => h.verified), isTrue);
    });

    test('multi-word and punctuation-tolerant queries', () async {
      expect((await foods.search('greek yog')).first.name, contains('Greek yogurt'));
      expect(await foods.search('"(oats'), isNotEmpty);
      expect(await foods.search('zzzzqqq'), isEmpty);
    });

    test('frequently used foods are boosted', () async {
      final thigh = await foodId('Chicken thigh, roasted');
      final logs = LogRepository(db);
      for (var i = 0; i < 6; i++) {
        await logs.add(LogDraft(name: 'Chicken thigh, roasted', slot: MealSlot.dinner, eatenAt: DateTime.now().subtract(Duration(days: i)), grams: 150, nutrients: const {}, foodId: thigh));
      }
      final hits = await foods.search('chicken');
      expect(hits.first.id, thigh);
      expect((await foods.frequentFoods()).first.id, thigh);
    });

    test('custom foods are searchable and filterable; archived ones disappear', () async {
      final id = await foods.createFood(name: 'Grandma harira', source: FoodSource.custom, per100: const {NutrientKeys.energy: 80, NutrientKeys.protein: 4, NutrientKeys.carbs: 11, NutrientKeys.fat: 2});
      expect((await foods.search('harira', filter: FoodFilter.mine)).single.id, id);
      expect(await foods.search('harira', filter: FoodFilter.verified), isEmpty);
      await foods.archiveFood(id);
      expect(await foods.search('harira'), isEmpty);
    });
  });

  group('recipes', () {
    test('cooked weight sets per-100 g; nested recipes resolve', () async {
      final rice = await foodId('White rice, dry');
      final oil = await foodId('Olive oil');
      final pilaf = await foods.saveRecipe(name: 'Pilaf', cookedWeightG: 750, servings: 3, ingredients: [
        (foodId: rice, subRecipeId: null, grams: 250, portionLabel: null),
        (foodId: oil, subRecipeId: null, grams: 20, portionLabel: null),
      ]);
      final r = (await foods.recipe(pilaf))!;
      final riceKcal = (await foods.per100(rice))[NutrientKeys.energy]! * 2.5;
      final total = riceKcal + 884 * 0.2;
      expect(r.total[NutrientKeys.energy], closeTo(total, 1));
      expect(r.per100[NutrientKeys.energy], closeTo(total / 7.5, 0.5)); // per 100 g cooked
      expect(r.perServing[NutrientKeys.energy], closeTo(total / 3, 0.5));

      final bowl = await foods.saveRecipe(name: 'Bowl', ingredients: [
        (foodId: null, subRecipeId: pilaf, grams: 250, portionLabel: null),
      ]);
      final b = (await foods.recipe(bowl))!;
      expect(b.total[NutrientKeys.energy], closeTo(total / 3, 1));
      expect((await foods.search('bowl')).first.isRecipe, isTrue);
    });

    test('a recipe cannot include itself', () async {
      final id = await foods.saveRecipe(name: 'Loop', ingredients: const []);
      expect(
        () => foods.saveRecipe(id: id, name: 'Loop', ingredients: [(foodId: null, subRecipeId: id, grams: 10, portionLabel: null)]),
        throwsArgumentError,
      );
    });
  });

  group('logs', () {
    test('editing grams rescales the nutrient snapshot; unknowns stay null', () async {
      final logs = LogRepository(db);
      final id = await logs.add(LogDraft(name: 'Oats', slot: MealSlot.breakfast, eatenAt: DateTime(2026, 12, 1, 8), grams: 50, nutrients: const {NutrientKeys.energy: 190, NutrientKeys.vitaminD: null}));
      await logs.update(id, grams: 100);
      final e = (await logs.get(id))!;
      expect(e.kcal, closeTo(380, 0.01));
      expect(e.nutrients.containsKey(NutrientKeys.vitaminD), isTrue);
      expect(e.nutrients[NutrientKeys.vitaminD], isNull);
    });

    test('summaries track completeness (unknown ≠ zero)', () async {
      final logs = LogRepository(db);
      final d = DateTime(2026, 12, 1, 13);
      await logs.add(LogDraft(name: 'A', slot: MealSlot.lunch, eatenAt: d, grams: 100, nutrients: const {NutrientKeys.energy: 500, NutrientKeys.iron: 2}));
      await logs.add(LogDraft(name: 'B', slot: MealSlot.dinner, eatenAt: d.add(const Duration(hours: 6)), grams: 100, nutrients: const {NutrientKeys.energy: 300, NutrientKeys.iron: null}));
      final s = await logs.summary(d);
      expect(s.kcal, 800);
      expect(s.totals.get(NutrientKeys.iron), 2);
      expect(s.totals.completeness(NutrientKeys.iron), closeTo(0.5, 1e-9));
      expect(s.slotCount, 2);
    });

    test('copy meal duplicates entries onto another day', () async {
      final logs = LogRepository(db);
      final d = DateTime(2026, 12, 1, 8);
      await logs.add(LogDraft(name: 'Eggs', slot: MealSlot.breakfast, eatenAt: d, grams: 120, nutrients: const {NutrientKeys.energy: 180}));
      await logs.add(LogDraft(name: 'Toast', slot: MealSlot.breakfast, eatenAt: d, grams: 60, nutrients: const {NutrientKeys.energy: 150}));
      final n = await logs.copyMeal(from: d, slot: MealSlot.breakfast, to: DateTime(2026, 12, 2));
      expect(n, hasLength(2));
      expect((await logs.summary(DateTime(2026, 12, 2))).kcal, 330);
    });

    test('templates store snapshots', () async {
      final logs = LogRepository(db);
      final d = DateTime(2026, 12, 1, 8);
      await logs.add(LogDraft(name: 'Eggs', slot: MealSlot.breakfast, eatenAt: d, grams: 120, nutrients: const {NutrientKeys.energy: 180}));
      await foods.saveTemplate('Usual', MealSlot.breakfast, await logs.forDay(d));
      final t = await foods.templates();
      expect(t.single.items.single.name, 'Eggs');
    });
  });

  group('days', () {
    test('rest days are capped at 3 per month', () async {
      final days = DayService(db);
      for (var i = 1; i <= 3; i++) {
        expect(await days.setRestDay(DateTime(2026, 12, i), true), isTrue);
      }
      expect(await days.setRestDay(DateTime(2026, 12, 9), true), isFalse);
      expect(await days.setRestDay(DateTime(2027, 1, 2), true), isTrue);
      expect(await days.setRestDay(DateTime(2026, 12, 2), false), isTrue);
      expect(await days.setRestDay(DateTime(2026, 12, 9), true), isTrue);
    });

    test('close and reopen', () async {
      final days = DayService(db);
      await days.closeDay(DateTime(2026, 12, 3));
      expect((await days.status(DateTime(2026, 12, 3)))!.markedComplete, isTrue);
      await days.reopenDay(DateTime(2026, 12, 3));
      expect((await days.status(DateTime(2026, 12, 3)))!.markedComplete, isFalse);
    });
  });

  group('backup', () {
    test('export → wipe → import restores everything', () async {
      await saveProfile(db);
      final logs = LogRepository(db);
      await logs.add(LogDraft(name: 'Eggs', slot: MealSlot.breakfast, eatenAt: DateTime(2026, 12, 1, 8), grams: 120, nutrients: const {NutrientKeys.energy: 180, NutrientKeys.vitaminD: null}));
      await db.into(db.weightEntries).insert(WeightEntriesCompanion.insert(at: DateTime(2026, 12, 1, 7), kg: 91.4, source: 'manual'));
      final custom = await foods.createFood(name: 'Msemen', source: FoodSource.custom, per100: const {NutrientKeys.energy: 320});
      final svc = BackupService(db);
      final json = await svc.export();

      await db.wipeAll();
      expect(await logs.countAll(), 0);
      expect(await db.select(db.foods).get(), isEmpty);

      final counts = await svc.import(json);
      expect(counts['log_entries'], 1);
      expect(await logs.countAll(), 1);
      expect((await logs.forDay(DateTime(2026, 12))).single.nutrients[NutrientKeys.vitaminD], isNull);
      expect((await db.select(db.weightEntries).getSingle()).kg, 91.4);
      expect((await db.select(db.userProfiles).getSingle()).heightCm, 180);
      expect((await foods.search('msemen')).single.id, custom); // FTS rebuilt
    });

    test('rejects files that are not backups', () async {
      expect(() => BackupService(db).import('{"hello":1}'), throwsFormatException);
    });

    test('wipe keeps the nutrient catalog', () async {
      await db.wipe();
      expect(await db.select(db.nutrients).get(), hasLength(NutrientCatalog.all.length));
      expect(await db.select(db.foods).get(), isEmpty);
    });
  });

  test('dates', () {
    expect(dateKey(DateTime(2026, 3, 9)), 20260309);
    expect(NutrientMath.scale(const {'a': 2, 'b': null}, 2), {'a': 4.0, 'b': null});
  });
}

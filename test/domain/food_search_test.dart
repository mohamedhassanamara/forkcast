import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/capture/food_matcher.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FoodRepository foods;
  late LogRepository logs;
  final now = DateTime(2026, 12, 10, 8);

  setUp(() async {
    (db, foods) = await seededDb();
    logs = LogRepository(db, onChanged: (_, _) async => foods.invalidateUse());
  });
  tearDown(() => db.close());

  Future<List<String>> names(String q, {DateTime? at}) async => [for (final h in await foods.search(q, now: at ?? now)) h.name];

  test('answers from the first letter and on every keystroke', () async {
    for (final q in ['b', 'ba', 'ban', 'bana', 'banan', 'banana']) {
      expect(await names(q), isNotEmpty, reason: q);
    }
    expect((await names('banana')).first.toLowerCase(), startsWith('banana'));
  });

  test('forgives small typos and other spellings', () async {
    for (final (typo, want) in [('bananna', 'banana'), ('chiken', 'chicken'), ('brocoli', 'broccoli'), ('yoghurt', 'yogurt'), ('tomatoe', 'tomato'), ('samlon', 'salmon'), ('avacado', 'avocado')]) {
      final hits = await names(typo);
      expect(hits, isNotEmpty, reason: typo);
      expect(hits.first.toLowerCase(), contains(want), reason: '$typo → ${hits.take(3)}');
    }
  });

  test('short words are not fuzzed, nonsense finds nothing', () async {
    expect((await names('egg')).first.toLowerCase(), contains('egg'));
    expect(await names('xqzwv'), isEmpty);
  });

  test('a simple food comes before the dishes made with it, a named dish comes first', () async {
    for (final (q, want) in [('chicken', 'Chicken breast, raw'), ('pasta', 'Pasta, cooked'), ('tuna', 'Tuna, fresh, cooked'), ('cheese', 'Cream cheese'), ('chicken curry', 'Chicken curry'), ('lasagna', 'Lasagna'), ('pad thai', 'Pad thai')]) {
      expect((await names(q)).first, startsWith(want), reason: q);
    }
  });

  test('a pasted simple food is not matched to a dish made with it', () async {
    final all = await foods.verifiedFoods();
    String? match(String q) => FoodMatcher.best(q, all, (f) => f.name, isDish: (f) => f.group == 'dish')?.item.name;
    expect(match('Chicken'), 'Chicken breast, roasted');
    expect(match('Lamb'), 'Lamb leg, roasted');
    expect(match('Salad'), 'Mixed salad greens');
    expect(match('Fried rice'), 'Fried rice');
    expect(match('Lasagna'), startsWith('Lasagna'));
  });

  test('what I usually eat at this hour comes first', () async {
    final all = await foods.search('', limit: 2000);
    final oat = all.firstWhere((f) => f.name.toLowerCase().contains('oat'));
    final rice = all.firstWhere((f) => f.name.toLowerCase().contains('rice'));
    for (var i = 1; i <= 5; i++) {
      for (final (f, h) in [(oat, 8), (rice, 20)]) {
        await logs.add(LogDraft(name: f.name, slot: MealSlot.breakfast, eatenAt: DateTime(2026, 12, 10 - i, h), grams: 100, nutrients: const {NutrientKeys.energy: 100}, foodId: f.id));
      }
    }
    expect((await names('', at: DateTime(2026, 12, 10, 8, 20))).first, oat.name);
    expect((await names('', at: DateTime(2026, 12, 10, 20, 10))).first, rice.name);
  });

  test('stays fast with a large personal database', () async {
    for (var i = 0; i < 600; i++) {
      await foods.createFood(name: 'Homemade dish number $i with vegetables', source: FoodSource.custom, per100: const {NutrientKeys.energy: 120});
    }
    await foods.search('warm', now: now);
    final sw = Stopwatch()..start();
    for (final q in ['c', 'ch', 'chi', 'chic', 'chick', 'chicke', 'chicken', 'chicken b', 'chicken br', 'chicken bre']) {
      await foods.search(q, now: now);
    }
    expect(sw.elapsedMilliseconds / 10, lessThan(60));
  });

  group('usual meal', () {
    Future<void> meal(int day, List<String> items) async {
      for (final n in items) {
        await logs.add(LogDraft(name: n, slot: MealSlot.breakfast, eatenAt: DateTime(2026, 12, day, 8), grams: 100, nutrients: const {NutrientKeys.energy: 150}, inline: true));
      }
    }

    test('nothing until something repeats', () async {
      await meal(5, ['Eggs']);
      expect(await logs.usualMeal(MealSlot.breakfast, now), isNull);
    });

    test('finds the repeated meal; logging it and undoing it is exact', () async {
      await meal(3, ['Oats', 'Banana']);
      await meal(4, ['Eggs', 'Toast']);
      await meal(5, ['Banana', 'Oats']);
      await meal(6, ['Oats', 'Banana']);
      final u = (await logs.usualMeal(MealSlot.breakfast, now))!;
      expect(u.entries.map((e) => e.name).toSet(), {'Oats', 'Banana'});
      expect(u.days, 3);
      expect(u.kcal, 300);
      final ids = await logs.logAgain(u.entries, at: now, slot: MealSlot.breakfast);
      expect((await logs.summary(now)).kcal, 300);
      await logs.deleteAll(ids);
      expect((await logs.summary(now)).entries, isEmpty);
    });
  });
}

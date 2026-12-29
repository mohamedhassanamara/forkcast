import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/supplement_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/quest_generator.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';

/// Developer-only: fills the database with [days] of realistic history.
///
/// The simulated user (true TDEE ≈ 2,800 kcal) eats on target and loses
/// steadily for ~3 weeks. Then steps drop and expenditure adapts down to
/// whatever they eat, so the trend goes flat despite good adherence — a
/// genuine plateau the engine should detect (and the Plateau Boss appears).
/// Every day is replayed through [EngineService.refresh] exactly like real
/// use, so snapshots, check-ins, quests, scores and game state are genuine.
class DemoSeeder {
  DemoSeeder({required this.db, required this.foods, required this.engine, this.seed = 42});

  final AppDatabase db;
  final FoodRepository foods;
  final EngineService engine;
  final int seed;

  static const days = 60;
  static const _trueTdee = 2800.0;
  static const _plateauFrom = 22;

  late final math.Random _rng = math.Random(seed);
  final Map<String, ({int id, NutrientMap per100})> _food = {};

  double _noise(double sd) {
    // Box–Muller.
    final u1 = math.max(1e-9, _rng.nextDouble());
    final u2 = _rng.nextDouble();
    return sd * math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2);
  }

  static const _menus = <MealSlot, List<List<(String, double)>>>{
    MealSlot.breakfast: [
      [('Oats, rolled, dry', 70), ('Milk, semi-skimmed (2%)', 250), ('Blueberries', 80), ('Coffee, brewed', 240)],
      [('Egg, scrambled', 150), ('Whole-wheat bread', 70), ('Avocado', 60), ('Orange', 130)],
      [('Greek yogurt, plain, lowfat', 250), ('Banana', 120), ('Almonds', 25), ('Honey', 10)],
    ],
    MealSlot.lunch: [
      [('Chicken breast, roasted', 160), ('Brown rice, cooked', 200), ('Broccoli, cooked', 150), ('Olive oil', 10)],
      [('Lentils, cooked', 250), ('Mixed salad greens', 80), ('Tomato, raw', 120), ('Pita bread, whole-wheat', 60), ('Olive oil', 12)],
      [('Tuna, canned in water', 140), ('Pasta, cooked', 220), ('Tomato-based pasta sauce', 120), ('Spinach, cooked', 100)],
    ],
    MealSlot.dinner: [
      [('Salmon, farmed, cooked', 170), ('Potatoes, boiled', 250), ('Carrots, cooked', 120), ('Butter, salted', 8)],
      [('Beef sirloin steak, broiled', 180), ('Sweet potato, baked', 220), ('Broccoli, cooked', 150)],
      [('Chickpeas, cooked', 200), ('White rice, cooked', 180), ('Red bell pepper', 100), ('Onion', 60), ('Olive oil', 12)],
    ],
    MealSlot.snack: [
      [('Apple', 180), ('Peanut butter', 20)],
      [('Cottage cheese, 2%', 200), ('Strawberries', 120)],
      [('Dark chocolate 70-85%', 25), ('Hummus', 60), ('Carrot, raw', 100)],
    ],
  };

  static const _treats = <(String, double)>[('Pizza, cheese', 250), ('Ice cream, vanilla', 130), ('Beer', 660), ('Potato chips', 60), ('Cookies, butter', 60)];

  Future<void> _loadFoods() async {
    final names = {for (final m in _menus.values) for (final meal in m) for (final i in meal) i.$1, for (final t in _treats) t.$1};
    final rows = await (db.select(db.foods)..where((f) => f.name.isIn(names) & f.verified.equals(true))).get();
    for (final r in rows) {
      _food[r.name] = (id: r.id, per100: await foods.per100(r.id));
    }
    final missing = names.difference(_food.keys.toSet());
    if (missing.isNotEmpty) throw StateError('Demo foods missing from the food DB: $missing');
  }

  /// Intake for day `i`: the user eats close to the engine's current target
  /// (good adherence), with a little weekend drift and noise.
  double _intakeFor(DateTime d, double target) {
    final weekend = d.weekday >= DateTime.friday && d.weekday != DateTime.monday;
    return target * (1 + (weekend ? 0.03 : 0) + _noise(0.025));
  }

  int _stepsFor(int i, DateTime d) {
    final base = i < _plateauFrom ? 9200.0 : 6600.0;
    final weekend = d.weekday >= DateTime.saturday ? -900 : 0;
    return math.max(2500, (base + weekend + _noise(1300)).round());
  }

  Future<void> run({DateTime? now, void Function(double progress)? onProgress}) async {
    final t = now ?? DateTime.now();
    final today = dayOf(t);
    final first = addDays(today, -days);
    await _loadFoods();

    // Opening the app before seeding already fixed today's target from nothing
    // but a profile; the replayed history decides it instead.
    await (db.delete(db.engineSnapshots)..where((x) => x.date.isBiggerOrEqualValue(dateKey(first)))).go();

    final logs = LogRepository(db);
    var weight = 92.4;
    final recipeId = await _seedRecipesAndTemplates(first);

    for (var i = 0; i <= days; i++) {
      final d = addDays(first, i);
      final isToday = i == days;
      final lastSnap = await (db.select(db.engineSnapshots)
            ..where((x) => x.date.isSmallerThanValue(dateKey(d)))
            ..orderBy([(x) => OrderingTerm.desc(x.date)])
            ..limit(1))
          .getSingleOrNull();
      final intakeGoal = _intakeFor(d, lastSnap?.targetKcal ?? 2400);
      final cutoff = isToday ? t : null;

      // Meals.
      var dayKcal = 0.0;
      final entries = <LogDraft>[];
      for (final slot in [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner, MealSlot.snack]) {
        if (slot == MealSlot.snack && _rng.nextDouble() < 0.25) continue;
        final options = _menus[slot]!;
        final meal = options[(i + slot.index + _rng.nextInt(2)) % options.length];
        final eatenAt = atMinute(d, slot.defaultMinuteOfDay + _rng.nextInt(50) - 20);
        if (cutoff != null && eatenAt.isAfter(cutoff)) continue;
        for (final (name, g) in meal) {
          entries.add(_draft(name, g, slot, eatenAt, recipe: false));
        }
        if (slot == MealSlot.dinner && i % 9 == 4) {
          entries.add(LogDraft(name: 'Weeknight veggie chili', slot: slot, eatenAt: eatenAt, grams: 350, nutrients: const {}, recipeId: recipeId));
        }
      }
      // Treats on some weekends and more often during the plateau.
      final treatChance = i < _plateauFrom ? 0.2 : 0.3;
      if ((d.weekday >= DateTime.friday) && _rng.nextDouble() < treatChance && cutoff == null) {
        final tr = _treats[_rng.nextInt(_treats.length)];
        entries.add(_draft(tr.$1, tr.$2, MealSlot.dinner, atMinute(d, 20 * 60 + 30), recipe: false));
      }
      // Scale gram amounts so the day lands on the intended intake.
      final recipe = recipeId == null ? null : await foods.recipe(recipeId);
      NutrientMap nutrientsOf(LogDraft e) => e.recipeId != null && recipe != null ? NutrientMath.scalePer100(recipe.per100, e.grams) : e.nutrients;
      final raw = entries.fold<double>(0, (a, e) => a + (nutrientsOf(e)[NutrientKeys.energy] ?? 0));
      final factor = isToday ? 1.0 : (intakeGoal / math.max(1, raw)).clamp(0.6, 1.6);
      for (final e in entries) {
        final grams = (e.grams * factor / 5).round() * 5.0;
        final n = NutrientMath.scale(nutrientsOf(e), grams / e.grams);
        dayKcal += n[NutrientKeys.energy] ?? 0;
        final delay = _rng.nextDouble() < 0.7 ? _rng.nextInt(20) : 30 + _rng.nextInt(120);
        final id = await logs.add(LogDraft(
          name: e.name,
          slot: e.slot,
          eatenAt: e.eatenAt,
          grams: grams,
          nutrients: n,
          foodId: e.foodId,
          recipeId: e.recipeId,
        ));
        await (db.update(db.logEntries)..where((x) => x.id.equals(id))).write(LogEntriesCompanion(
              loggedAt: Value(e.eatenAt.add(Duration(minutes: delay))),
              healthSyncState: const Value('disabled'),
            ));
      }

      // Body: true weight drifts with energy balance; scale adds water noise.
      final steps = isToday ? (_stepsFor(i, d) * (t.hour / 22).clamp(0, 1)).round() : _stepsFor(i, d);
      // Plateau: expenditure has adapted down to intake (± a little).
      final burn = i < _plateauFrom ? _trueTdee + (steps - 8000) * 0.04 : dayKcal + _noise(60);
      if (!isToday) weight += (dayKcal - burn) / 7700;
      if (_rng.nextDouble() < 0.86 && (cutoff == null || cutoff.hour >= 8)) {
        await db.into(db.weightEntries).insert(WeightEntriesCompanion.insert(
              at: atMinute(d, 7 * 60 + 10 + _rng.nextInt(25)),
              kg: double.parse((weight + _noise(0.35)).toStringAsFixed(1)),
              bodyFatPct: Value(i % 7 == 0 ? double.parse((24.5 - i * 0.03 + _noise(0.4)).toStringAsFixed(1)) : null),
              source: i % 5 == 0 ? 'health' : 'manual',
              healthSyncState: const Value('disabled'),
            ));
      }
      await _healthDaily(d, i, steps);
      if (!isToday && d.weekday.isOdd && d.weekday != DateTime.sunday) await _workout(d, i);

      // Morning refresh: snapshots, check-ins, quests — just like opening the app.
      await engine.refresh(now: isToday ? t : atMinute(d, 7 * 60 + 5));

      // Steps through the day, with walks placed in most walk-quest windows.
      await _steps(d, steps, cutoff);

      if (!isToday) {
        if (i == 47) {
          await db.into(db.dayStatuses).insert(
            DayStatusesCompanion.insert(date: Value(dateKey(d)), restDay: const Value(true)),
            onConflict: DoUpdate((_) => const DayStatusesCompanion(restDay: Value(true))),
          );
        }
        if (_rng.nextDouble() < 0.9) {
          final c = DayStatusesCompanion(markedComplete: const Value(true), closedAt: Value(atMinute(d, 21 * 60 + 40)), revealed: const Value(true));
          await db.into(db.dayStatuses).insert(c.copyWith(date: Value(dateKey(d))), onConflict: DoUpdate((_) => c));
        }
      }
      onProgress?.call((i + 1) / (days + 1));
    }
    // A few glasses so far today.
    for (final minute in [7 * 60 + 40, 9 * 60 + 30, 11 * 60 + 15, 12 * 60 + 40]) {
      final at = atMinute(t, minute);
      if (!at.isAfter(t)) await db.into(db.waterEntries).insert(WaterEntriesCompanion.insert(at: at, ml: 250));
    }
    await engine.refresh(now: t);
  }

  LogDraft _draft(String name, double grams, MealSlot slot, DateTime at, {required bool recipe}) {
    final f = _food[name]!;
    return LogDraft(name: name, slot: slot, eatenAt: at, grams: grams, nutrients: NutrientMath.scalePer100(f.per100, grams), foodId: f.id);
  }

  Future<int?> _seedRecipesAndTemplates(DateTime first) async {
    Future<int> id(String name) async =>
        (await (db.select(db.foods)..where((f) => f.name.equals(name) & f.verified.equals(true))..limit(1)).getSingle()).id;
    final chili = await foods.saveRecipe(
      name: 'Weeknight veggie chili',
      cookedWeightG: 1650,
      servings: 5,
      notes: 'Simmer 35 min; weighed after cooking.',
      ingredients: [
        (foodId: await id('Kidney beans, cooked'), subRecipeId: null, grams: 480, portionLabel: null),
        (foodId: await id('Black beans, cooked'), subRecipeId: null, grams: 240, portionLabel: null),
        (foodId: await id('Tomatoes, canned'), subRecipeId: null, grams: 800, portionLabel: null),
        (foodId: await id('Onion'), subRecipeId: null, grams: 150, portionLabel: '1 medium'),
        (foodId: await id('Red bell pepper'), subRecipeId: null, grams: 120, portionLabel: null),
        (foodId: await id('Olive oil'), subRecipeId: null, grams: 20, portionLabel: null),
      ],
    );
    await foods.saveRecipe(
      name: 'Chili bowl with rice',
      servings: 1,
      ingredients: [
        (foodId: null, subRecipeId: chili, grams: 330, portionLabel: '1 serving chili'),
        (foodId: await id('Brown rice, cooked'), subRecipeId: null, grams: 150, portionLabel: null),
      ],
    );
    await SupplementRepository(db).create('Vitamin D', {NutrientKeys.vitaminD: 25}, now: first);
    final tplId = await db.into(db.mealTemplates).insert(MealTemplatesCompanion.insert(name: 'Usual oats', slot: const Value('breakfast'), createdAt: first));
    for (final (name, g) in _menus[MealSlot.breakfast]!.first) {
      final f = _food[name]!;
      await db.into(db.mealTemplateItems).insert(MealTemplateItemsCompanion.insert(
            templateId: tplId,
            foodId: Value(f.id),
            name: name,
            grams: g,
            nutrientsJson: Value(jsonEncode(NutrientMath.scalePer100(f.per100, g))),
          ));
    }
    return chili;
  }

  Future<void> _healthDaily(DateTime d, int i, int steps) async {
    final k = dateKey(d);
    final values = <HealthMetric, double>{
      HealthMetric.sleepMin: (i == 52 || i == 53 ? 330 : 430) + _noise(30),
      HealthMetric.restingHr: 60 - i * 0.03 + _noise(1.5),
      HealthMetric.activeKcal: steps * 0.045 + 120 + _noise(40),
      HealthMetric.basalKcal: 1850 + _noise(20),
      HealthMetric.hrv: 48 + _noise(6),
    };
    await db.batch((b) => b.insertAllOnConflictUpdate(db.healthDaily, [
          for (final e in values.entries) HealthDailyCompanion.insert(date: k, metric: e.key.key, value: double.parse(e.value.toStringAsFixed(1))),
        ]));
  }

  Future<void> _workout(DateTime d, int i) async {
    final start = atMinute(d, 18 * 60 + 15);
    await db.into(db.workouts).insertOnConflictUpdate(WorkoutsCompanion.insert(
          uuid: 'demo-workout-$i',
          start: start,
          end: start.add(const Duration(minutes: 55)),
          activityType: d.weekday == DateTime.wednesday ? 'running' : 'traditionalStrengthTraining',
          kcal: Value(d.weekday == DateTime.wednesday ? 420 : 310),
          sourceName: const Value('Apple Watch'),
        ));
  }

  Future<void> _steps(DateTime d, int total, DateTime? cutoff) async {
    final k = dateKey(d);
    final quests = await (db.select(db.quests)..where((q) => q.date.equals(k) & q.type.equals(QuestType.walk.name))).get();
    final weights = <int, double>{};
    for (var h = 7; h <= 22; h++) {
      weights[h] = switch (h) { 8 || 12 || 13 || 18 || 19 => 2.0, 22 => 0.4, _ => 1.0 } + _rng.nextDouble() * 0.4;
    }
    final sumW = weights.values.fold<double>(0, (a, b) => a + b);
    final hourly = <int, int>{};
    for (final e in weights.entries) {
      hourly[e.key] = (total * 0.85 * e.value / sumW).round();
    }
    final intervals = <StepIntervalsCompanion>[];
    for (final q in quests) {
      if (q.windowStart == null || _rng.nextDouble() > 0.8) continue;
      final minSteps = (jsonDecode(q.paramsJson) as Map<String, dynamic>)['min_steps'] as int? ?? 1000;
      final s = q.windowStart!.add(const Duration(minutes: 5));
      final walkSteps = minSteps + 200 + _rng.nextInt(600);
      intervals.add(StepIntervalsCompanion.insert(start: s, end: s.add(const Duration(minutes: 15)), steps: walkSteps));
      hourly[s.hour] = (hourly[s.hour] ?? 0) + walkSteps;
    }
    await db.batch((b) {
      b.insertAllOnConflictUpdate(db.stepsHourly, [
        for (final e in hourly.entries)
          if (cutoff == null || e.key <= cutoff.hour) StepsHourlyCompanion.insert(date: k, hour: e.key, steps: e.value),
      ]);
      b.insertAllOnConflictUpdate(db.stepIntervals, [
        for (final iv in intervals)
          if (cutoff == null || iv.end.value.isBefore(cutoff)) iv,
      ]);
    });
  }
}

import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/domain/capture/food_search.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/recipes/recipe_math.dart';

enum FoodFilter { all, verified, mine, tempo, recipes }

class FoodHit {
  const FoodHit({
    required this.id,
    required this.name,
    required this.source,
    required this.verified,
    required this.kcalPer100,
    required this.proteinPer100,
    this.isRecipe = false,
    this.brand,
    this.uses = 0,
    this.group,
    this.lastGrams,
    this.leavesAt,
  });

  final int id;
  final String name;
  final String source;
  final bool verified;
  final double? kcalPer100;
  final double? proteinPer100;
  final bool isRecipe;
  final String? brand;
  final int uses;

  /// Food group of verified foods, for the artwork.
  final String? group;

  /// Amount logged last time, for one-tap adds.
  final double? lastGrams;

  /// When a Tempo food stops being offered. Null for every other food.
  final DateTime? leavesAt;

  /// The same food under the name of the dish it was recognized as.
  FoodHit named(String name) => FoodHit(
      id: id, name: name, source: source, verified: verified, kcalPer100: kcalPer100, proteinPer100: proteinPer100, isRecipe: isRecipe, brand: brand, uses: uses, group: group, lastGrams: lastGrams, leavesAt: leavesAt);

  FoodHit withUse(FoodUse u) => FoodHit(
      lastGrams: u.lastGrams,
      leavesAt: leavesAt,
      id: id, name: name, source: source, verified: verified, kcalPer100: kcalPer100, proteinPer100: proteinPer100, isRecipe: isRecipe, brand: brand, uses: u.count, group: group);
}

class _Indexed {
  _Indexed(this.hit, this.words, this.sourceRef);
  final FoodHit hit;
  final String? sourceRef;
  final List<String> words;
}

class PortionOption {
  const PortionOption(this.label, this.grams);
  final String label;
  final double grams;
}

class FoodDetail {
  const FoodDetail({required this.food, required this.per100, required this.portions});
  final Food food;
  final NutrientMap per100;
  final List<PortionOption> portions;
}

class RecipeDetail {
  const RecipeDetail({required this.recipe, required this.ingredients, required this.spec});
  final Recipe recipe;
  final List<({RecipeIngredientRow row, String name, NutrientMap per100})> ingredients;
  final RecipeSpec spec;

  NutrientMap get per100 => RecipeMath.per100(spec);
  NutrientMap get total => RecipeMath.total(spec);
  NutrientMap get perServing => RecipeMath.perServing(spec);
}

class FoodRepository {
  FoodRepository(this.db, {this.clock = DateTime.now});
  final AppDatabase db;
  final DateTime Function() clock;

  /// How long a Tempo food is offered.
  static const tempoLife = Duration(hours: 24);

  /// Until when a food is offered; null means always. The row itself stays, so
  /// meals and recipes made with it keep working.
  static DateTime? leavesAt(String source, DateTime createdAt) => source == 'tempo' ? createdAt.add(tempoLife) : null;
  bool offered(Food f) => !f.archived && (leavesAt(f.source, f.createdAt)?.isAfter(clock()) ?? true);

  List<({int id, String name, String? group, NutrientMap per100})>? _verifiedCache;

  void invalidate() {
    _verifiedCache = null;
    _index = null;
  }

  static String sourceName(FoodSource s) => switch (s) {
        FoodSource.usda => 'usda',
        FoodSource.ciqual => 'ciqual',
        FoodSource.custom => 'custom',
        FoodSource.aiCapture => 'ai_capture',
        FoodSource.tempo => 'tempo',
        FoodSource.external => 'external',
      };

  Future<int> countVerified() async {
    final c = db.foods.id.count();
    final q = db.selectOnly(db.foods)
      ..addColumns([c])
      ..where(db.foods.verified.equals(true));
    return (await q.getSingle()).read(c) ?? 0;
  }

  /// Adds the verified foods of `assets/db/foods.json` that are not there yet
  /// and returns how many were added. Foods already there stay as they are.
  Future<int> seedFromJson(String json) async {
    final doc = jsonDecode(json) as Map<String, dynamic>;
    final now = DateTime.now();
    final added = await db.transaction(() async {
      final known = {
        for (final r in await (db.selectOnly(db.foods)..addColumns([db.foods.sourceRef])..where(db.foods.verified.equals(true))).get()) r.read(db.foods.sourceRef),
      };
      final foods = [
        for (final f in (doc['foods'] as List<dynamic>).cast<Map<String, dynamic>>())
          if (!known.contains(f['source_ref'])) f,
      ];
      for (final f in foods) {
        final id = await db.into(db.foods).insert(FoodsCompanion.insert(
              name: f['name'] as String,
              source: f['source'] as String,
              sourceRef: Value(f['source_ref'] as String?),
              foodGroup: Value(f['group'] as String?),
              description: Value(f['description'] as String?),
              verified: const Value(true),
              createdAt: now,
            ));
        final per100 = f['nutrients_per_100g'] as Map<String, dynamic>;
        await db.batch((b) {
          b.insertAll(db.foodNutrients, [
            for (final e in per100.entries)
              if (NutrientCatalog.byKey.containsKey(e.key))
                FoodNutrientsCompanion.insert(foodId: id, nutrientKey: e.key, amount: Value((e.value as num?)?.toDouble())),
          ]);
          b.insertAll(db.foodPortions, [
            for (final p in (f['portions'] as List<dynamic>).cast<Map<String, dynamic>>())
              FoodPortionsCompanion.insert(foodId: id, label: p['label'] as String, grams: (p['grams'] as num).toDouble()),
          ]);
        });
      }
      return foods.length;
    });
    invalidate();
    return added;
  }

  /// The bundled food a photo label leads to, by its `source_ref`.
  Future<FoodHit?> bySourceRef(String ref) async {
    for (final i in await _searchIndex()) {
      if (i.hit.verified && i.sourceRef == ref) return i.hit;
    }
    return null;
  }

  Future<int> createFood({
    required String name,
    required FoodSource source,
    required NutrientMap per100,
    String? brand,
    String? sourceRef,
    bool verified = false,
    double? defaultServingG,
    String? icon,
    List<PortionOption> portions = const [],
  }) async {
    final id = await db.transaction(() async {
      final id = await db.into(db.foods).insert(FoodsCompanion.insert(
            name: name,
            brand: Value(brand),
            source: sourceName(source),
            sourceRef: Value(sourceRef),
            verified: Value(verified),
            defaultServingG: Value(defaultServingG),
            icon: Value(icon),
            createdAt: clock(),
          ));
      await _writeNutrients(id, per100);
      await db.batch((b) => b.insertAll(db.foodPortions, [
            for (final p in portions) FoodPortionsCompanion.insert(foodId: id, label: p.label, grams: p.grams),
          ]));
      return id;
    });
    invalidate();
    return id;
  }

  Future<void> updateFood(int id, {required String name, String? brand, required NutrientMap per100, double? defaultServingG, String? icon}) async {
    await db.transaction(() async {
      await (db.update(db.foods)..where((f) => f.id.equals(id))).write(FoodsCompanion(
            name: Value(name),
            brand: Value(brand),
            defaultServingG: Value(defaultServingG),
            icon: Value(icon),
          ));
      await (db.delete(db.foodNutrients)..where((n) => n.foodId.equals(id))).go();
      await _writeNutrients(id, per100);
    });
    invalidate();
  }

  /// Icons picked by hand, by food id. Every other food follows its name.
  Future<Map<int, String>> pickedIcons() async => {
        for (final f in await (db.select(db.foods)..where((f) => f.icon.isNotNull())).get()) f.id: f.icon!,
      };

  Future<void> archiveFood(int id) => _setArchived(id, true);
  Future<void> unarchiveFood(int id) => _setArchived(id, false);
  Future<void> _setArchived(int id, bool on) async {
    await (db.update(db.foods)..where((f) => f.id.equals(id))).write(FoodsCompanion(archived: Value(on)));
    invalidate();
  }

  Future<void> _writeNutrients(int id, NutrientMap per100) => db.batch((b) => b.insertAll(
        db.foodNutrients,
        [
          for (final e in per100.entries)
            if (NutrientCatalog.byKey.containsKey(e.key))
              FoodNutrientsCompanion.insert(foodId: id, nutrientKey: e.key, amount: Value(e.value)),
        ],
        mode: InsertMode.insertOrReplace,
      ));

  Future<NutrientMap> per100(int foodId) async {
    final rows = await (db.select(db.foodNutrients)..where((n) => n.foodId.equals(foodId))).get();
    return {for (final r in rows) r.nutrientKey: r.amount};
  }

  Future<FoodDetail?> detail(int id) async {
    final food = await (db.select(db.foods)..where((f) => f.id.equals(id))).getSingleOrNull();
    if (food == null) return null;
    final portions = await (db.select(db.foodPortions)..where((p) => p.foodId.equals(id))).get();
    return FoodDetail(
      food: food,
      per100: await per100(id),
      portions: [
        if (food.defaultServingG != null) PortionOption('1 serving', food.defaultServingG!),
        for (final p in portions) PortionOption(p.label, p.grams),
      ],
    );
  }

  /// All verified foods with per-100 g values (cached), for matching and the
  /// gap fixer.
  Future<List<({int id, String name, String? group, NutrientMap per100})>> verifiedFoods() async {
    if (_verifiedCache != null) return _verifiedCache!;
    final foods = await (db.select(db.foods)..where((f) => f.verified.equals(true) & f.archived.equals(false))).get();
    final rows = await db.select(db.foodNutrients).get();
    final byFood = <int, Map<String, double?>>{};
    for (final r in rows) {
      byFood.putIfAbsent(r.foodId, () => {})[r.nutrientKey] = r.amount;
    }
    return _verifiedCache = [for (final f in foods) (id: f.id, name: f.name, group: f.foodGroup, per100: byFood[f.id] ?? {})];
  }

  /// Use counts of foods over the last 90 days.
  Future<Map<int, int>> foodUseCounts({DateTime? today}) async {
    final from = dateKey(addDays(today ?? DateTime.now(), -90));
    final c = db.logEntries.id.count();
    final q = db.selectOnly(db.logEntries)
      ..addColumns([db.logEntries.foodId, c])
      ..where(db.logEntries.foodId.isNotNull() & db.logEntries.date.isBiggerOrEqualValue(from))
      ..groupBy([db.logEntries.foodId]);
    final rows = await q.get();
    return {for (final r in rows) r.read(db.logEntries.foodId)!: r.read(c) ?? 0};
  }

  List<_Indexed>? _index;
  Map<int, FoodUse>? _uses;
  int? _usesAt;

  /// Call after logging, so ranking follows along.
  void invalidateUse() => _uses = null;

  Future<List<_Indexed>> _searchIndex() async {
    if (_index case final i?) return i;
    final rows = await db.customSelect(
      'SELECT f.*, '
      "(SELECT amount FROM food_nutrients n WHERE n.food_id = f.id AND n.nutrient_key = 'energy_kcal') AS kcal, "
      "(SELECT amount FROM food_nutrients n WHERE n.food_id = f.id AND n.nutrient_key = 'protein_g') AS protein "
      'FROM foods f WHERE f.archived = 0 ORDER BY f.verified DESC, f.name',
      readsFrom: {db.foods, db.foodNutrients},
    ).get();
    return _index = [
      for (final r in rows)
        _Indexed(
          FoodHit(
            id: r.read<int>('id'),
            name: r.read<String>('name'),
            source: r.read<String>('source'),
            verified: r.read<bool>('verified'),
            kcalPer100: r.readNullable<double>('kcal'),
            proteinPer100: r.readNullable<double>('protein'),
            brand: r.readNullable<String>('brand'),
            group: r.readNullable<String>('food_group'),
            leavesAt: leavesAt(r.read<String>('source'), r.read<DateTime>('created_at')),
          ),
          FoodSearch.words('${r.read<String>('name')} ${r.readNullable<String>('brand') ?? ''}'),
          r.readNullable<String>('source_ref'),
        ),
    ];
  }

  /// Use of each food over 90 days, with the hours around [now] singled out.
  Future<Map<int, FoodUse>> _usage(DateTime now) async {
    final stamp = dateKey(now) * 24 + now.hour;
    if (_uses != null && _usesAt == stamp) return _uses!;
    final from = dateKey(addDays(now, -90));
    final rows = await (db.selectOnly(db.logEntries)
          ..addColumns([db.logEntries.foodId, db.logEntries.eatenAt, db.logEntries.date, db.logEntries.grams])
          ..where(db.logEntries.foodId.isNotNull() & db.logEntries.date.isBiggerOrEqualValue(from))
          ..orderBy([OrderingTerm(expression: db.logEntries.eatenAt)]))
        .get();
    final minute = minuteOfDay(now);
    final out = <int, FoodUse>{};
    for (final r in rows) {
      final id = r.read(db.logEntries.foodId)!;
      final d = (minuteOfDay(r.read(db.logEntries.eatenAt)!) - minute).abs();
      final near = math.min(d, 1440 - d) <= 120;
      final since = daysBetween(fromDateKey(r.read(db.logEntries.date)!), now);
      final u = out[id] ?? const FoodUse();
      out[id] = FoodUse(count: u.count + 1, nearNow: u.nearNow + (near ? 1 : 0), daysSince: math.min(u.daysSince ?? since, since), lastGrams: r.read(db.logEntries.grams));
    }
    _usesAt = stamp;
    return _uses = out;
  }

  /// Search as you type. Matches prefixes, words in any order and small
  /// typos; foods usually eaten around this time of day rank first.
  Future<List<FoodHit>> search(String query, {FoodFilter filter = FoodFilter.all, int limit = 50, DateTime? now}) async {
    final uses = await _usage(now ?? DateTime.now());
    final q = FoodSearch.words(query);
    final scored = <(double, FoodHit)>[];
    if (filter != FoodFilter.recipes) {
      final offeredAt = clock();
      for (final f in await _searchIndex()) {
        final h = f.hit;
        final keep = switch (filter) {
          FoodFilter.verified => h.verified,
          FoodFilter.mine => h.source == 'custom' || h.source == 'ai_capture',
          FoodFilter.tempo => h.leavesAt != null,
          _ => true,
        };
        if (!keep || !(h.leavesAt?.isAfter(offeredAt) ?? true)) continue;
        final m = FoodSearch.match(q, f.words);
        if (m == null) continue;
        final u = uses[h.id] ?? const FoodUse();
        // "chicken" means chicken first, then the dishes made with it.
        final dish = q.isNotEmpty && h.group == 'dish' && f.words.any((w) => !q.contains(w));
        scored.add((m + FoodSearch.habit(u) + (h.verified ? .8 : 0) - (dish ? 5 : 0), h.withUse(u)));
      }
    }
    if (filter == FoodFilter.all || filter == FoodFilter.recipes) {
      for (final r in await listRecipes()) {
        final m = FoodSearch.match(q, FoodSearch.words(r.recipe.name));
        if (m == null) continue;
        final p = r.per100;
        scored.add((
          m + 1.5,
          FoodHit(id: r.recipe.id, name: r.recipe.name, source: 'recipe', verified: false, kcalPer100: p[NutrientKeys.energy], proteinPer100: p[NutrientKeys.protein], isRecipe: true),
        ));
      }
    }
    // Ties keep a stable, readable order.
    scored.sort((a, b) {
      final c = b.$1.compareTo(a.$1);
      return c != 0 ? c : a.$2.name.compareTo(b.$2.name);
    });
    return [for (final e in scored.take(limit)) e.$2];
  }

  /// Common foods for a meal, for someone with no history yet.
  Future<List<FoodHit>> starters(MealSlot slot) async {
    final byName = {for (final i in await _searchIndex()) if (i.hit.verified) i.hit.name: i.hit};
    return [for (final n in _starters[slot]!) ?byName[n]];
  }

  static const _starters = {
    MealSlot.breakfast: ['Egg, scrambled', 'Oatmeal, cooked with water', 'Whole-wheat bread', 'Greek yogurt, plain, lowfat', 'Banana', 'Coffee, brewed', 'Croissant', 'Orange juice'],
    MealSlot.lunch: ['Chicken breast, roasted', 'White rice, cooked', 'Pasta, cooked', 'Mixed salad greens', 'Tuna, canned in water', 'Lentils, cooked', 'Pizza, cheese', 'Baguette / French bread'],
    MealSlot.dinner: ['Salmon, farmed, cooked', 'Potatoes, boiled', 'Lean ground beef 95%, cooked', 'Broccoli, cooked', 'Pasta, cooked', 'White rice, cooked', 'Tomato-based pasta sauce', 'Pizza, cheese'],
    MealSlot.snack: ['Apple', 'Banana', 'Almonds', 'Greek yogurt, plain, lowfat', 'Dark chocolate 70-85%', 'Cheddar', 'Hummus', 'Protein bar'],
  };

  Future<List<FoodHit>> recentFoods({int limit = 12}) async {
    final rows = await db.customSelect(
      'SELECT f.id, f.name, f.source, f.verified, f.brand, f.food_group, MAX(l.logged_at) AS last, '
      "(SELECT amount FROM food_nutrients n WHERE n.food_id = f.id AND n.nutrient_key = 'energy_kcal') AS kcal, "
      "(SELECT amount FROM food_nutrients n WHERE n.food_id = f.id AND n.nutrient_key = 'protein_g') AS protein "
      'FROM log_entries l JOIN foods f ON f.id = l.food_id WHERE f.archived = 0 GROUP BY f.id ORDER BY last DESC LIMIT ?',
      variables: [Variable.withInt(limit)],
      readsFrom: {db.foods, db.logEntries, db.foodNutrients},
    ).get();
    return rows.map(_hit).toList();
  }

  Future<List<FoodHit>> frequentFoods({int limit = 12}) async {
    final rows = await db.customSelect(
      'SELECT f.id, f.name, f.source, f.verified, f.brand, f.food_group, COUNT(*) AS c, '
      "(SELECT amount FROM food_nutrients n WHERE n.food_id = f.id AND n.nutrient_key = 'energy_kcal') AS kcal, "
      "(SELECT amount FROM food_nutrients n WHERE n.food_id = f.id AND n.nutrient_key = 'protein_g') AS protein "
      'FROM log_entries l JOIN foods f ON f.id = l.food_id WHERE f.archived = 0 GROUP BY f.id ORDER BY c DESC LIMIT ?',
      variables: [Variable.withInt(limit)],
      readsFrom: {db.foods, db.logEntries, db.foodNutrients},
    ).get();
    return rows.map(_hit).toList();
  }

  FoodHit _hit(QueryRow r) => FoodHit(
        id: r.read<int>('id'),
        name: r.read<String>('name'),
        source: r.read<String>('source'),
        verified: r.read<bool>('verified'),
        brand: r.readNullable<String>('brand'),
        group: r.readNullable<String>('food_group'),
        kcalPer100: r.readNullable<double>('kcal'),
        proteinPer100: r.readNullable<double>('protein'),
      );

  // -------------------------------------------------------------------------
  // Recipes
  // -------------------------------------------------------------------------

  Future<int> saveRecipe({
    int? id,
    required String name,
    double? cookedWeightG,
    double? servings,
    String? notes,
    required List<({int? foodId, int? subRecipeId, double grams, String? portionLabel})> ingredients,
  }) async {
    return db.transaction(() async {
      var rid = id;
      if (rid == null) {
        rid = await db.into(db.recipes).insert(RecipesCompanion.insert(
              name: name,
              cookedWeightG: Value(cookedWeightG),
              servings: Value(servings),
              notes: Value(notes),
              createdAt: DateTime.now(),
            ));
      } else {
        await (db.update(db.recipes)..where((r) => r.id.equals(rid!))).write(RecipesCompanion(
              name: Value(name),
              cookedWeightG: Value(cookedWeightG),
              servings: Value(servings),
              notes: Value(notes),
            ));
        await (db.delete(db.recipeIngredients)..where((i) => i.recipeId.equals(rid!))).go();
      }
      var order = 0;
      for (final i in ingredients) {
        if (i.subRecipeId == rid) throw ArgumentError('A recipe cannot include itself');
        await db.into(db.recipeIngredients).insert(RecipeIngredientsCompanion.insert(
              recipeId: rid,
              foodId: Value(i.foodId),
              subRecipeId: Value(i.subRecipeId),
              grams: i.grams,
              portionLabel: Value(i.portionLabel),
              sortOrder: Value(order++),
            ));
      }
      return rid;
    });
  }

  Future<void> unarchiveRecipe(int id) => (db.update(db.recipes)..where((r) => r.id.equals(id))).write(const RecipesCompanion(archived: Value(false)));

  Future<void> archiveRecipe(int id) =>
      (db.update(db.recipes)..where((r) => r.id.equals(id))).write(const RecipesCompanion(archived: Value(true)));

  Future<RecipeDetail?> recipe(int id, {int depth = 0}) async {
    if (depth > RecipeMath.maxDepth) return null;
    final r = await (db.select(db.recipes)..where((x) => x.id.equals(id))).getSingleOrNull();
    if (r == null) return null;
    final rows = await (db.select(db.recipeIngredients)
          ..where((i) => i.recipeId.equals(id))
          ..orderBy([(i) => OrderingTerm(expression: i.sortOrder)]))
        .get();
    final items = <({RecipeIngredientRow row, String name, NutrientMap per100})>[];
    final specs = <RecipeIngredient>[];
    for (final row in rows) {
      if (row.foodId != null) {
        final f = await (db.select(db.foods)..where((x) => x.id.equals(row.foodId!))).getSingleOrNull();
        final p = await per100(row.foodId!);
        items.add((row: row, name: f?.name ?? 'Food', per100: p));
        specs.add(RecipeIngredient.food(grams: row.grams, per100: p));
      } else if (row.subRecipeId != null) {
        final sub = await recipe(row.subRecipeId!, depth: depth + 1);
        if (sub == null) continue;
        items.add((row: row, name: sub.recipe.name, per100: sub.per100));
        specs.add(RecipeIngredient.recipe(grams: row.grams, recipe: sub.spec));
      }
    }
    return RecipeDetail(
      recipe: r,
      ingredients: items,
      spec: RecipeSpec(ingredients: specs, cookedWeightG: r.cookedWeightG, servings: r.servings),
    );
  }

  Future<List<RecipeDetail>> listRecipes() async {
    final rs = await (db.select(db.recipes)..where((r) => r.archived.equals(false))..orderBy([(r) => OrderingTerm(expression: r.name)])).get();
    final out = <RecipeDetail>[];
    for (final r in rs) {
      final d = await recipe(r.id);
      if (d != null) out.add(d);
    }
    return out;
  }

  // -------------------------------------------------------------------------
  // Meal templates
  // -------------------------------------------------------------------------

  Future<int> saveTemplate(String name, MealSlot? slot, List<LogEntry> entries) => db.transaction(() async {
        final id = await db.into(db.mealTemplates).insert(MealTemplatesCompanion.insert(name: name, slot: Value(slot?.name), createdAt: DateTime.now()));
        for (final e in entries) {
          await db.into(db.mealTemplateItems).insert(MealTemplateItemsCompanion.insert(
                templateId: id,
                foodId: Value(e.foodId),
                recipeId: Value(e.recipeId),
                name: e.name,
                grams: e.grams,
                nutrientsJson: Value(e.nutrientsJson),
              ));
        }
        return id;
      });

  Future<List<({MealTemplate template, List<MealTemplateItem> items})>> templates() async {
    final ts = await (db.select(db.mealTemplates)..orderBy([(t) => OrderingTerm(expression: t.name)])).get();
    final out = <({MealTemplate template, List<MealTemplateItem> items})>[];
    for (final t in ts) {
      final items = await (db.select(db.mealTemplateItems)..where((i) => i.templateId.equals(t.id))).get();
      out.add((template: t, items: items));
    }
    return out;
  }

  /// Exact undo of [deleteTemplate].
  Future<void> restoreTemplate(MealTemplate t, List<MealTemplateItem> items) => db.transaction(() async {
        await db.into(db.mealTemplates).insertOnConflictUpdate(t);
        for (final i in items) {
          await db.into(db.mealTemplateItems).insertOnConflictUpdate(i);
        }
      });

  Future<void> deleteTemplate(int id) => (db.delete(db.mealTemplates)..where((t) => t.id.equals(id))).go();
}

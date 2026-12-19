import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/capture/capture_models.dart';
import 'package:forkcast/domain/capture/food_matcher.dart';
import 'package:forkcast/domain/capture/parser.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';

/// Editable state of one captured item on the review screen.
class ReviewItem {
  ReviewItem({
    required this.source,
    required this.name,
    required this.grams,
    required this.slot,
    required this.eatenAt,
    required this.saveAsFood,
    this.match,
    this.useVerified = false,
    this.logIt = true,
  });

  final CaptureItem source;
  String name;
  double? grams;
  MealSlot slot;
  DateTime eatenAt;
  bool saveAsFood;
  bool logIt;

  /// Suggested verified food (id, name, per-100 g, similarity).
  ({int id, String name, NutrientMap per100, double score})? match;
  bool useVerified;

  /// Nutrients for the current grams, from AI values or the verified match.
  NutrientMap get nutrients {
    final g = grams ?? source.grams ?? 100;
    if (useVerified && match != null) return NutrientMath.scalePer100(match!.per100, g);
    return source.portionFor(g);
  }

  NutrientMap? get per100 {
    final g = grams ?? source.grams;
    if (useVerified && match != null) return match!.per100;
    return source.per100(overrideGrams: g);
  }
}

class CaptureService {
  CaptureService({required this.db, required this.foods, required this.logs});
  final AppDatabase db;
  final FoodRepository foods;
  final LogRepository logs;

  Future<int> storeBatch(String raw, CaptureResult r) => db.into(db.captureBatches).insert(CaptureBatchesCompanion.insert(
        rawText: raw,
        parsedJson: Value(jsonEncode({
          'captures': r.captures.length,
          'foods': r.foods.length,
          'issues': [for (final i in r.allIssues) i.toString()],
        })),
        createdAt: DateTime.now(),
        result: r.ok ? 'parsed' : 'failed',
        itemCount: Value(r.itemCount),
      ));

  Future<void> setBatchResult(int id, String result) =>
      (db.update(db.captureBatches)..where((b) => b.id.equals(id))).write(CaptureBatchesCompanion(result: Value(result)));

  Future<List<CaptureBatch>> batches() =>
      (db.select(db.captureBatches)..orderBy([(b) => OrderingTerm(expression: b.createdAt, mode: OrderingMode.desc)])..limit(50)).get();

  /// Build review items, with verified-food suggestions.
  Future<List<ReviewItem>> reviewItems(CaptureResult r, {DateTime? now}) async {
    final t = now ?? DateTime.now();
    final verified = await foods.verifiedFoods();
    final out = <ReviewItem>[];
    void add(CaptureItem i, MealSlot? meal, DateTime? at, {bool log = true}) {
      final m = FoodMatcher.best(i.name, verified, (f) => f.name);
      final when = at ?? t;
      out.add(ReviewItem(
        source: i,
        name: i.name,
        grams: i.grams,
        slot: meal ?? MealSlot.fromTime(when),
        eatenAt: when,
        saveAsFood: i.saveAsFood,
        logIt: log,
        match: m == null ? null : (id: m.item.id, name: m.item.name, per100: m.item.per100, score: m.score),
      ));
    }

    for (final c in r.captures) {
      for (final i in c.items) {
        add(i, c.meal, c.eatenAt);
      }
    }
    for (final f in r.foods) {
      add(f, null, null, log: false);
    }
    return out;
  }

  /// Persist reviewed items: log entries and/or reusable foods.
  Future<({int logged, int foodsCreated})> save(int batchId, List<ReviewItem> items) async {
    var logged = 0;
    var created = 0;
    for (final it in items) {
      final g = it.grams ?? it.source.grams;
      if (g == null || g <= 0) continue;
      int? foodId;
      if (it.useVerified && it.match != null) foodId = it.match!.id;
      if (it.saveAsFood && !(it.useVerified && it.match != null)) {
        final per100 = it.per100;
        if (per100 != null) {
          foodId = await foods.createFood(
            name: it.name,
            source: FoodSource.aiCapture,
            per100: per100,
            brand: it.source.brand,
            defaultServingG: g,
            portions: [
              for (final p in it.source.portions) PortionOption(p.label, p.grams),
              if (it.source.householdMeasure != null && it.source.portions.isEmpty) PortionOption(it.source.householdMeasure!, g),
            ],
          );
          created++;
        }
      }
      if (it.logIt) {
        await logs.add(LogDraft(
          name: it.name,
          slot: it.slot,
          eatenAt: it.eatenAt,
          grams: g,
          nutrients: it.nutrients,
          foodId: foodId,
          inline: foodId == null,
          captureConfidence: it.source.confidence,
          captureBatchId: batchId,
        ));
        logged++;
      }
    }
    await setBatchResult(batchId, 'saved');
    return (logged: logged, foodsCreated: created);
  }

  CaptureResult parse(String raw) => const CaptureParser().parse(raw);
}

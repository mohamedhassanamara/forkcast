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
    this.day,
    this.correction,
  });

  /// Day it counts towards when that is not [eatenAt]'s date.
  DateTime? day;

  /// What the user changed the last time this name was captured.
  final FoodCorrection? correction;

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
  ///
  /// The slot, day and time are where the user asked to log; a meal or time
  /// written in the capture wins. A swap or a new name from last time is
  /// applied again (the review says so); a changed amount is only suggested.
  Future<List<ReviewItem>> reviewItems(CaptureResult r, {DateTime? now, MealSlot? slot, DateTime? day, DateTime? time}) async {
    final t = now ?? DateTime.now();
    final verified = await foods.verifiedFoods();
    final past = {for (final c in await db.select(db.foodCorrections).get()) c.nameKey: c};
    final own = <int, ({int id, String name, NutrientMap per100, double score})>{};
    for (final c in past.values) {
      final id = c.foodId;
      if (id == null || own.containsKey(id)) continue;
      final d = await foods.detail(id);
      if (d != null && foods.offered(d.food)) own[id] = (id: id, name: d.food.name, per100: d.per100, score: 1);
    }
    final out = <ReviewItem>[];
    void add(CaptureItem i, MealSlot? meal, DateTime? at, {bool log = true}) {
      final m = FoodMatcher.best(i.name, verified, (f) => f.name, isDish: (f) => f.group == 'dish');
      final when = at ?? time ?? t;
      final c = past[correctionKey(i.name)];
      final swapped = c?.foodId == null ? null : own[c!.foodId];
      out.add(ReviewItem(
        source: i,
        name: c?.rename ?? i.name,
        grams: i.grams,
        slot: meal ?? slot ?? MealSlot.fromTime(when),
        day: at == null ? day : null,
        correction: c,
        useVerified: swapped != null,
        eatenAt: when,
        saveAsFood: i.saveAsFood,
        logIt: log,
        match: swapped ?? (m == null ? null : (id: m.item.id, name: m.item.name, per100: m.item.per100, score: m.score)),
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

  /// Persist reviewed items: log entries and/or reusable foods. With [tempo],
  /// what is not kept for good can still be found for 24 hours.
  Future<({List<int> ids, int logged, int foodsCreated, int tempo})> save(int batchId, List<ReviewItem> items, {bool tempo = false}) async {
    final ids = <int>[];
    var created = 0;
    var passing = 0;
    for (final it in items) {
      final g = it.grams ?? it.source.grams;
      if (g == null || g <= 0) continue;
      int? foodId;
      if (it.useVerified && it.match != null) foodId = it.match!.id;
      final keep = it.saveAsFood;
      if ((keep || (tempo && it.logIt)) && !(it.useVerified && it.match != null)) {
        final per100 = it.per100;
        if (per100 != null) {
          foodId = await foods.createFood(
            name: it.name,
            source: keep ? FoodSource.aiCapture : FoodSource.tempo,
            per100: per100,
            brand: it.source.brand,
            defaultServingG: g,
            portions: [
              for (final p in it.source.portions) PortionOption(p.label, p.grams),
              if (it.source.householdMeasure != null && it.source.portions.isEmpty) PortionOption(it.source.householdMeasure!, g),
            ],
          );
          keep ? created++ : passing++;
        }
      }
      if (it.logIt) {
        ids.add(await logs.add(LogDraft(
          name: it.name,
          slot: it.slot,
          eatenAt: it.eatenAt,
          grams: g,
          nutrients: it.nutrients,
          foodId: foodId,
          inline: foodId == null,
          captureConfidence: it.source.confidence,
          captureBatchId: batchId,
          day: it.day,
        )));
      }
    }
    await _learn(items);
    await setBatchResult(batchId, 'saved');
    return (ids: ids, logged: ids.length, foodsCreated: created, tempo: passing);
  }

  static String correctionKey(String name) => name.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  /// Remembers what was changed in a review, for the next capture of the same
  /// thing. Taking a change back forgets it.
  Future<void> _learn(List<ReviewItem> items) async {
    for (final it in items) {
      if (!it.logIt && !it.saveAsFood) continue;
      final key = correctionKey(it.source.name);
      final est = it.source.grams;
      final g = it.grams;
      final ratio = est != null && est > 0 && g != null && (g / est - 1).abs() > .02 ? g / est : null;
      final rename = it.name != it.source.name ? it.name : null;
      final foodId = it.useVerified ? it.match?.id : null;
      if (ratio == null && rename == null && foodId == null) {
        await (db.delete(db.foodCorrections)..where((c) => c.nameKey.equals(key))).go();
        continue;
      }
      await db.into(db.foodCorrections).insertOnConflictUpdate(FoodCorrectionsCompanion.insert(
            nameKey: key,
            rename: Value(rename),
            foodId: Value(foodId),
            gramsRatio: Value(ratio),
            uses: Value((it.correction?.uses ?? 0) + 1),
            updatedAt: DateTime.now(),
          ));
    }
  }

  CaptureResult parse(String raw) => const CaptureParser().parse(raw);
}

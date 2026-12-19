import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';

import '../helpers.dart';

/// Validates the bundled verified food database (assets/db/foods.json).
void main() {
  final doc = jsonDecode(foodsJson()) as Map<String, dynamic>;
  final foods = (doc['foods'] as List<dynamic>).cast<Map<String, dynamic>>();

  test('schema header and size', () {
    expect(doc['schema'], 'forkcast.fooddb.v1');
    expect(foods.length, greaterThanOrEqualTo(300));
  });

  test('ids unique, names unique, all nutrient keys in the catalog', () {
    expect(foods.map((f) => f['id']).toSet().length, foods.length);
    expect(foods.map((f) => f['name']).toSet().length, foods.length);
    for (final f in foods) {
      for (final k in (f['nutrients_per_100g'] as Map<String, dynamic>).keys) {
        expect(NutrientCatalog.byKey.containsKey(k), isTrue, reason: '${f['name']}: $k');
      }
    }
  });

  test('energy and three macros present, nothing negative', () {
    for (final f in foods) {
      final n = f['nutrients_per_100g'] as Map<String, dynamic>;
      for (final k in [NutrientKeys.energy, NutrientKeys.protein, NutrientKeys.carbs, NutrientKeys.fat]) {
        expect(n[k], isNotNull, reason: '${f['name']} missing $k');
      }
      for (final e in n.entries) {
        if (e.value != null) expect((e.value as num) >= 0, isTrue, reason: '${f['name']} ${e.key}');
      }
    }
  });

  test('Atwater within 20% (exceptions logged and bounded)', () {
    final exceptions = <String>[];
    for (final f in foods) {
      final n = {for (final e in (f['nutrients_per_100g'] as Map<String, dynamic>).entries) e.key: (e.value as num?)?.toDouble()};
      final kcal = n[NutrientKeys.energy]!;
      if (kcal < 20) continue; // tiny values (coffee, greens): relative error is meaningless
      final a = NutrientMath.atwater(n);
      final b = NutrientMath.atwaterCarbIncludesFiber(n);
      final err = [a, b].map((x) => (x - kcal).abs() / kcal).reduce((x, y) => x < y ? x : y);
      if (err > 0.2) exceptions.add('${f['name']}: label $kcal vs Atwater ${a.round()}/${b.round()}');
    }
    // USDA uses food-specific Atwater factors; a few foods legitimately differ.
    // ignore: avoid_print
    if (exceptions.isNotEmpty) print('Atwater exceptions:\n${exceptions.join('\n')}');
    expect(exceptions.length, lessThanOrEqualTo(foods.length ~/ 25));
  });

  test('portions have positive grams', () {
    for (final f in foods) {
      for (final p in (f['portions'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        expect((p['grams'] as num) > 0, isTrue);
        expect((p['label'] as String).isNotEmpty, isTrue);
      }
    }
  });
}

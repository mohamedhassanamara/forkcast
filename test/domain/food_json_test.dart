import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/domain/capture/food_json.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';

void main() {
  test('the template itself parses as a food JSON skeleton', () {
    final filled = foodJsonTemplate.replaceFirst('"energy_kcal":null', '"energy_kcal":250');
    final f = parseFoodJson(filled);
    expect(f.perServing, isFalse);
    expect(f.nutrients, {NutrientKeys.energy: 250});
  });

  test('per 100 g with nulls kept unknown', () {
    final f = parseFoodJson('{"schema":"forkcast.food.v1","name":"Greek yogurt 2%","brand":"Fage","basis":"per_100g", '
        '"nutrients":{"energy_kcal":73,"protein_g":9.9,"fat_g":2,"carbs_g":3.9,"vitamin_d_mcg":null}}');
    expect(f.name, 'Greek yogurt 2%');
    expect(f.brand, 'Fage');
    expect(f.perServing, isFalse);
    expect(f.nutrients[NutrientKeys.protein], 9.9);
    expect(f.nutrients.containsKey(NutrientKeys.vitaminD), isFalse);
    expect(f.warnings, isEmpty);
  });

  test('per serving, fenced, smart quotes, aliases and units in values', () {
    final f = parseFoodJson('Here you go:\n```json\n{“name”: “Protein bar”, “basis”: “per serving”, “serving_g”: “60 g”, '
        '“nutrients”: {“calories”: 210, “protein”: “20 g”, “sodium”: “0.2 g”, “Vitamin D”: “80 IU”,}}\n```');
    expect(f.name, 'Protein bar');
    expect(f.perServing, isTrue);
    expect(f.servingG, 60);
    expect(f.nutrients[NutrientKeys.energy], 210);
    expect(f.nutrients[NutrientKeys.protein], 20);
    expect(f.nutrients[NutrientKeys.sodium], closeTo(200, 1e-9));
    expect(f.nutrients[NutrientKeys.vitaminD], closeTo(2, 1e-9));
  });

  test('kJ energy is converted and a capture-style wrapper is accepted', () {
    final f = parseFoodJson('{"items":[{"name":"Oat drink","energy_kj":200,"fat_g":1.5}]}');
    expect(f.name, 'Oat drink');
    expect(f.nutrients[NutrientKeys.energy], closeTo(47.8, 0.1));
  });

  test('per serving without a size warns', () {
    final f = parseFoodJson('{"name":"Cookie","basis":"per_serving","nutrients":{"energy_kcal":90}}');
    expect(f.perServing, isTrue);
    expect(f.servingG, isNull);
    expect(f.warnings.single, contains('serving_g'));
  });

  test('rejects text with no object or no nutrients', () {
    expect(() => parseFoodJson('just some text'), throwsA(isA<FoodJsonException>()));
    expect(() => parseFoodJson('{"name":"x","nutrients":{"energy_kcal":null}}'), throwsA(isA<FoodJsonException>()));
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/domain/capture/aliases.dart';
import 'package:forkcast/domain/capture/capture_models.dart';
import 'package:forkcast/domain/capture/capture_prompt.dart';
import 'package:forkcast/domain/capture/parser.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';

String fx(String name) => File('test/fixtures/captures/$name').readAsStringSync();

void main() {
  const parser = CaptureParser();
  CaptureResult p(String name) => parser.parse(fx(name));
  CaptureItem first(CaptureResult r) => r.captures.first.items.first;
  bool has(CaptureItem i, IssueCode c) => i.issues.any((x) => x.code == c);

  test('01 clean capture', () {
    final r = p('01_clean.json');
    expect(r.ok, isTrue);
    expect(r.captures.single.meal, MealSlot.lunch);
    expect(r.captures.single.eatenAt!.toUtc(), DateTime.utc(2026, 12, 19, 12, 10));
    final i = first(r);
    expect(i.grams, 180);
    expect(i.rawNutrients[NutrientKeys.energy], 297);
    expect(i.rawNutrients[NutrientKeys.niacin], 20.1);
    expect(i.confidence, 0.8);
    expect(has(i, IssueCode.atwaterMismatch), isFalse);
  });

  test('02 markdown fences', () {
    final r = p('02_fenced.txt');
    expect(r.ok, isTrue);
    expect(first(r).name, 'Oatmeal with milk');
  });

  test('03 prose around JSON', () {
    final r = p('03_prose_around.txt');
    expect(r.ok, isTrue);
    expect(r.captures.single.meal, MealSlot.dinner);
  });

  test('04 smart quotes and trailing commas', () {
    final r = p('04_smart_quotes_trailing_commas.txt');
    expect(r.ok, isTrue);
    expect(first(r).rawNutrients[NutrientKeys.fiber], 3.1);
  });

  test('05 comments', () {
    final r = p('05_comments.txt');
    expect(r.ok, isTrue);
    expect(first(r).rawNutrients[NutrientKeys.energy], 220);
  });

  test('06 key aliases', () {
    final i = first(p('06_aliases.json'));
    final n = i.rawNutrients;
    expect(n[NutrientKeys.energy], 320);
    expect(n[NutrientKeys.carbs], 45);
    expect(n[NutrientKeys.fiber], 12);
    expect(n[NutrientKeys.satFat], 1.2);
    expect(n[NutrientKeys.vitaminC], 10);
    expect(n[NutrientKeys.folate], 180);
    expect(n[NutrientKeys.b12], 0);
    expect(n[NutrientKeys.potassium], 800);
  });

  test('07 values with units in strings are converted', () {
    final i = first(p('07_units_in_strings.json'));
    final n = i.rawNutrients;
    expect(i.grams, 150);
    expect(n[NutrientKeys.energy], 312);
    expect(n[NutrientKeys.protein], 30);
    expect(n[NutrientKeys.sodium], closeTo(90, 1e-6));
    expect(n[NutrientKeys.selenium], closeTo(50, 1e-6));
    expect(n[NutrientKeys.vitaminD], closeTo(15, 1e-6));
    expect(n[NutrientKeys.b12], 4.2);
    expect(n[NutrientKeys.iron], closeTo(0.5, 1e-6));
  });

  test('08 IU conversion: D exact, A and E flagged', () {
    final i = first(p('08_iu_ambiguous.json'));
    expect(i.rawNutrients[NutrientKeys.vitaminD], closeTo(2.5, 1e-6));
    expect(i.rawNutrients[NutrientKeys.vitaminA], closeTo(150, 1e-6));
    expect(i.rawNutrients[NutrientKeys.vitaminE], closeTo(6.7, 1e-6));
    final ambiguous = i.issues.where((x) => x.code == IssueCode.ambiguousUnit).map((x) => x.nutrientKey).toSet();
    expect(ambiguous, {NutrientKeys.vitaminA, NutrientKeys.vitaminE});
  });

  test('09 null-ish values stay unknown, never 0; low confidence warns', () {
    final i = first(p('09_nulls.json'));
    for (final k in [NutrientKeys.iron, NutrientKeys.zinc, NutrientKeys.vitaminC, NutrientKeys.calcium, NutrientKeys.magnesium]) {
      expect(i.rawNutrients.containsKey(k), isTrue, reason: k);
      expect(i.rawNutrients[k], isNull, reason: k);
    }
    expect(has(i, IssueCode.lowConfidence), isTrue);
  });

  test('10 array of captures', () {
    final r = p('10_array_of_captures.json');
    expect(r.captures.length, 2);
    expect(r.captures.map((c) => c.meal), [MealSlot.breakfast, MealSlot.lunch]);
  });

  test('11 foods schema defines foods without logging', () {
    final r = p('11_foods_schema.json');
    expect(r.ok, isTrue);
    expect(r.captures, isEmpty);
    expect(r.foods.length, 2);
    expect(r.foods.first.basis, CaptureBasis.per100g);
    expect(r.foods.first.portions.length, 2);
    expect(r.foods.first.saveAsFood, isTrue);
    expect(r.foods.last.per100()![NutrientKeys.energy], 420);
  });

  test('12 invalid input gives a graceful error', () {
    final r = p('12_invalid.txt');
    expect(r.ok, isFalse);
    expect(r.errors.single.code, IssueCode.invalidJson);
  });

  test('13 truncated JSON is repaired', () {
    final r = p('13_truncated.txt');
    expect(r.ok, isTrue);
    expect(first(r).rawNutrients[NutrientKeys.fat], 15);
  });

  test('14 per_100g basis scales by quantity', () {
    final i = first(p('14_per_100g.json'));
    expect(i.basis, CaptureBasis.per100g);
    expect(i.portionNutrients[NutrientKeys.protein], closeTo(19.8, 1e-6));
    expect(i.portionFor(100)[NutrientKeys.calcium], 115);
  });

  test('15 count units: grams field, household measure, missing grams', () {
    final items = p('15_count_units.json').captures.single.items;
    expect(items[0].grams, 64);
    expect(items[1].grams, 13.5);
    expect(items[2].grams, isNull);
    expect(items[2].needsGrams, isTrue);
    expect(has(items[2], IssueCode.missingGrams), isTrue);
  });

  test('16 Atwater mismatch warns', () {
    expect(has(first(p('16_atwater_mismatch.json')), IssueCode.atwaterMismatch), isTrue);
  });

  test('17 implausible, negative and >5x RDA warn', () {
    final i = first(p('17_implausible.json'));
    expect(has(i, IssueCode.implausibleValue), isTrue);
    expect(has(i, IssueCode.negativeValue), isTrue);
    expect(i.rawNutrients[NutrientKeys.sodium], isNull);
    expect(i.issues.any((x) => x.code == IssueCode.aboveRda && x.nutrientKey == NutrientKeys.iron), isTrue);
  });

  test('18 python-style single quotes and True/None', () {
    final r = p('18_python_style.txt');
    expect(r.ok, isTrue);
    final i = first(r);
    expect(i.name, "Chef's salad");
    expect(i.saveAsFood, isTrue);
    expect(i.rawNutrients[NutrientKeys.vitaminK], isNull);
  });

  test('19 unquoted numbers with units', () {
    final i = first(p('19_unquoted_units.txt'));
    expect(i.rawNutrients[NutrientKeys.protein], 52);
    expect(i.rawNutrients[NutrientKeys.fat], 23);
    expect(i.rawNutrients[NutrientKeys.zinc], 9);
    expect(i.rawNutrients[NutrientKeys.b12], 4.8);
  });

  test('20 nutrients at item top level, no schema', () {
    final i = first(p('20_top_level_item_fields.json'));
    expect(i.grams, 30);
    expect(i.rawNutrients[NutrientKeys.energy], 174);
    expect(i.rawNutrients[NutrientKeys.magnesium], 81);
    expect(i.rawNutrients[NutrientKeys.fiber], 3.7);
  });

  test('21 kJ energy and unit-suffixed keys', () {
    final i = first(p('21_kj_and_keys_with_units.json'));
    expect(i.rawNutrients[NutrientKeys.energy], closeTo(164.9, 0.1));
    expect(i.rawNutrients[NutrientKeys.sodium], closeTo(320, 1e-6));
    expect(i.rawNutrients[NutrientKeys.vitaminD], 0);
    expect(i.rawNutrients[NutrientKeys.carbs], 33);
  });

  test('22 meals wrapper, ranges, approximations, percent confidence', () {
    final r = p('22_meals_wrapper_and_ranges.json');
    final i = first(r);
    expect(i.rawNutrients[NutrientKeys.energy], 290);
    expect(i.rawNutrients[NutrientKeys.protein], 37);
    expect(i.rawNutrients[NutrientKeys.calcium], 570);
    expect(i.confidence, closeTo(0.85, 1e-9));
  });

  test('23 single item object', () {
    final r = p('23_single_item_object.json');
    expect(r.ok, isTrue);
    expect(first(r).name, 'Medium apple');
  });

  test('24 two objects back to back', () {
    expect(p('24_two_objects_back_to_back.txt').captures.length, 2);
  });

  test('25 empty items is an error', () {
    final r = p('25_empty_items.json');
    expect(r.ok, isFalse);
    expect(r.errors.first.code, IssueCode.noItems);
  });

  test('every fixture parses without throwing', () {
    for (final f in Directory('test/fixtures/captures').listSync().whereType<File>()) {
      expect(() => parser.parse(f.readAsStringSync()), returnsNormally);
    }
  });

  test('empty and garbage input', () {
    expect(parser.parse('').ok, isFalse);
    expect(parser.parse('{{{{').ok, isFalse);
    expect(parser.parse('[1,2,3]').ok, isFalse);
  });

  test('clipboard detection', () {
    expect(looksLikeCapture(fx('01_clean.json')), isTrue);
    expect(looksLikeCapture('hello world, nothing here'), isFalse);
  });

  group('prompt and parser stay in sync', () {
    test('every prompt nutrient key resolves to itself', () {
      for (final k in capturePromptNutrientKeys) {
        expect(NutrientCatalog.byKey.containsKey(k), isTrue, reason: k);
        expect(resolveNutrientKey(k)?.key, k, reason: k);
        expect(capturePrompt, contains('"$k"'));
      }
    });

    test('the schema line in the prompt parses as a capture', () {
      final line = capturePrompt.split('\n').firstWhere((l) => l.startsWith('{"schema"'));
      final filled = line
          .replaceAll('<number>', '100')
          .replaceAll('<estimated grams if unit is not g>', '100')
          .replaceAll('<0..1>', '0.8');
      final r = parser.parse(filled);
      expect(r.captures.single.items.single.rawNutrients.keys.toSet(), capturePromptNutrientKeys.toSet());
    });
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/domain/label/label_parser.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';

/// What Apple's text reader returned for drawn labels (test/fixtures/labels).
LabelRead read(String name) => parseLabel([
      for (final w in jsonDecode(File('test/fixtures/labels/$name.json').readAsStringSync()) as List) LabelWord.of(w as List),
    ])!;

/// Lines of text at even spacing, for cases that need no photo.
LabelRead? lines(List<List<(String, double)>> rows) => parseLabel([
      for (final (i, r) in rows.indexed)
        for (final (text, x) in r)
          for (final (j, w) in text.split(' ').indexed) LabelWord(w, x + j * 60, i * 40, x + j * 60 + 50, i * 40, 20),
    ]);

const _kcal = NutrientKeys.energy;
const _fat = NutrientKeys.fat;
const _sat = NutrientKeys.satFat;
const _carbs = NutrientKeys.carbs;
const _sugars = NutrientKeys.sugars;
const _fiber = NutrientKeys.fiber;
const _protein = NutrientKeys.protein;
const _sodium = NutrientKeys.sodium;

void main() {
  const biscuit = {_kcal: 489.0, _fat: 22.5, _sat: 10.9, _carbs: 67.1, _sugars: 31.0, _fiber: 3.1, _protein: 7.0, _sodium: 232.0};
  for (final name in ['fr_two_columns', 'fr_tilted', 'fr_perspective']) {
    test('$name: takes the 100 g column and the serving size', () {
      final r = read('$name.latin');
      expect(r.nutrients, biscuit);
      expect((r.perServing, r.servingG), (false, 30));
      expect(r.check, isEmpty);
      expect(r.notes.single, contains('fiber apart'));
    });
  }

  test('English label with the serving column first', () {
    final r = read('en_serving_first.latin');
    expect(r.nutrients, {_kcal: 485.0, _fat: 22.1, _sat: 10.3, _carbs: 65.9, _sugars: 28.9, _fiber: 2.4, _protein: 7.1, _sodium: 332.0});
    expect((r.perServing, r.servingG), (false, 12.5));
    expect(r.check, isEmpty);
  });

  test('units printed next to the names, kJ/kcal as a pair, a mineral', () {
    final r = read('units_in_names.latin');
    expect(r.nutrients, {_kcal: 94.0, _fat: 3.1, _sat: 2.0, _carbs: 12.4, _sugars: 12.1, _protein: 3.6, _sodium: 52.0, NutrientKeys.calcium: 130.0});
    expect(r.servingG, 125);
    expect(r.check, isEmpty);
  });

  test('a paragraph instead of a table, after the ingredients', () {
    final r = read('linear.latin');
    expect(r.nutrients, {_kcal: 470.0, _fat: 19.0, _sat: 2.3, _carbs: 69.9, _sugars: 24.0, _fiber: 3.9, _protein: 6.4, _sodium: 300.0});
    expect((r.perServing, r.servingG), (false, null));
    expect(r.check, isEmpty);
  });

  test('Italian', () {
    expect(read('italian.latin').nutrients, {_kcal: 359.0, _fat: 2.0, _sat: .5, _carbs: 74.2, _sugars: 3.5, _fiber: 3.0, _protein: 12.5, _sodium: 5.2});
  });

  test('Arabic', () {
    final r = read('arabic.arabic');
    expect(r.nutrients, {_kcal: 352.0, _fat: 1.5, _sat: .3, _carbs: 74.0, _sugars: 3.5, _fiber: 3.0, _protein: 12.0, _sodium: 8.0});
    expect(r.perServing, isFalse);
    expect(r.check, isEmpty);
  });

  for (final name in ['bilingual_drink.latin', 'bilingual_drink.arabic']) {
    test('$name: a drink per 100 ml', () {
      final r = read(name);
      expect(r.nutrients, {_kcal: 44.0, _fat: .5, _sat: 0.0, _carbs: 10.6, _sugars: 10.6, _protein: 0.0, _sodium: 4.0});
      expect(r.check, isEmpty);
    });
  }

  for (final name in ['us', 'us_small']) {
    test('$name: American label, per serving, fiber already in carbs', () {
      final r = read('$name.latin');
      expect((r.perServing, r.servingG), (true, 55));
      expect(r.nutrients, {
        _kcal: 230.0, _fat: 8.0, _sat: 1.0, NutrientKeys.cholesterol: 0.0, _sodium: 160.0, _carbs: 37.0, _fiber: 4.0, _sugars: 12.0, NutrientKeys.addedSugars: 10.0,
        _protein: 3.0, NutrientKeys.vitaminD: 2.0, NutrientKeys.calcium: 260.0, NutrientKeys.iron: 8.0, NutrientKeys.potassium: 240.0,
      });
      expect(r.check, isEmpty);
    });
  }

  test('a misread value is flagged, not trusted', () {
    final r = lines([
      [('pour 100 g', 500), ('portion 50 g', 900)],
      [('Energie', 0), ('400 kcal', 500), ('200 kcal', 900)],
      [('Lipides', 0), ('10 g', 500), ('5 g', 900)],
      [('Glucides', 0), ('16 g', 500), ('30 g', 900)],
      [('Proteines', 0), ('17 g', 500), ('8,5 g', 900)],
    ])!;
    expect(r.check, containsAll([_carbs, _kcal]));
    expect(r.check, isNot(contains(_fat)));
  });

  test('"g" read as 9, O read as zero, a wrong letter in a name', () {
    final r = lines([
      [('pour 100 g', 500)],
      [('Energie', 0), ('100 kcal', 500)],
      [('Lipides', 0), ('0,59', 500)],
      [('Glucldes', 0), ('20 g', 500)],
      [('dont sucres', 0), ('O,8 g', 500)],
      [('Proteines', 0), ('4 g', 500)],
    ])!;
    expect(r.nutrients, {_kcal: 100.0, _fat: .5, _carbs: 20.0, _sugars: .8, _protein: 4.0});
    expect(r.check, {_fat});
  });

  test('Arabic: "g" on the left read as 9', () {
    final r = lines([
      [('kcal 352', 0), ('الطاقة', 500)],
      [('g 1,5', 0), ('الدهون', 500)],
      [('g 71', 0), ('الكربوهيدرات', 500)],
      [('93', 0), ('الألياف', 500)],
      [('g 12', 0), ('البروتينات', 500)],
    ])!;
    expect((r.nutrients[_fiber], r.nutrients[_carbs]), (3, 74));
    expect(r.check, {_fiber});
  });

  test('a number stuck to a stray letter is left out', () {
    final r = lines([
      [('kcal 352', 0), ('الطاقة', 500)],
      [('g 12', 0), ('البروتينات', 500)],
      [("Z0'0", 0), ('الملح', 500)],
    ])!;
    expect(r.nutrients.containsKey(_sodium), isFalse);
  });

  test('more than 100 g in 100 g is marked, fiber included', () {
    final r = lines([
      [('pour 100 g', 500)],
      [('Energie', 0), ('352 kcal', 500)],
      [('Lipides', 0), ('1,5 g', 500)],
      [('Glucides', 0), ('71 g', 500)],
      [('Fibres', 0), ('93 g', 500)],
      [('Proteines', 0), ('12 g', 500)],
    ])!;
    expect(r.check, containsAll([_carbs, _fiber]));
  });

  test('only kJ; no column heading is said out loud', () {
    final r = lines([
      [('Energie', 0), ('1046 kJ', 500)],
      [('Lipides', 0), ('10 g', 500)],
      [('Glucides', 0), ('30 g', 500)],
      [('Proteines', 0), ('10 g', 500)],
    ])!;
    expect(r.nutrients[_kcal], 250);
    expect(r.notes.single, contains('per 100 g or per serving'));
  });

  test('a value missing from the 100 g column is worked out and flagged', () {
    final r = lines([
      [('pour 100 g', 500), ('portion 50 g', 900)],
      [('Energie', 0), ('400 kcal', 500), ('200 kcal', 900)],
      [('Lipides', 0), ('6 g', 900)],
      [('Glucides', 0), ('60 g', 500), ('30 g', 900)],
      [('Proteines', 0), ('13 g', 500), ('6,5 g', 900)],
    ])!;
    expect(r.nutrients[_fat], 12);
    expect(r.check, {_fat});
  });

  group('photos of real packages', () {
    List<LabelWord> look(String name) => [for (final w in jsonDecode(File('test/fixtures/labels/$name.json').readAsStringSync()) as List) LabelWord.of(w as List)];

    test('upside down, ingredients in ten languages beside the table, "Protien"', () {
      final r = parseLabel(look('real_nuts.latin'))!;
      expect(r.nutrients, containsPair(_kcal, 150));
      expect(r.nutrients, allOf(containsPair(_fat, 11.5), containsPair(_sat, 2.3), containsPair(_sodium, 330), containsPair(_carbs, 9), containsPair(_fiber, 2), containsPair(_sugars, .7), containsPair(_protein, 5.3)));
      expect((r.perServing, r.servingG), (true, 28));
      expect(r.check, isEmpty);
    });

    test('a drink with "<1 g" lines and a full ingredient list', () {
      final r = parseLabel(look('real_drink.latin'))!;
      expect(r.nutrients, {_kcal: 17.0, _carbs: 1.0, _fat: 1.0, _protein: 1.0, NutrientKeys.vitaminC: 4.5});
      expect(r.perServing, isFalse);
    });

    test('a curved jar: the second look finds the fat the first one lost', () {
      final latin = look('real_jar.latin');
      expect(parseLabel(latin)!.nutrients, isNot(contains(_fat)));
      final r = parseLabel(mergeLooks(latin, look('real_jar.arabic')))!;
      expect(r.nutrients, {_kcal: 550.36, _fat: 46.033, _carbs: 36.456, _sugars: 17.409, _fiber: 5.484, _protein: 13.08, _sodium: 59.2});
      expect(r.check, isEmpty);
    });

    test('a fold hides the French names: the Arabic ones are used', () {
      final r = parseLabel(mergeLooks(look('real_folded.latin'), look('real_folded.arabic')))!;
      expect(r.nutrients, allOf(containsPair(_kcal, 507.9), containsPair(_sat, 11.6), containsPair(_sodium, 105.7), containsPair(_carbs, 70.3), containsPair(_fiber, 2.7), containsPair(_sugars, 32.5), containsPair(_protein, 5.2)));
      expect(r.nutrients[_fat], closeTo(22.29, .3));
      expect(r.check, contains(_kcal), reason: 'the decimal point was lost, so it is marked');
    });

    test('the same pack as another phone reads it: misspelled Arabic names still count', () {
      final r = parseLabel(mergeLooks(look('real_folded_phone.latin'), look('real_folded_phone.arabic')))!;
      expect(r.nutrients, allOf(containsPair(_fat, 22.29), containsPair(_sat, 11.6), containsPair(_carbs, 70.3), containsPair(_fiber, 2.7), containsPair(_sugars, 32.5)));
      expect(r.nutrients, isNot(contains(_kcal)), reason: 'not legible: left empty, not guessed');
    });
  });

  test('scraps of a label: every number is marked', () {
    final r = lines([
      [('Energie', 0), ('50,79 kcal', 500)],
      [('satures', 0), ('0.1 g', 500)],
    ])!;
    expect(r.check, {_kcal, _sat});
    expect(r.notes.last, contains('hard to read'));
  });

  test('"<1 g" misread as "61 g": the vitamin beside them is marked too', () {
    final r = lines([
      [('pour 100 ml', 500)],
      [('Energie', 0), ('17 kcal', 500)],
      [('Lipides', 0), ('61 g', 500)],
      [('Glucides', 0), ('1 g', 500)],
      [('Proteines', 0), ('61 g', 500)],
      [('Vitamine C', 0), ('245 mg', 500)],
    ])!;
    expect(r.check, contains(NutrientKeys.vitaminC));
  });

  test('no table', () {
    expect(lines([[('Best before 12 2027', 0)], [('Poids net 250 g', 0)]]), isNull);
    expect(parseLabel(const []), isNull);
  });
}

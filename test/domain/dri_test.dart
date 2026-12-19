import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/dri.dart';
import 'package:forkcast/domain/nutrients/units.dart';

void main() {
  final table = DriTable.fromJson(
    jsonDecode(File('assets/db/dri.json').readAsStringSync()) as Map<String, dynamic>,
  );

  test('known reference values', () {
    expect(table.lookup('iron_mg', Sex.male, 25)!.target, 8);
    expect(table.lookup('iron_mg', Sex.male, 60)!.target, 8);
    expect(table.lookup('iron_mg', Sex.female, 25)!.target, 18);
    expect(table.lookup('iron_mg', Sex.female, 45)!.target, 18);
    expect(table.lookup('iron_mg', Sex.female, 55)!.target, 8);
    expect(table.lookup('iron_mg', Sex.female, 30)!.ul, 45);
    expect(table.lookup('magnesium_mg', Sex.male, 25)!.target, 400);
    expect(table.lookup('magnesium_mg', Sex.male, 31)!.target, 420);
    expect(table.lookup('magnesium_mg', Sex.female, 40)!.target, 320);
    expect(table.lookup('vitamin_d_mcg', Sex.female, 75)!.target, 20);
    expect(table.lookup('calcium_mg', Sex.female, 55)!.target, 1200);
    expect(table.lookup('vitamin_b6_mg', Sex.male, 55)!.target, 1.7);
  });

  test('UL scopes', () {
    expect(table.lookup('magnesium_mg', Sex.male, 30)!.ulAppliesToFood, isFalse);
    expect(table.lookup('iron_mg', Sex.male, 30)!.ulAppliesToFood, isTrue);
    expect(table.lookup('vitamin_a_mcg_rae', Sex.male, 30)!.ulAppliesToFood, isFalse);
    final na = table.lookup('sodium_mg', Sex.male, 30)!;
    expect(na.kind, DriKind.cdrr);
    expect(na.target, 2300);
    expect(na.adequate, 1500);
  });

  test('every codex nutrient has a DRI', () {
    for (final n in NutrientCatalog.codex) {
      expect(table.lookup(n.key, Sex.female, 30), isNotNull, reason: n.key);
    }
  });

  test('age bands and age calculation', () {
    expect(DriTable.ageBandIndex(19), 0);
    expect(DriTable.ageBandIndex(31), 1);
    expect(DriTable.ageBandIndex(70), 2);
    expect(DriTable.ageBandIndex(71), 3);
    expect(ageOn(DateTime(1990, 6, 15), DateTime(2026, 6, 14)), 35);
    expect(ageOn(DateTime(1990, 6, 15), DateTime(2026, 6, 15)), 36);
  });

  test('unit conversions', () {
    expect(convertToCatalogUnit('vitamin_d_mcg', 400, 'iu').value, 10);
    expect(convertToCatalogUnit('sodium_mg', 1.2, 'g').value, closeTo(1200, 1e-9));
    expect(convertToCatalogUnit('selenium_mcg', 0.055, 'mg').value, closeTo(55, 1e-9));
    expect(convertToCatalogUnit('protein_g', 500, 'mg').value, closeTo(0.5, 1e-9));
    expect(convertToCatalogUnit('energy_kcal', 418.4, 'kj').value, closeTo(100, 1e-9));
    expect(convertToCatalogUnit('iron_mg', 5, 'iu').value, isNull);
    expect(parseQuantity('12,5 mg')!.value, 12.5);
    expect(parseQuantity('n/a'), isNull);
    expect(parseQuantity('trace')!.value, 0);
  });
}

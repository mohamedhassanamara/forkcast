import 'package:forkcast/domain/capture/aliases.dart';
import 'package:forkcast/domain/capture/capture_prompt.dart';
import 'package:forkcast/domain/capture/parser.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/nutrients/units.dart';

/// Template the user copies (to fill by hand or hand to an AI with a photo of
/// a nutrition label) and pastes back into the Create food screen.
final String foodJsonTemplate = '''
Fill in this JSON for one food from its nutrition label (or best USDA-style estimate).
Reply with ONLY the JSON. Use null for anything not listed — never guess 0.
"carb_convention" is "excluding_fiber" when the label lists fiber apart from carbohydrate (European labels), else "total".
"basis" is "per_100g" or "per_serving"; for per_serving also give "serving_g".

{"schema":"forkcast.food.v1","name":"","brand":null,"basis":"per_100g","serving_g":null,"carb_convention":"total","nutrients":{${capturePromptNutrientKeys.map((k) => '"$k":null').join(',')}}}
''';

class FoodJson {
  const FoodJson({required this.name, required this.brand, required this.perServing, required this.servingG, required this.nutrients, required this.warnings});

  final String? name;
  final String? brand;

  /// True when [nutrients] are per serving of [servingG] grams.
  final bool perServing;
  final double? servingG;

  /// Catalog key → value in the catalog unit, on the stated basis.
  /// Explicit nulls are left out: unknown stays unknown.
  final Map<String, double> nutrients;
  final List<String> warnings;
}

class FoodJsonException implements Exception {
  const FoodJsonException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Parse a pasted food JSON. Tolerates fences, prose, smart quotes, trailing
/// commas, nutrient-key aliases, units inside values, and a capture-style
/// `{"items":[…]}` wrapper (first item is used).
FoodJson parseFoodJson(String input) {
  var root = decodeLenient(input);
  if (root is List) root = root.whereType<Map<dynamic, dynamic>>().firstOrNull;
  if (root is! Map) throw const FoodJsonException('No JSON object found. Paste the filled-in template.');
  var m = {for (final e in root.entries) e.key.toString().toLowerCase(): e.value};
  final items = m['items'] ?? m['foods'];
  if (items is List && items.isNotEmpty && items.first is Map) {
    m = {for (final e in (items.first as Map).entries) e.key.toString().toLowerCase(): e.value};
  }

  String? str(Object? v) {
    final s = v?.toString().trim();
    return (s == null || s.isEmpty || s.toLowerCase() == 'null') ? null : s;
  }

  final warnings = <String>[];
  final basis = (str(m['basis']) ?? 'per_100g').toLowerCase().replaceAll(RegExp(r'[\s-]'), '_');
  var servingG = parseQuantity(m['serving_g'] ?? m['serving_size_g'] ?? m['serving_size'] ?? m['serving'])?.value;
  if (servingG != null && servingG <= 0) servingG = null;
  final perServing = basis.contains('serving') || basis == 'portion';
  if (perServing && servingG == null) {
    warnings.add('Per-serving values need "serving_g" — enter the serving size before saving.');
  }

  final source = <String, Object?>{};
  final n = m['nutrients'] ?? m['nutrition'];
  if (n is Map) n.forEach((k, v) => source[k.toString()] = v);
  for (final e in m.entries) {
    if (resolveNutrientKey(e.key) != null) source.putIfAbsent(e.key, () => e.value);
  }

  final nutrients = <String, double>{};
  for (final e in source.entries) {
    final r = resolveNutrientKey(e.key);
    if (r == null) continue;
    final q = parseQuantity(e.value);
    if (q == null) continue;
    final conv = convertToCatalogUnit(r.key, q.value, q.unit ?? r.unit ?? _unit(r.key));
    final v = conv.value;
    if (v == null || v.isNaN || v.isInfinite || v < 0) {
      warnings.add('Skipped ${NutrientCatalog.byKey[r.key]!.name}: "${e.value}".');
      continue;
    }
    nutrients[r.key] = v;
  }
  final total = NutrientMath.totalCarbs(
    nutrients,
    separate: carbsExcludeFibre(m['carb_convention'] ?? m['carbs_basis']) || source.keys.any((k) => normalizeKey(k).startsWith('net_carb')),
  );
  if (total.converted) {
    nutrients[NutrientKeys.carbs] = total.nutrients[NutrientKeys.carbs]!;
    warnings.add('Carbohydrate was listed without fiber; Forkcast stores the total.');
  }
  if (nutrients.isEmpty) throw const FoodJsonException('No nutrient values found in the JSON.');
  return FoodJson(name: str(m['name']), brand: str(m['brand']), perServing: perServing, servingG: servingG, nutrients: nutrients, warnings: warnings);
}

String _unit(String key) => switch (NutrientCatalog.byKey[key]!.unit) {
      NutrientUnit.kcal => 'kcal',
      NutrientUnit.g => 'g',
      NutrientUnit.mg => 'mg',
      NutrientUnit.mcg => 'mcg',
    };

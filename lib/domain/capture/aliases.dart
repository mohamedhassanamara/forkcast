import 'package:forkcast/domain/nutrients/catalog.dart';

/// Normalise a raw JSON key: lower case, units in parentheses become a
/// suffix, any non-alphanumeric run becomes `_`.
String normalizeKey(String raw) {
  var s = raw.trim().toLowerCase();
  s = s.replaceAll('µ', 'u').replaceAll('μ', 'u');
  s = s.replaceAllMapped(RegExp(r'\(([^)]*)\)'), (m) => '_${m[1]}');
  s = s.replaceAll(RegExp('[^a-z0-9]+'), '_');
  s = s.replaceAll(RegExp('_+'), '_');
  return s.replaceAll(RegExp(r'^_|_$'), '');
}

/// Unit tokens that may appear as a key suffix (`iron_mg`, `vitamin d (iu)`).
const keyUnitSuffixes = <String, String>{
  'g': 'g',
  'gr': 'g',
  'grams': 'g',
  'mg': 'mg',
  'mcg': 'mcg',
  'ug': 'mcg',
  'microgram': 'mcg',
  'micrograms': 'mcg',
  'iu': 'iu',
  'kcal': 'kcal',
  'cal': 'kcal',
  'kj': 'kj',
  'rae': 'mcg',
  'mcg_rae': 'mcg',
  'ug_rae': 'mcg',
  'mcg_dfe': 'mcg',
  'ug_dfe': 'mcg',
  'dfe': 'mcg',
  'ne': 'mg',
  'mg_ne': 'mg',
  'mg_ate': 'mg',
  'ate': 'mg',
};

/// Base alias (normalised, without unit) → canonical key.
final Map<String, String> nutrientAliases = _buildAliases();

Map<String, String> _buildAliases() {
  final m = <String, String>{};
  void add(String key, List<String> names) {
    m[normalizeKey(key)] = key;
    for (final n in names) {
      m[normalizeKey(n)] = key;
    }
  }

  add(NutrientKeys.energy, ['energy', 'calories', 'calorie', 'kcal', 'cal', 'kcals', 'energy_kcal', 'total_calories', 'kilocalories', 'energy_kj', 'kj', 'kilojoules']);
  add(NutrientKeys.protein, ['protein', 'proteins', 'prot', 'total_protein']);
  add(NutrientKeys.carbs, ['carbs', 'carb', 'carbohydrate', 'carbohydrates', 'total_carbs', 'total_carbohydrate', 'total_carbohydrates', 'carbohydrate_by_difference', 'cho', 'net_carbs']);
  add(NutrientKeys.fiber, ['fiber', 'fibre', 'dietary_fiber', 'dietary_fibre', 'total_fiber', 'fiber_total_dietary']);
  add(NutrientKeys.sugars, ['sugar', 'sugars', 'total_sugar', 'total_sugars', 'sugars_total']);
  add(NutrientKeys.addedSugars, ['added_sugar', 'added_sugars', 'free_sugars']);
  add(NutrientKeys.fat, ['fat', 'fats', 'total_fat', 'lipids', 'total_lipid', 'total_lipid_fat', 'fat_total']);
  add(NutrientKeys.satFat, ['sat_fat', 'saturated_fat', 'saturated', 'saturated_fats', 'satfat', 'fatty_acids_total_saturated', 'saturates']);
  add(NutrientKeys.monoFat, ['mono_fat', 'monounsaturated_fat', 'monounsaturated', 'mufa']);
  add(NutrientKeys.polyFat, ['poly_fat', 'polyunsaturated_fat', 'polyunsaturated', 'pufa']);
  add(NutrientKeys.cholesterol, ['cholesterol', 'chol']);
  add(NutrientKeys.alcohol, ['alcohol', 'ethanol', 'alcohol_ethyl']);
  add(NutrientKeys.water, ['water', 'moisture']);
  add(NutrientKeys.caffeine, ['caffeine']);
  add(NutrientKeys.sodium, ['sodium', 'na', 'sodium_na']);
  add(NutrientKeys.potassium, ['potassium', 'k', 'potassium_k']);
  add(NutrientKeys.calcium, ['calcium', 'ca', 'calcium_ca']);
  add(NutrientKeys.iron, ['iron', 'fe', 'iron_fe']);
  add(NutrientKeys.magnesium, ['magnesium', 'mg_mineral', 'magnesium_mg_mineral', 'magnesium_mg_']);
  add(NutrientKeys.zinc, ['zinc', 'zn', 'zinc_zn']);
  add(NutrientKeys.phosphorus, ['phosphorus', 'phosphorous', 'p', 'phosphorus_p']);
  add(NutrientKeys.selenium, ['selenium', 'se', 'selenium_se']);
  add(NutrientKeys.copper, ['copper', 'cu', 'copper_cu']);
  add(NutrientKeys.manganese, ['manganese', 'mn', 'manganese_mn']);
  add(NutrientKeys.iodine, ['iodine', 'iodine_i']);
  add(NutrientKeys.vitaminA, ['vitamin_a', 'vit_a', 'vita', 'vitamin_a_rae', 'retinol_activity_equivalents', 'vitamin_a_rae_mcg', 'retinol', 'a']);
  add(NutrientKeys.vitaminC, ['vitamin_c', 'vit_c', 'vitc', 'ascorbic_acid', 'vitamin_c_total_ascorbic_acid', 'c']);
  add(NutrientKeys.vitaminD, ['vitamin_d', 'vit_d', 'vitd', 'vitamin_d_d2_d3', 'vitamin_d3', 'cholecalciferol', 'd']);
  add(NutrientKeys.vitaminE, ['vitamin_e', 'vit_e', 'vite', 'alpha_tocopherol', 'vitamin_e_alpha_tocopherol', 'tocopherol', 'e']);
  add(NutrientKeys.vitaminK, ['vitamin_k', 'vit_k', 'vitk', 'phylloquinone', 'vitamin_k_phylloquinone', 'vitamin_k1', 'k_vitamin']);
  add(NutrientKeys.thiamin, ['thiamin', 'thiamine', 'vitamin_b1', 'vit_b1', 'b1']);
  add(NutrientKeys.riboflavin, ['riboflavin', 'vitamin_b2', 'vit_b2', 'b2']);
  add(NutrientKeys.niacin, ['niacin', 'vitamin_b3', 'vit_b3', 'b3', 'nicotinic_acid']);
  add(NutrientKeys.pantothenic, ['pantothenic_acid', 'vitamin_b5', 'vit_b5', 'b5']);
  add(NutrientKeys.b6, ['vitamin_b6', 'vit_b6', 'b6', 'pyridoxine']);
  add(NutrientKeys.folate, ['folate', 'folate_dfe', 'folic_acid', 'vitamin_b9', 'vit_b9', 'b9', 'folate_total']);
  add(NutrientKeys.b12, ['vitamin_b12', 'vit_b12', 'b12', 'cobalamin', 'cyanocobalamin']);
  add(NutrientKeys.choline, ['choline', 'choline_total']);
  return m;
}

/// Result of resolving a raw key.
class ResolvedKey {
  const ResolvedKey(this.key, this.unit);
  final String key;

  /// Unit implied by the key itself (from a suffix), or null.
  final String? unit;
}

/// Resolve a raw key to a catalog key plus an optional unit implied by the
/// key. Returns null when the key is not a nutrient.
ResolvedKey? resolveNutrientKey(String raw) {
  final n = normalizeKey(raw);
  // Canonical keys carry their own unit.
  if (NutrientCatalog.byKey.containsKey(n)) {
    return ResolvedKey(n, _catalogUnitToken(n));
  }
  if (nutrientAliases.containsKey(n)) {
    final key = nutrientAliases[n]!;
    if (n.endsWith('_kj') || n == 'kj' || n == 'kilojoules') {
      return ResolvedKey(key, 'kj');
    }
    // An alias that equals a canonical key with unit.
    return ResolvedKey(key, null);
  }
  // Strip unit suffixes (possibly multi-token like mcg_rae) and retry.
  final parts = n.split('_');
  for (var cut = 1; cut <= 2 && cut < parts.length; cut++) {
    final suffix = parts.sublist(parts.length - cut).join('_');
    final unit = keyUnitSuffixes[suffix];
    if (unit == null) continue;
    final base = parts.sublist(0, parts.length - cut).join('_');
    final key = nutrientAliases[base];
    if (key != null) return ResolvedKey(key, unit);
  }
  return null;
}

String _catalogUnitToken(String key) {
  final u = NutrientCatalog.byKey[key]!.unit;
  return switch (u) {
    NutrientUnit.kcal => 'kcal',
    NutrientUnit.g => 'g',
    NutrientUnit.mg => 'mg',
    NutrientUnit.mcg => 'mcg',
  };
}

/// Whether a declared carbohydrate convention means "without fibre".
bool carbsExcludeFibre(Object? v) {
  final s = v?.toString().toLowerCase() ?? '';
  return s.contains('exclud') || s.contains('separate') || s.contains('without') || s.contains('net') || s.contains('available');
}

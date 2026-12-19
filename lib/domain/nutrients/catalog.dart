/// Canonical nutrient catalog. Keys are the ones used by the capture schema
/// (`forkcast.capture.v1`), the food DB and the DRI table.
library;

enum NutrientUnit {
  kcal('kcal'),
  g('g'),
  mg('mg'),
  mcg('µg');

  const NutrientUnit(this.symbol);
  final String symbol;
}

enum NutrientCategory { energy, macro, mineral, vitamin, other }

/// How a target is interpreted.
enum TargetType {
  /// Reach at least the target.
  minimum,

  /// Stay under the target.
  limit,

  /// Stay inside a band around the target.
  range,

  /// Informational only.
  none,
}

class Nutrient {
  const Nutrient({
    required this.key,
    required this.name,
    required this.shortName,
    required this.unit,
    required this.category,
    required this.order,
    this.targetType = TargetType.minimum,
    this.tracked = true,
  });

  final String key;
  final String name;
  final String shortName;
  final NutrientUnit unit;
  final NutrientCategory category;
  final int order;
  final TargetType targetType;

  /// Whether it participates in the daily nutrient score / codex.
  final bool tracked;

  bool get isMicro =>
      category == NutrientCategory.mineral ||
      category == NutrientCategory.vitamin;
}

abstract final class NutrientKeys {
  static const energy = 'energy_kcal';
  static const protein = 'protein_g';
  static const carbs = 'carbs_g';
  static const fiber = 'fiber_g';
  static const sugars = 'sugars_g';
  static const addedSugars = 'added_sugars_g';
  static const fat = 'fat_g';
  static const satFat = 'sat_fat_g';
  static const monoFat = 'mono_fat_g';
  static const polyFat = 'poly_fat_g';
  static const cholesterol = 'cholesterol_mg';
  static const alcohol = 'alcohol_g';
  static const water = 'water_g';
  static const caffeine = 'caffeine_mg';
  static const sodium = 'sodium_mg';
  static const potassium = 'potassium_mg';
  static const calcium = 'calcium_mg';
  static const iron = 'iron_mg';
  static const magnesium = 'magnesium_mg';
  static const zinc = 'zinc_mg';
  static const phosphorus = 'phosphorus_mg';
  static const selenium = 'selenium_mcg';
  static const copper = 'copper_mg';
  static const manganese = 'manganese_mg';
  static const iodine = 'iodine_mcg';
  static const vitaminA = 'vitamin_a_mcg_rae';
  static const vitaminC = 'vitamin_c_mg';
  static const vitaminD = 'vitamin_d_mcg';
  static const vitaminE = 'vitamin_e_mg';
  static const vitaminK = 'vitamin_k_mcg';
  static const thiamin = 'thiamin_mg';
  static const riboflavin = 'riboflavin_mg';
  static const niacin = 'niacin_mg';
  static const pantothenic = 'pantothenic_acid_mg';
  static const b6 = 'vitamin_b6_mg';
  static const folate = 'folate_mcg_dfe';
  static const b12 = 'vitamin_b12_mcg';
  static const choline = 'choline_mg';
}

abstract final class NutrientCatalog {
  static const List<Nutrient> all = [
    Nutrient(key: NutrientKeys.energy, name: 'Energy', shortName: 'kcal', unit: NutrientUnit.kcal, category: NutrientCategory.energy, order: 0, targetType: TargetType.range, tracked: false),
    Nutrient(key: NutrientKeys.protein, name: 'Protein', shortName: 'Protein', unit: NutrientUnit.g, category: NutrientCategory.macro, order: 1, tracked: false),
    Nutrient(key: NutrientKeys.carbs, name: 'Carbohydrates', shortName: 'Carbs', unit: NutrientUnit.g, category: NutrientCategory.macro, order: 2, targetType: TargetType.none, tracked: false),
    Nutrient(key: NutrientKeys.fiber, name: 'Fiber', shortName: 'Fiber', unit: NutrientUnit.g, category: NutrientCategory.macro, order: 3),
    Nutrient(key: NutrientKeys.sugars, name: 'Sugars', shortName: 'Sugars', unit: NutrientUnit.g, category: NutrientCategory.macro, order: 4, targetType: TargetType.none, tracked: false),
    Nutrient(key: NutrientKeys.addedSugars, name: 'Added sugars', shortName: 'Added sugar', unit: NutrientUnit.g, category: NutrientCategory.macro, order: 5, targetType: TargetType.limit, tracked: false),
    Nutrient(key: NutrientKeys.fat, name: 'Fat', shortName: 'Fat', unit: NutrientUnit.g, category: NutrientCategory.macro, order: 6, targetType: TargetType.range, tracked: false),
    Nutrient(key: NutrientKeys.satFat, name: 'Saturated fat', shortName: 'Sat fat', unit: NutrientUnit.g, category: NutrientCategory.macro, order: 7, targetType: TargetType.limit),
    Nutrient(key: NutrientKeys.monoFat, name: 'Monounsaturated fat', shortName: 'MUFA', unit: NutrientUnit.g, category: NutrientCategory.macro, order: 8, targetType: TargetType.none, tracked: false),
    Nutrient(key: NutrientKeys.polyFat, name: 'Polyunsaturated fat', shortName: 'PUFA', unit: NutrientUnit.g, category: NutrientCategory.macro, order: 9, targetType: TargetType.none, tracked: false),
    Nutrient(key: NutrientKeys.cholesterol, name: 'Cholesterol', shortName: 'Chol.', unit: NutrientUnit.mg, category: NutrientCategory.other, order: 10, targetType: TargetType.none, tracked: false),
    Nutrient(key: NutrientKeys.alcohol, name: 'Alcohol', shortName: 'Alcohol', unit: NutrientUnit.g, category: NutrientCategory.other, order: 11, targetType: TargetType.none, tracked: false),
    Nutrient(key: NutrientKeys.water, name: 'Water', shortName: 'Water', unit: NutrientUnit.g, category: NutrientCategory.other, order: 12, targetType: TargetType.none, tracked: false),
    Nutrient(key: NutrientKeys.caffeine, name: 'Caffeine', shortName: 'Caffeine', unit: NutrientUnit.mg, category: NutrientCategory.other, order: 13, targetType: TargetType.none, tracked: false),
    Nutrient(key: NutrientKeys.sodium, name: 'Sodium', shortName: 'Sodium', unit: NutrientUnit.mg, category: NutrientCategory.mineral, order: 20, targetType: TargetType.limit),
    Nutrient(key: NutrientKeys.potassium, name: 'Potassium', shortName: 'Potassium', unit: NutrientUnit.mg, category: NutrientCategory.mineral, order: 21),
    Nutrient(key: NutrientKeys.calcium, name: 'Calcium', shortName: 'Calcium', unit: NutrientUnit.mg, category: NutrientCategory.mineral, order: 22),
    Nutrient(key: NutrientKeys.iron, name: 'Iron', shortName: 'Iron', unit: NutrientUnit.mg, category: NutrientCategory.mineral, order: 23),
    Nutrient(key: NutrientKeys.magnesium, name: 'Magnesium', shortName: 'Magnesium', unit: NutrientUnit.mg, category: NutrientCategory.mineral, order: 24),
    Nutrient(key: NutrientKeys.zinc, name: 'Zinc', shortName: 'Zinc', unit: NutrientUnit.mg, category: NutrientCategory.mineral, order: 25),
    Nutrient(key: NutrientKeys.phosphorus, name: 'Phosphorus', shortName: 'Phosphorus', unit: NutrientUnit.mg, category: NutrientCategory.mineral, order: 26),
    Nutrient(key: NutrientKeys.selenium, name: 'Selenium', shortName: 'Selenium', unit: NutrientUnit.mcg, category: NutrientCategory.mineral, order: 27),
    Nutrient(key: NutrientKeys.copper, name: 'Copper', shortName: 'Copper', unit: NutrientUnit.mg, category: NutrientCategory.mineral, order: 28),
    Nutrient(key: NutrientKeys.manganese, name: 'Manganese', shortName: 'Manganese', unit: NutrientUnit.mg, category: NutrientCategory.mineral, order: 29),
    Nutrient(key: NutrientKeys.iodine, name: 'Iodine', shortName: 'Iodine', unit: NutrientUnit.mcg, category: NutrientCategory.mineral, order: 30, tracked: false),
    Nutrient(key: NutrientKeys.vitaminA, name: 'Vitamin A (RAE)', shortName: 'Vit A', unit: NutrientUnit.mcg, category: NutrientCategory.vitamin, order: 40),
    Nutrient(key: NutrientKeys.vitaminC, name: 'Vitamin C', shortName: 'Vit C', unit: NutrientUnit.mg, category: NutrientCategory.vitamin, order: 41),
    Nutrient(key: NutrientKeys.vitaminD, name: 'Vitamin D', shortName: 'Vit D', unit: NutrientUnit.mcg, category: NutrientCategory.vitamin, order: 42),
    Nutrient(key: NutrientKeys.vitaminE, name: 'Vitamin E', shortName: 'Vit E', unit: NutrientUnit.mg, category: NutrientCategory.vitamin, order: 43),
    Nutrient(key: NutrientKeys.vitaminK, name: 'Vitamin K', shortName: 'Vit K', unit: NutrientUnit.mcg, category: NutrientCategory.vitamin, order: 44),
    Nutrient(key: NutrientKeys.thiamin, name: 'Thiamin (B1)', shortName: 'B1', unit: NutrientUnit.mg, category: NutrientCategory.vitamin, order: 45),
    Nutrient(key: NutrientKeys.riboflavin, name: 'Riboflavin (B2)', shortName: 'B2', unit: NutrientUnit.mg, category: NutrientCategory.vitamin, order: 46),
    Nutrient(key: NutrientKeys.niacin, name: 'Niacin (B3)', shortName: 'B3', unit: NutrientUnit.mg, category: NutrientCategory.vitamin, order: 47),
    Nutrient(key: NutrientKeys.pantothenic, name: 'Pantothenic acid (B5)', shortName: 'B5', unit: NutrientUnit.mg, category: NutrientCategory.vitamin, order: 48, tracked: false),
    Nutrient(key: NutrientKeys.b6, name: 'Vitamin B6', shortName: 'B6', unit: NutrientUnit.mg, category: NutrientCategory.vitamin, order: 49),
    Nutrient(key: NutrientKeys.folate, name: 'Folate (B9, DFE)', shortName: 'Folate', unit: NutrientUnit.mcg, category: NutrientCategory.vitamin, order: 50),
    Nutrient(key: NutrientKeys.b12, name: 'Vitamin B12', shortName: 'B12', unit: NutrientUnit.mcg, category: NutrientCategory.vitamin, order: 51),
    Nutrient(key: NutrientKeys.choline, name: 'Choline', shortName: 'Choline', unit: NutrientUnit.mg, category: NutrientCategory.vitamin, order: 52, tracked: false),
  ];

  static final Map<String, Nutrient> byKey = {for (final n in all) n.key: n};

  static Nutrient? get(String key) => byKey[key];

  static Iterable<Nutrient> get micros => all.where((n) => n.isMicro);

  /// Nutrients collected in the Nutrient Codex and used by the gap fixer.
  static Iterable<Nutrient> get codex =>
      all.where((n) => n.isMicro && n.tracked && n.targetType == TargetType.minimum);

  static Set<String> get keys => byKey.keys.toSet();
}

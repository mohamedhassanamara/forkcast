import 'package:forkcast/domain/nutrients/nutrient_math.dart';

/// An ingredient: either a food (per-100 g values) or a nested recipe.
class RecipeIngredient {
  const RecipeIngredient.food({required this.grams, required NutrientMap per100})
      : foodPer100 = per100,
        recipe = null;
  const RecipeIngredient.recipe({required this.grams, required RecipeSpec this.recipe}) : foodPer100 = null;

  final double grams;
  final NutrientMap? foodPer100;
  final RecipeSpec? recipe;
}

class RecipeSpec {
  const RecipeSpec({required this.ingredients, this.cookedWeightG, this.servings});

  final List<RecipeIngredient> ingredients;

  /// Total weight after cooking (water loss/gain). Defaults to raw total.
  final double? cookedWeightG;
  final double? servings;

  double get rawWeightG => ingredients.fold(0, (a, i) => a + i.grams);
  double get yieldG => (cookedWeightG != null && cookedWeightG! > 0) ? cookedWeightG! : rawWeightG;
}

abstract final class RecipeMath {
  static const maxDepth = 8;

  /// Total nutrients for the whole recipe.
  static NutrientMap total(RecipeSpec r, {int depth = 0}) {
    if (depth > maxDepth) throw StateError('Recipe nesting is too deep (cycle?)');
    final parts = <NutrientMap>[];
    for (final i in r.ingredients) {
      if (i.foodPer100 != null) {
        parts.add(NutrientMath.scalePer100(i.foodPer100!, i.grams));
      } else if (i.recipe != null) {
        parts.add(NutrientMath.scalePer100(per100(i.recipe!, depth: depth + 1), i.grams));
      }
    }
    return NutrientMath.sum(parts);
  }

  /// Per 100 g of the cooked dish.
  static NutrientMap per100(RecipeSpec r, {int depth = 0}) {
    final y = r.yieldG;
    if (y <= 0) return {};
    return NutrientMath.scale(total(r, depth: depth), 100 / y);
  }

  static NutrientMap perServing(RecipeSpec r) {
    final s = r.servings;
    if (s == null || s <= 0) return total(r);
    return NutrientMath.scale(total(r), 1 / s);
  }

  /// Grams in one serving of the cooked dish.
  static double? servingGrams(RecipeSpec r) {
    final s = r.servings;
    if (s == null || s <= 0) return null;
    return r.yieldG / s;
  }
}

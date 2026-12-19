import 'package:forkcast/domain/nutrients/catalog.dart';

/// Nutrient amounts keyed by catalog key. A `null` value means unknown,
/// which is different from 0.
typedef NutrientMap = Map<String, double?>;

abstract final class NutrientMath {
  /// Scale a per-100 g map to [grams].
  static NutrientMap scalePer100(NutrientMap per100, double grams) => {
        for (final e in per100.entries)
          e.key: e.value == null ? null : e.value! * grams / 100.0,
      };

  static NutrientMap scale(NutrientMap m, double factor) => {
        for (final e in m.entries) e.key: e.value == null ? null : e.value! * factor,
      };

  /// Normalise a portion map to per 100 g.
  static NutrientMap toPer100(NutrientMap portion, double grams) {
    if (grams <= 0) return {for (final k in portion.keys) k: null};
    return scale(portion, 100.0 / grams);
  }

  /// Sum several maps. A key that is unknown in any item stays in the
  /// result with the sum of known parts; use [NutrientTotals] for completeness.
  static NutrientMap sum(Iterable<NutrientMap> maps) {
    final out = <String, double?>{};
    for (final m in maps) {
      for (final e in m.entries) {
        if (e.value == null) {
          out.putIfAbsent(e.key, () => null);
        } else {
          out[e.key] = (out[e.key] ?? 0) + e.value!;
        }
      }
    }
    return out;
  }

  static double atwater(NutrientMap m) =>
      4 * (m[NutrientKeys.protein] ?? 0) +
      4 * (m[NutrientKeys.carbs] ?? 0) +
      9 * (m[NutrientKeys.fat] ?? 0) +
      2 * (m[NutrientKeys.fiber] ?? 0) +
      7 * (m[NutrientKeys.alcohol] ?? 0);

  /// Note: USDA carbohydrate is "by difference" and includes fiber, so the
  /// fiber term is applied as -2 (4 kcal counted in carbs, fiber yields ~2).
  static double atwaterCarbIncludesFiber(NutrientMap m) =>
      4 * (m[NutrientKeys.protein] ?? 0) +
      4 * (m[NutrientKeys.carbs] ?? 0) -
      2 * (m[NutrientKeys.fiber] ?? 0) +
      9 * (m[NutrientKeys.fat] ?? 0) +
      7 * (m[NutrientKeys.alcohol] ?? 0);
}

/// Totals with per-nutrient completeness: for every nutrient, how many of
/// the contributing items had a known value.
class NutrientTotals {
  NutrientTotals(this.totals, this.known, this.itemCount);

  factory NutrientTotals.of(Iterable<NutrientMap> items) {
    final list = items.toList();
    final totals = <String, double>{};
    final known = <String, int>{};
    for (final m in list) {
      for (final e in m.entries) {
        if (e.value != null) {
          totals[e.key] = (totals[e.key] ?? 0) + e.value!;
          known[e.key] = (known[e.key] ?? 0) + 1;
        }
      }
    }
    return NutrientTotals(totals, known, list.length);
  }

  static final empty = NutrientTotals(const {}, const {}, 0);

  final Map<String, double> totals;
  final Map<String, int> known;
  final int itemCount;

  double get(String key) => totals[key] ?? 0;
  int knownCount(String key) => known[key] ?? 0;

  /// 0..1 share of items with a known value for [key].
  double completeness(String key) =>
      itemCount == 0 ? 1 : knownCount(key) / itemCount;

  bool isComplete(String key) => knownCount(key) == itemCount;
}

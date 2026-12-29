import 'dart:math' as math;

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

  // Forkcast stores **total** carbohydrate, fibre included, as USDA does.
  // European labels list carbohydrate without fibre; [totalCarbs] converts
  // those once, on the way in.

  /// Energy from macros: 4/4/9/7, with fibre at 2 kcal/g instead of 4.
  static double atwater(NutrientMap m) =>
      4 * (m[NutrientKeys.protein] ?? 0) +
      4 * (m[NutrientKeys.carbs] ?? 0) -
      2 * _fibreWithin(m) +
      9 * (m[NutrientKeys.fat] ?? 0) +
      7 * (m[NutrientKeys.alcohol] ?? 0);

  static double _fibreWithin(NutrientMap m) => math.min(m[NutrientKeys.fiber] ?? 0, m[NutrientKeys.carbs] ?? 0);

  /// Lowest and highest energy the macros can explain: fibre yields 0 to
  /// 4 kcal/g depending on how fermentable it is and who printed the label.
  static ({double lo, double hi}) energyRange(NutrientMap m) {
    final mid = atwater(m);
    final f = _fibreWithin(m);
    return (lo: mid - 2 * f, hi: mid + 2 * f);
  }

  /// Whether the stated energy fits the macros. True when either is unknown.
  static bool energyPlausible(NutrientMap m, {double tolerance = 0.15, double slack = 15}) {
    final e = m[NutrientKeys.energy];
    if (e == null || (m[NutrientKeys.protein] == null && m[NutrientKeys.carbs] == null && m[NutrientKeys.fat] == null)) return true;
    final r = energyRange(m);
    final off = e < r.lo ? r.lo - e : (e > r.hi ? e - r.hi : 0.0);
    return off <= slack || (e > 0 && off / e <= tolerance);
  }

  /// [m] with carbohydrate as total carbohydrate. Converts when the source
  /// says fibre is listed apart ([separate]), when there is more fibre than
  /// carbohydrate (impossible for a total), or when only the separate reading
  /// explains the stated energy.
  static ({NutrientMap nutrients, bool converted}) totalCarbs(NutrientMap m, {bool separate = false}) {
    final c = m[NutrientKeys.carbs];
    final f = m[NutrientKeys.fiber];
    if (c == null || f == null || f <= 0) return (nutrients: m, converted: false);
    final added = {...m, NutrientKeys.carbs: double.parse((c + f).toStringAsFixed(4))};
    final fits = m[NutrientKeys.energy] != null && !energyPlausible(m, tolerance: .1, slack: 10) && energyPlausible(added, tolerance: .03, slack: 3);
    return separate || f > c || fits ? (nutrients: added, converted: true) : (nutrients: m, converted: false);
  }
}

/// Totals with per-nutrient completeness: for every nutrient, how many of
/// the contributing items had a known value.
class NutrientTotals {
  NutrientTotals(this.totals, this.known, this.itemCount, {this.supplements = const {}});

  /// [supplements] add to the totals but are not foods: they say nothing about
  /// what the foods of the day left out.
  factory NutrientTotals.of(Iterable<NutrientMap> items, {Iterable<NutrientMap> supplements = const []}) {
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
    final pills = <String, double>{};
    for (final m in supplements) {
      for (final e in m.entries) {
        if ((e.value ?? 0) <= 0) continue;
        pills[e.key] = (pills[e.key] ?? 0) + e.value!;
        totals[e.key] = (totals[e.key] ?? 0) + e.value!;
      }
    }
    return NutrientTotals(totals, known, list.length, supplements: pills);
  }

  static final empty = NutrientTotals(const {}, const {}, 0);

  final Map<String, double> totals;
  final Map<String, int> known;
  final int itemCount;

  /// The part of [totals] that came from supplements.
  final Map<String, double> supplements;

  double get(String key) => totals[key] ?? 0;
  int knownCount(String key) => known[key] ?? 0;
  bool fromSupplements(String key) => (supplements[key] ?? 0) > 0;

  /// Whether anything today, food or supplement, gave a value for [key].
  bool isKnown(String key) => knownCount(key) > 0 || fromSupplements(key);

  /// 0..1 share of items with a known value for [key].
  double completeness(String key) =>
      itemCount == 0 ? 1 : knownCount(key) / itemCount;

  bool isComplete(String key) => knownCount(key) == itemCount;
}

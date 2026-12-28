import 'dart:math' as math;

import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';

class GapFood {
  const GapFood({required this.id, required this.name, required this.per100, this.group, this.familiar = false});
  final int id;
  final String name;
  final NutrientMap per100;
  final String? group;

  /// The user has logged this food before.
  final bool familiar;
}

class GapSuggestion {
  const GapSuggestion({required this.foodId, required this.name, required this.grams, required this.amount, required this.kcal});
  final int foodId;
  final String name;
  final double grams;

  /// Nutrient amount the suggested portion adds.
  final double amount;
  final double kcal;
}

class NutrientGap {
  const NutrientGap({required this.key, required this.ratio, required this.missing, required this.suggestions});
  final String key;

  /// Intake / target (0..1).
  final double ratio;
  final double missing;
  final List<GapSuggestion> suggestions;

  String get text {
    final n = NutrientCatalog.byKey[key]!;
    final opts = suggestions
        .map((s) => '${s.grams.round()} g ${s.name.toLowerCase()} (+${_fmt(s.amount)} ${n.unit.symbol})')
        .join(', ');
    return '${n.shortName} ${(ratio * 100).round()}% today. Options: $opts.';
  }

  static String _fmt(double v) => v >= 10 ? v.round().toString() : v.toStringAsFixed(1);
}

abstract final class GapFixer {
  static const eligibleGroups = {'protein', 'carbs', 'fats', 'veg', 'fruit'};

  /// Nutrients under [threshold] of target (today by evening, or the 7-day
  /// average under 70%) with up to 3 foods each, ranked by nutrient density
  /// per 100 kcal with a boost for familiar foods.
  static List<NutrientGap> find({
    required Map<String, double> intake,
    required Map<String, double> targets,
    required List<GapFood> foods,
    double threshold = 0.6,
    Map<String, double> weekAverageRatio = const {},
    int maxGaps = 3,
  }) {
    final gaps = <(String, double)>[];
    for (final n in NutrientCatalog.codex) {
      final t = targets[n.key];
      if (t == null || t <= 0) continue;
      final r = (intake[n.key] ?? 0) / t;
      final weekly = weekAverageRatio[n.key];
      if (r < threshold || (weekly != null && weekly < 0.7)) gaps.add((n.key, r));
    }
    gaps.sort((a, b) => a.$2.compareTo(b.$2));
    final out = <NutrientGap>[];
    for (final (key, ratio) in gaps.take(maxGaps)) {
      final missing = targets[key]! - (intake[key] ?? 0);
      final picks = foodsFor(key, missing: missing, foods: foods);
      if (picks.isNotEmpty) out.add(NutrientGap(key: key, ratio: ratio, missing: missing, suggestions: picks));
    }
    return out;
  }

  /// Foods that close a gap in [key], densest per calorie first, familiar
  /// foods preferred, in portions people really eat.
  static List<GapSuggestion> foodsFor(String key, {required double missing, required List<GapFood> foods, int limit = 3}) {
    final ranked = <(double, GapFood)>[];
    for (final f in foods) {
      if (f.group != null && !eligibleGroups.contains(f.group)) continue;
      final v = f.per100[key];
      final kcal = f.per100[NutrientKeys.energy];
      if (v == null || v <= 0 || kcal == null || kcal < 10) continue;
      final density = v / kcal * 100;
      ranked.add((density * (f.familiar ? 1.6 : 1.0), f));
    }
    ranked.sort((a, b) => b.$1.compareTo(a.$1));
    final picks = <GapSuggestion>[];
    final usedNames = <String>{};
    for (final (_, f) in ranked) {
      if (picks.length >= limit) break;
      final stem = f.name.split(',').first.toLowerCase();
      if (!usedNames.add(stem)) continue;
      final v = f.per100[key]!;
      final kcal100 = f.per100[NutrientKeys.energy]!;
      // Cover ~half the gap, but keep portions realistic (≤ 250 kcal).
      var grams = missing * 0.5 / v * 100;
      grams = math.min(grams, 250 / kcal100 * 100);
      grams = (grams / 5).roundToDouble() * 5;
      grams = grams.clamp(15, 250);
      picks.add(GapSuggestion(foodId: f.id, name: f.name, grams: grams, amount: v * grams / 100, kcal: kcal100 * grams / 100));
    }
    return picks;
  }
}

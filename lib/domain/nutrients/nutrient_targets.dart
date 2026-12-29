import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/dri.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/nutrients/supplements.dart';

/// A personal target for one nutrient.
class NutrientTarget {
  const NutrientTarget({
    required this.key,
    required this.type,
    required this.value,
    this.ul,
    this.ulAppliesToFood = false,
    this.note,
  });

  final String key;
  final TargetType type;
  final double value;
  final double? ul;
  final bool ulAppliesToFood;
  final String? note;

  /// The part of [totals] the upper limit is about. Some limits are for
  /// supplements only, and folate's is given in folic acid, not DFE.
  double intakeForUl(NutrientTotals totals) {
    if (ulAppliesToFood) return totals.get(key);
    final s = totals.supplements[key] ?? 0;
    return key == NutrientKeys.folate ? s / folicAcidToDfe : s;
  }

  bool exceedsUl(NutrientTotals totals) => ul != null && intakeForUl(totals) > ul! * 1.0001;
}

abstract final class NutrientTargets {
  /// Build all micro and limit targets for a person. Macro values come from
  /// the engine ([kcal] drives fiber, saturated fat and added sugar).
  static Map<String, NutrientTarget> build({
    required DriTable dri,
    required Sex sex,
    required int age,
    required double kcal,
  }) {
    final out = <String, NutrientTarget>{};
    for (final n in NutrientCatalog.all) {
      if (n.key == NutrientKeys.fiber) {
        out[n.key] = NutrientTarget(key: n.key, type: TargetType.minimum, value: (14 * kcal / 1000).roundToDouble(), note: '14 g per 1,000 kcal');
        continue;
      }
      if (n.key == NutrientKeys.satFat) {
        out[n.key] = NutrientTarget(key: n.key, type: TargetType.limit, value: (0.10 * kcal / 9).roundToDouble(), note: 'Under 10% of energy');
        continue;
      }
      if (n.key == NutrientKeys.addedSugars) {
        out[n.key] = NutrientTarget(key: n.key, type: TargetType.limit, value: (0.10 * kcal / 4).roundToDouble(), note: 'Under 10% of energy');
        continue;
      }
      final v = dri.lookup(n.key, sex, age);
      if (v == null) continue;
      final note = switch (v.ulScope) {
        UlScope.supplemental => 'The upper limit applies to supplements only; food amounts are not limited.',
        UlScope.preformed => 'The upper limit applies to preformed vitamin A (retinol) only, not carotenoids from plants.',
        UlScope.total => null,
      };
      out[n.key] = NutrientTarget(
        key: n.key,
        type: v.kind == DriKind.cdrr ? TargetType.limit : TargetType.minimum,
        value: v.target,
        ul: v.ul,
        ulAppliesToFood: v.ulAppliesToFood,
        note: v.kind == DriKind.cdrr ? 'Chronic disease risk reduction limit (CDRR)' : note,
      );
    }
    return out;
  }
}

class NutrientScore {
  const NutrientScore({required this.score, required this.completeness, required this.ratios, required this.flags});

  /// 0..100.
  final double score;

  /// 0..1 average data completeness of scored nutrients.
  final double completeness;

  /// intake / target per scored nutrient (known values only).
  final Map<String, double> ratios;

  /// Limit or UL exceeded messages keyed by nutrient.
  final Map<String, String> flags;
}

abstract final class NutrientScorer {
  /// Average of min(intake/target, 1) over tracked minimum nutrients, each
  /// weighted by data completeness (0.5 + 0.5 × completeness), minus 5 per
  /// exceeded limit and 10 per exceeded UL.
  static NutrientScore score(NutrientTotals totals, Map<String, NutrientTarget> targets) {
    var wSum = 0.0;
    var sSum = 0.0;
    var cSum = 0.0;
    var n = 0;
    final ratios = <String, double>{};
    final flags = <String, String>{};
    for (final nut in NutrientCatalog.all.where((x) => x.tracked)) {
      final t = targets[nut.key];
      if (t == null || t.value <= 0) continue;
      final intake = totals.get(nut.key);
      final comp = totals.completeness(nut.key);
      if (t.type == TargetType.minimum) {
        final r = intake / t.value;
        ratios[nut.key] = r;
        final w = 0.5 + 0.5 * comp;
        wSum += w;
        sSum += w * (r > 1 ? 1 : r);
        cSum += comp;
        n++;
      } else if (t.type == TargetType.limit && intake > t.value) {
        flags[nut.key] = '${nut.name} above limit';
      }
      if (t.exceedsUl(totals)) {
        flags[nut.key] = '${nut.name} above the upper limit';
      }
    }
    var score = wSum == 0 ? 0.0 : sSum / wSum * 100;
    for (final f in flags.entries) {
      score -= f.value.contains('upper') ? 10 : 5;
    }
    return NutrientScore(
      score: score.clamp(0, 100),
      completeness: n == 0 || totals.itemCount == 0 ? 0 : cSum / n,
      ratios: ratios,
      flags: flags,
    );
  }
}

import 'package:forkcast/domain/capture/food_json.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/nutrients/units.dart';

/// 1 µg of folic acid (the form in tablets) counts as 1.7 µg DFE.
const double folicAcidToDfe = 1.7;

/// A unit a label may use, and how many catalog units it is worth.
class SupplementUnit {
  const SupplementUnit(this.label, this.factor);
  final String label;
  final double factor;
}

abstract final class SupplementFacts {
  /// What a supplement can hold in Forkcast: vitamins and minerals. Sodium is
  /// a limit, not something to top up.
  static final List<Nutrient> nutrients = [
    for (final n in NutrientCatalog.micros)
      if (n.targetType == TargetType.minimum) n,
  ];

  /// Units offered for [key], the usual one on labels first.
  static List<SupplementUnit> units(String key) {
    final own = SupplementUnit(NutrientCatalog.byKey[key]!.unit.symbol, 1);
    return switch (key) {
      NutrientKeys.vitaminD => [own, const SupplementUnit('IU', 1 / vitaminDIuPerMcg)],
      NutrientKeys.vitaminA => [own, const SupplementUnit('IU', vitaminAMcgRaePerIu)],
      NutrientKeys.vitaminE => [own, const SupplementUnit('IU', vitaminEMgPerIu)],
      NutrientKeys.folate => const [SupplementUnit('µg folic acid', folicAcidToDfe), SupplementUnit('µg DFE', 1)],
      _ => [own],
    };
  }

  /// Copied to an AI chat together with a photo of the label.
  static final String jsonTemplate = '''
Fill in this JSON from the label of this supplement. Amounts are for ONE dose as the label describes it.
Reply with ONLY the JSON. Use null for anything the label does not list — never guess.
Folate is in µg DFE: multiply folic acid by 1.7. Vitamin D: 40 IU = 1 µg.

{"name":"","basis":"per_dose","nutrients":{${nutrients.map((n) => '"${n.key}":null').join(',')}}}
''';

  /// Reads the answer; keeps only what a supplement can hold.
  static ({String? name, NutrientMap nutrients}) parse(String text) {
    final f = parseFoodJson(text);
    final keys = {for (final n in nutrients) n.key};
    final found = {
      for (final e in f.nutrients.entries)
        if (keys.contains(e.key) && e.value > 0) e.key: e.value,
    };
    if (found.isEmpty) throw const FoodJsonException('No vitamins or minerals found in the answer.');
    return (name: f.name, nutrients: found);
  }
}

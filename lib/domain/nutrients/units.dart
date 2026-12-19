import 'package:forkcast/domain/nutrients/catalog.dart';

/// Vitamin D: 1 mcg = 40 IU.
const double vitaminDIuPerMcg = 40;

/// Vitamin A: 1 IU retinol = 0.3 mcg RAE. For beta-carotene from food the
/// factor is lower (0.05), so IU → RAE is ambiguous and always flagged.
const double vitaminAMcgRaePerIu = 0.3;

/// Vitamin E: 1 IU natural (d-alpha) = 0.67 mg; synthetic (dl) = 0.45 mg.
/// Ambiguous, the natural factor is used and the value is flagged.
const double vitaminEMgPerIu = 0.67;

const double kjPerKcal = 4.184;

class ConversionResult {
  const ConversionResult(this.value, {this.ambiguous = false, this.note});
  final double? value;
  final bool ambiguous;
  final String? note;
}

/// Convert [value] in [fromUnit] (g/mg/mcg/iu/kcal/kj) to the catalog unit
/// for [key]. Returns a null value if the conversion is impossible.
ConversionResult convertToCatalogUnit(String key, double value, String fromUnit) {
  final nutrient = NutrientCatalog.byKey[key];
  if (nutrient == null) return const ConversionResult(null);
  final to = nutrient.unit;
  final from = fromUnit.toLowerCase();

  if (to == NutrientUnit.kcal) {
    if (from == 'kcal' || from == 'cal') return ConversionResult(value);
    if (from == 'kj') return ConversionResult(value / kjPerKcal, note: 'converted from kJ');
    return const ConversionResult(null, note: 'energy must be kcal or kJ');
  }

  if (from == 'iu') {
    switch (key) {
      case NutrientKeys.vitaminD:
        return ConversionResult(value / vitaminDIuPerMcg, note: 'converted from IU (1 µg = 40 IU)');
      case NutrientKeys.vitaminA:
        return ConversionResult(value * vitaminAMcgRaePerIu, ambiguous: true, note: 'vitamin A IU → µg RAE is ambiguous (assumed retinol, 0.3 µg/IU)');
      case NutrientKeys.vitaminE:
        return ConversionResult(value * vitaminEMgPerIu, ambiguous: true, note: 'vitamin E IU → mg is ambiguous (assumed natural form, 0.67 mg/IU)');
      default:
        return const ConversionResult(null, note: 'IU is not valid for this nutrient');
    }
  }

  final fromMg = _massToMg(from);
  if (fromMg == null) return const ConversionResult(null, note: 'unknown unit');
  final toMg = switch (to) {
    NutrientUnit.g => 1000.0,
    NutrientUnit.mg => 1.0,
    NutrientUnit.mcg => 0.001,
    NutrientUnit.kcal => 1.0,
  };
  final converted = value * fromMg / toMg;
  final same = (fromMg - toMg).abs() < 1e-12;
  return ConversionResult(converted, note: same ? null : 'converted from $fromUnit');
}

double? _massToMg(String unit) => switch (unit) {
      'g' || 'gr' || 'gram' || 'grams' => 1000,
      'mg' || 'milligram' || 'milligrams' => 1,
      'mcg' || 'ug' || 'µg' || 'μg' || 'microgram' || 'micrograms' => 0.001,
      'kg' => 1000000,
      _ => null,
    };

/// A number with an optional unit parsed from loose text such as
/// `"12 mg"`, `"0,5g"`, `"~400 IU"`, `"<1"`.
class ParsedQuantity {
  const ParsedQuantity(this.value, this.unit);
  final double value;
  final String? unit;
}

final _numUnit = RegExp(
  r'^[~≈<>≤≥+\s]*(-?\d+(?:[.,]\d+)?)(?:\s*[-–]\s*(\d+(?:[.,]\d+)?))?\s*([a-zA-Zµμ]+)?',
);

ParsedQuantity? parseQuantity(Object? raw) {
  if (raw == null) return null;
  if (raw is num) {
    if (raw.isNaN || raw.isInfinite) return null;
    return ParsedQuantity(raw.toDouble(), null);
  }
  if (raw is! String) return null;
  var s = raw.trim().toLowerCase();
  if (s.isEmpty) return null;
  const nullish = {'n/a', 'na', 'nan', 'unknown', '-', '--', '—', '?', 'null', 'none', 'not available', 'unk', 'tbd', 'n.a.', 'trace?'};
  if (nullish.contains(s)) return null;
  if (s == 'trace' || s == 'tr') return const ParsedQuantity(0, null);
  s = s.replaceAll('approximately', '').replaceAll('approx.', '').replaceAll('approx', '').replaceAll('about', '').replaceAll('ca.', '').trim();
  final m = _numUnit.firstMatch(s);
  if (m == null) return null;
  var v = double.tryParse(m[1]!.replaceAll(',', '.'));
  if (v == null) return null;
  if (m[2] != null) {
    // Range "10-12 mg" → midpoint.
    final hi = double.tryParse(m[2]!.replaceAll(',', '.'));
    if (hi != null) v = (v + hi) / 2;
  }
  var unit = m[3];
  if (unit != null) {
    unit = unit.replaceAll('μ', 'µ');
    if (unit == 'µg') unit = 'mcg';
    if (unit == 'kcals' || unit == 'calories' || unit == 'cal' || unit == 'kilocalories') unit = 'kcal';
    if (unit == 'grams' || unit == 'gr') unit = 'g';
  }
  return ParsedQuantity(v, unit);
}

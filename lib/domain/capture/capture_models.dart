import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';

enum CaptureBasis { portion, per100g }

enum IssueLevel { info, warning, error }

enum IssueCode {
  invalidJson,
  unknownSchema,
  noItems,
  missingName,
  missingGrams,
  atwaterMismatch,
  implausibleValue,
  negativeValue,
  aboveRda,
  lowConfidence,
  ambiguousUnit,
  unitConverted,
  unknownNutrientKey,
  missingEnergy,
  invalidDate,
  volumeAssumed,
}

class CaptureIssue {
  const CaptureIssue(
    this.code,
    this.message, {
    this.level = IssueLevel.warning,
    this.captureIndex,
    this.itemIndex,
    this.nutrientKey,
  });

  final IssueCode code;
  final String message;
  final IssueLevel level;
  final int? captureIndex;
  final int? itemIndex;
  final String? nutrientKey;

  @override
  String toString() => '${code.name}: $message';
}

/// One food item parsed from AI output. Nutrients are already converted to
/// catalog units. Unknown nutrients are null, never 0.
class CaptureItem {
  const CaptureItem({
    required this.name,
    required this.basis,
    required this.rawNutrients,
    this.quantity,
    this.unit,
    this.grams,
    this.householdMeasure,
    this.confidence,
    this.assumptions,
    this.saveAsFood = false,
    this.brand,
    this.portions = const [],
    this.issues = const [],
  });

  final String name;
  final double? quantity;
  final String? unit;

  /// Gram weight of the eaten portion, null if it could not be determined.
  final double? grams;
  final String? householdMeasure;
  final CaptureBasis basis;
  final double? confidence;
  final String? assumptions;
  final bool saveAsFood;
  final String? brand;
  final List<({String label, double grams})> portions;

  /// Values as provided (per portion or per 100 g depending on [basis]).
  final NutrientMap rawNutrients;
  final List<CaptureIssue> issues;

  bool get needsGrams => grams == null || grams! <= 0;

  /// Nutrients for an eaten amount of [eatenGrams].
  NutrientMap portionFor(double eatenGrams) {
    if (basis == CaptureBasis.per100g) {
      return NutrientMath.scalePer100(rawNutrients, eatenGrams);
    }
    final g = grams;
    if (g == null || g <= 0) return Map.of(rawNutrients);
    return NutrientMath.scale(rawNutrients, eatenGrams / g);
  }

  /// Nutrients for the stated portion.
  NutrientMap get portionNutrients =>
      basis == CaptureBasis.portion ? rawNutrients : portionFor(grams ?? 100);

  /// Per-100 g values, or null when grams are unknown for a portion basis.
  NutrientMap? per100({double? overrideGrams}) {
    if (basis == CaptureBasis.per100g) return rawNutrients;
    final g = overrideGrams ?? grams;
    if (g == null || g <= 0) return null;
    return NutrientMath.toPer100(rawNutrients, g);
  }
}

class ParsedCapture {
  const ParsedCapture({
    required this.items,
    this.meal,
    this.eatenAt,
    this.notes,
    this.tempo = false,
  });

  /// The reply answers the Tempo prompt: its foods are kept for a day only.
  final bool tempo;
  final MealSlot? meal;
  final DateTime? eatenAt;
  final String? notes;
  final List<CaptureItem> items;
}

class CaptureResult {
  const CaptureResult({
    this.captures = const [],
    this.foods = const [],
    this.issues = const [],
  });

  factory CaptureResult.error(IssueCode code, String message) => CaptureResult(
        issues: [CaptureIssue(code, message, level: IssueLevel.error)],
      );

  final List<ParsedCapture> captures;

  /// Foods from `forkcast.foods.v1` payloads (define only, no logging).
  final List<CaptureItem> foods;
  final List<CaptureIssue> issues;

  List<CaptureIssue> get errors =>
      issues.where((i) => i.level == IssueLevel.error).toList();
  List<CaptureIssue> get warnings =>
      issues.where((i) => i.level == IssueLevel.warning).toList();

  bool get hasErrors => errors.isNotEmpty;
  bool get isEmpty => captures.every((c) => c.items.isEmpty) && foods.isEmpty;
  bool get ok => !hasErrors && !isEmpty;
  bool get tempo => captures.any((c) => c.tempo);

  int get itemCount =>
      captures.fold(0, (a, c) => a + c.items.length) + foods.length;

  /// Every item issue plus top-level issues.
  List<CaptureIssue> get allIssues => [
        ...issues,
        for (final c in captures)
          for (final i in c.items) ...i.issues,
        for (final f in foods) ...f.issues,
      ];
}

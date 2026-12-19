import 'dart:convert';
import 'dart:math' as math;

import 'package:forkcast/domain/capture/aliases.dart';
import 'package:forkcast/domain/capture/capture_models.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/nutrients/units.dart';

const captureSchemaV1 = 'forkcast.capture.v1';
const foodsSchemaV1 = 'forkcast.foods.v1';

/// Reference intakes used for the "> 5× RDA in one item" sanity check when
/// no personal targets are supplied (the higher adult value of either sex).
const Map<String, double> defaultReferenceIntakes = {
  NutrientKeys.calcium: 1000,
  NutrientKeys.iron: 18,
  NutrientKeys.magnesium: 420,
  NutrientKeys.zinc: 11,
  NutrientKeys.potassium: 3400,
  NutrientKeys.sodium: 2300,
  NutrientKeys.phosphorus: 700,
  NutrientKeys.selenium: 55,
  NutrientKeys.copper: 0.9,
  NutrientKeys.manganese: 2.3,
  NutrientKeys.vitaminA: 900,
  NutrientKeys.vitaminC: 90,
  NutrientKeys.vitaminD: 20,
  NutrientKeys.vitaminE: 15,
  NutrientKeys.vitaminK: 120,
  NutrientKeys.thiamin: 1.2,
  NutrientKeys.riboflavin: 1.3,
  NutrientKeys.niacin: 16,
  NutrientKeys.b6: 1.7,
  NutrientKeys.folate: 400,
  NutrientKeys.b12: 2.4,
};

/// Quick check used for clipboard detection.
bool looksLikeCapture(String? text) {
  if (text == null || text.length < 10) return false;
  final t = text.toLowerCase();
  if (t.contains('forkcast.capture') || t.contains('forkcast.foods')) return true;
  return t.contains('"items"') && (t.contains('nutrients') || t.contains('kcal') || t.contains('calories'));
}

/// Tolerant parser for AI-produced capture JSON. Never throws.
class CaptureParser {
  const CaptureParser({this.referenceIntakes = defaultReferenceIntakes});

  final Map<String, double> referenceIntakes;

  CaptureResult parse(String input) {
    try {
      return _parse(input);
    } on Object catch (e) {
      return CaptureResult.error(IssueCode.invalidJson, 'Could not read the capture: $e');
    }
  }

  CaptureResult _parse(String input) {
    final decoded = decodeLenient(input);
    if (decoded == null) {
      return CaptureResult.error(
        IssueCode.invalidJson,
        'No valid JSON found. Make sure you copied the whole reply from the AI.',
      );
    }

    final captures = <ParsedCapture>[];
    final foods = <CaptureItem>[];
    final issues = <CaptureIssue>[];

    void handle(Object? node) {
      if (node is List) {
        // A bare list of items (objects with nutrients but no "items").
        if (node.isNotEmpty && node.every((e) => e is Map && !e.containsKey('items') && !e.containsKey('foods') && _looksLikeItem(e))) {
          captures.add(_parseCapture({'items': node}, captures.length, issues));
          return;
        }
        for (final e in node) {
          handle(e);
        }
        return;
      }
      if (node is! Map) {
        issues.add(const CaptureIssue(IssueCode.unknownSchema, 'Unexpected JSON value; expected an object.', level: IssueLevel.error));
        return;
      }
      final map = _lowerKeys(node);
      final schema = (map['schema'] as Object?)?.toString().toLowerCase();
      if (map['meals'] is List) {
        handle(map['meals']);
        return;
      }
      if (schema == foodsSchemaV1 || (map['foods'] is List && map['items'] == null)) {
        final list = map['foods'] as List? ?? const [];
        for (var i = 0; i < list.length; i++) {
          final f = list[i];
          if (f is Map) {
            final item = _parseItem(_lowerKeys(f), -1, i, defaultBasis: CaptureBasis.per100g, isFood: true);
            if (item != null) foods.add(item);
          }
        }
        if (list.isEmpty) {
          issues.add(const CaptureIssue(IssueCode.noItems, 'The foods list is empty.', level: IssueLevel.error));
        }
        return;
      }
      if (map['items'] is List) {
        if (schema != null && schema != captureSchemaV1) {
          issues.add(CaptureIssue(IssueCode.unknownSchema, 'Unknown schema "$schema"; reading it as $captureSchemaV1.', level: IssueLevel.info));
        }
        captures.add(_parseCapture(map, captures.length, issues));
        return;
      }
      if (_looksLikeItem(map)) {
        captures.add(_parseCapture({'items': [node]}, captures.length, issues));
        return;
      }
      issues.add(const CaptureIssue(IssueCode.unknownSchema, 'This JSON is not a Forkcast capture (no "items" or "foods").', level: IssueLevel.error));
    }

    handle(decoded);

    final result = CaptureResult(captures: captures, foods: foods, issues: issues);
    if (!result.hasErrors && result.isEmpty) {
      return CaptureResult(
        captures: captures,
        foods: foods,
        issues: [...issues, const CaptureIssue(IssueCode.noItems, 'No food items were found in the capture.', level: IssueLevel.error)],
      );
    }
    return result;
  }

  bool _looksLikeItem(Map<dynamic, dynamic> m) {
    final keys = m.keys.map((k) => k.toString().toLowerCase()).toSet();
    return (keys.contains('name') || keys.contains('food')) &&
        (keys.contains('nutrients') || keys.any((k) => resolveNutrientKey(k) != null));
  }

  ParsedCapture _parseCapture(Map<String, Object?> map, int ci, List<CaptureIssue> issues) {
    final rawItems = map['items'] as List? ?? const [];
    final items = <CaptureItem>[];
    for (var i = 0; i < rawItems.length; i++) {
      final r = rawItems[i];
      if (r is! Map) continue;
      final item = _parseItem(_lowerKeys(r), ci, i, defaultBasis: CaptureBasis.portion);
      if (item != null) items.add(item);
    }
    if (items.isEmpty) {
      issues.add(CaptureIssue(IssueCode.noItems, 'Capture ${ci + 1} has no items.', level: IssueLevel.error, captureIndex: ci));
    }
    DateTime? eatenAt;
    final rawDate = map['eaten_at'] ?? map['time'] ?? map['timestamp'] ?? map['date'];
    if (rawDate is String && rawDate.trim().isNotEmpty && !rawDate.contains('<')) {
      eatenAt = DateTime.tryParse(rawDate.trim())?.toLocal();
      if (eatenAt == null) {
        issues.add(CaptureIssue(IssueCode.invalidDate, 'Could not read the time "$rawDate"; using now.', level: IssueLevel.info, captureIndex: ci));
      }
    }
    return ParsedCapture(
      meal: MealSlot.tryParse((map['meal'] ?? map['meal_type'] ?? map['slot'])?.toString()),
      eatenAt: eatenAt,
      notes: _str(map['notes']),
      items: items,
    );
  }

  CaptureItem? _parseItem(
    Map<String, Object?> m,
    int ci,
    int ii, {
    required CaptureBasis defaultBasis,
    bool isFood = false,
  }) {
    final issues = <CaptureIssue>[];
    CaptureIssue issue(IssueCode code, String msg, {IssueLevel level = IssueLevel.warning, String? key}) =>
        CaptureIssue(code, msg, level: level, captureIndex: ci, itemIndex: ii, nutrientKey: key);

    var name = _str(m['name']) ?? _str(m['food']) ?? _str(m['item']) ?? _str(m['description']);
    if (name == null || name.isEmpty) {
      name = 'Item ${ii + 1}';
      issues.add(issue(IssueCode.missingName, 'Item ${ii + 1} has no name.', level: IssueLevel.info));
    }

    final basisRaw = _str(m['basis'])?.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
    final basis = switch (basisRaw) {
      'per100g' || '100g' || 'per100' || 'per100ml' => CaptureBasis.per100g,
      'portion' || 'serving' || 'perportion' || 'perserving' => CaptureBasis.portion,
      _ => defaultBasis,
    };

    // Quantity / unit / grams.
    final qty = parseQuantity(m['quantity'] ?? m['amount'] ?? m['qty']);
    var unit = _str(m['unit'])?.toLowerCase() ?? qty?.unit;
    if (unit == 'grams' || unit == 'gram' || unit == 'gr') unit = 'g';
    if (unit == 'milliliter' || unit == 'millilitre' || unit == 'milliliters') unit = 'ml';
    final household = _str(m['household_measure'] ?? m['measure'] ?? m['portion']);
    double? grams = parseQuantity(m['grams'] ?? m['weight_g'] ?? m['weight'] ?? m['serving_g'] ?? m['serving_size_g'])?.value;
    if (grams == null && qty != null) {
      if (unit == 'g') {
        grams = qty.value;
      } else if (unit == 'kg') {
        grams = qty.value * 1000;
      } else if (unit == 'ml') {
        grams = qty.value;
        issues.add(issue(IssueCode.volumeAssumed, 'Assumed 1 ml = 1 g for "$name".', level: IssueLevel.info));
      } else if (unit == 'oz') {
        grams = qty.value * 28.3495;
      }
    }
    if (grams == null && household != null) {
      final gm = RegExp(r'(\d+(?:[.,]\d+)?)\s*(g|grams|ml)\b').firstMatch(household.toLowerCase());
      if (gm != null) grams = double.tryParse(gm[1]!.replaceAll(',', '.'));
    }
    if (isFood && grams == null && basis == CaptureBasis.per100g) grams = 100;
    if (grams != null && grams <= 0) grams = null;
    if (grams == null) {
      issues.add(issue(IssueCode.missingGrams, 'Grams unknown for "$name" — please enter the weight.'));
    }

    // Nutrients: from a nested object, or from top-level nutrient-like keys.
    final nutrientSource = <String, Object?>{};
    final nested = m['nutrients'] ?? m['nutrition'] ?? m['macros'];
    if (nested is Map) {
      nested.forEach((k, v) => nutrientSource[k.toString()] = v);
    }
    final micros = m['micros'] ?? m['micronutrients'] ?? m['vitamins'] ?? m['minerals'];
    if (micros is Map) {
      micros.forEach((k, v) => nutrientSource[k.toString()] = v);
    }
    for (final e in m.entries) {
      if (_reservedItemKeys.contains(e.key)) continue;
      if (resolveNutrientKey(e.key) != null) nutrientSource.putIfAbsent(e.key, () => e.value);
    }

    final nutrients = <String, double?>{};
    for (final e in nutrientSource.entries) {
      final resolved = resolveNutrientKey(e.key);
      if (resolved == null) {
        if (e.value is num || e.value is String) {
          issues.add(issue(IssueCode.unknownNutrientKey, 'Ignored unknown nutrient "${e.key}".', level: IssueLevel.info));
        }
        continue;
      }
      final key = resolved.key;
      final pq = parseQuantity(e.value);
      if (pq == null) {
        // Explicit unknown: keep as null unless a known value already exists.
        nutrients.putIfAbsent(key, () => null);
        continue;
      }
      final fromUnit = pq.unit ?? resolved.unit ?? _catalogUnitToken(key);
      final conv = convertToCatalogUnit(key, pq.value, fromUnit);
      if (conv.value == null) {
        issues.add(issue(IssueCode.ambiguousUnit, 'Could not convert ${e.key} = ${e.value}${conv.note == null ? '' : ' (${conv.note})'}; left unknown.', key: key));
        nutrients.putIfAbsent(key, () => null);
        continue;
      }
      var v = conv.value!;
      if (conv.ambiguous) {
        issues.add(issue(IssueCode.ambiguousUnit, '${NutrientCatalog.byKey[key]!.name}: ${conv.note}.', key: key));
      } else if (conv.note != null && pq.unit != null && pq.unit != _catalogUnitToken(key)) {
        issues.add(issue(IssueCode.unitConverted, '${NutrientCatalog.byKey[key]!.name} ${conv.note}.', level: IssueLevel.info, key: key));
      }
      if (v < 0) {
        issues.add(issue(IssueCode.negativeValue, '${NutrientCatalog.byKey[key]!.name} was negative; set to unknown.', key: key));
        nutrients[key] = null;
        continue;
      }
      if (v.isNaN || v.isInfinite) {
        nutrients[key] = null;
        continue;
      }
      // Round away float noise.
      v = double.parse(v.toStringAsFixed(4));
      nutrients[key] = v;
    }

    if (nutrients[NutrientKeys.energy] == null) {
      final p = nutrients[NutrientKeys.protein];
      final c = nutrients[NutrientKeys.carbs];
      final f = nutrients[NutrientKeys.fat];
      if (p != null && c != null && f != null) {
        nutrients[NutrientKeys.energy] = NutrientMath.atwater(nutrients).roundToDouble();
        issues.add(issue(IssueCode.missingEnergy, 'Energy missing for "$name"; estimated from macros.', key: NutrientKeys.energy));
      } else {
        issues.add(issue(IssueCode.missingEnergy, 'Energy missing for "$name".', key: NutrientKeys.energy));
      }
    }

    final confidence = parseQuantity(m['confidence'])?.value;
    final conf = confidence == null ? null : (confidence > 1 ? confidence / 100 : confidence).clamp(0.0, 1.0);
    if (conf != null && conf < 0.5) {
      issues.add(issue(IssueCode.lowConfidence, 'Low confidence (${(conf * 100).round()}%) for "$name" — double-check the portion.'));
    }

    _validate(name, nutrients, basis, grams, issue, issues);

    final portions = <({String label, double grams})>[];
    final rawPortions = m['portions'];
    if (rawPortions is List) {
      for (final p in rawPortions) {
        if (p is Map) {
          final label = _str(p['label'] ?? p['name']);
          final g = parseQuantity(p['grams'] ?? p['g'])?.value;
          if (label != null && g != null && g > 0) portions.add((label: label, grams: g));
        }
      }
    }

    return CaptureItem(
      name: name,
      quantity: qty?.value,
      unit: unit,
      grams: grams,
      householdMeasure: household,
      basis: basis,
      confidence: conf,
      assumptions: _str(m['assumptions'] ?? m['assumption']),
      saveAsFood: isFood || _bool(m['save_as_food']),
      brand: _str(m['brand']),
      portions: portions,
      rawNutrients: nutrients,
      issues: issues,
    );
  }

  void _validate(
    String name,
    NutrientMap n,
    CaptureBasis basis,
    double? grams,
    CaptureIssue Function(IssueCode, String, {IssueLevel level, String? key}) issue,
    List<CaptureIssue> issues,
  ) {
    // Atwater: accept either carb convention (fiber included or not).
    final energy = n[NutrientKeys.energy];
    final hasMacros = n[NutrientKeys.protein] != null || n[NutrientKeys.carbs] != null || n[NutrientKeys.fat] != null;
    if (energy != null && hasMacros) {
      final a1 = NutrientMath.atwater(n);
      final a2 = NutrientMath.atwaterCarbIncludesFiber(n);
      double rel(double a) => energy == 0 ? (a == 0 ? 0 : 1) : (energy - a).abs() / energy;
      final best = math.min(rel(a1), rel(a2));
      final absDiff = math.min((energy - a1).abs(), (energy - a2).abs());
      if (best > 0.15 && absDiff > 15) {
        issues.add(issue(
          IssueCode.atwaterMismatch,
          'Energy ${energy.round()} kcal differs ${(best * 100).round()}% from macros (≈${a1.round()} kcal).',
          key: NutrientKeys.energy,
        ));
      }
    }

    // Plausibility per 100 g.
    double? per100(String key) {
      final v = n[key];
      if (v == null) return null;
      if (basis == CaptureBasis.per100g) return v;
      if (grams == null || grams <= 0) return null;
      return v * 100 / grams;
    }

    for (final key in [NutrientKeys.protein, NutrientKeys.carbs, NutrientKeys.fat, NutrientKeys.fiber, NutrientKeys.sugars]) {
      final v = per100(key);
      if (v != null && v > 100.5) {
        issues.add(issue(IssueCode.implausibleValue, '${NutrientCatalog.byKey[key]!.name} is ${v.toStringAsFixed(0)} g per 100 g — impossible; check the grams.', key: key));
      }
    }
    final e100 = per100(NutrientKeys.energy);
    if (e100 != null && e100 > 902) {
      issues.add(issue(IssueCode.implausibleValue, 'Energy ${e100.round()} kcal per 100 g is above pure fat (900).', key: NutrientKeys.energy));
    }
    final na100 = per100(NutrientKeys.sodium);
    if (na100 != null && na100 > 40000) {
      issues.add(issue(IssueCode.implausibleValue, 'Sodium above 40 g per 100 g is implausible.', key: NutrientKeys.sodium));
    }

    // > 5× reference in a single item (portion values).
    if (basis == CaptureBasis.portion || grams != null) {
      for (final e in referenceIntakes.entries) {
        final raw = n[e.key];
        if (raw == null) continue;
        final portion = basis == CaptureBasis.portion ? raw : raw * (grams ?? 100) / 100;
        if (portion > e.value * 5) {
          issues.add(issue(
            IssueCode.aboveRda,
            '${NutrientCatalog.byKey[e.key]!.name} in "$name" is ${(portion / e.value).toStringAsFixed(1)}× the daily reference — possibly a unit mistake.',
            key: e.key,
          ));
        }
      }
    }
  }

  static const _reservedItemKeys = {
    'name', 'food', 'item', 'description', 'quantity', 'amount', 'qty', 'unit', 'grams',
    'weight_g', 'weight', 'serving_g', 'serving_size_g', 'household_measure', 'measure',
    'portion', 'basis', 'confidence', 'assumptions', 'assumption', 'save_as_food',
    'nutrients', 'nutrition', 'macros', 'brand', 'portions', 'micros', 'micronutrients',
    'vitamins', 'minerals', 'notes',
  };
}

String _catalogUnitToken(String key) => switch (NutrientCatalog.byKey[key]!.unit) {
      NutrientUnit.kcal => 'kcal',
      NutrientUnit.g => 'g',
      NutrientUnit.mg => 'mg',
      NutrientUnit.mcg => 'mcg',
    };

Map<String, Object?> _lowerKeys(Map<dynamic, dynamic> m) => {
      for (final e in m.entries) normalizeKey(e.key.toString()): e.value,
    };

String? _str(Object? v) {
  if (v == null) return null;
  final s = v.toString().trim();
  if (s.isEmpty) return null;
  final l = s.toLowerCase();
  if (l == 'null' || l == 'n/a' || l == 'none') return null;
  return s;
}

bool _bool(Object? v) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) return const {'true', 'yes', '1', 'y'}.contains(v.trim().toLowerCase());
  return false;
}

// ---------------------------------------------------------------------------
// Lenient JSON decoding
// ---------------------------------------------------------------------------

/// Decode JSON from messy AI output. Returns null if nothing decodes.
Object? decodeLenient(String input) {
  final cleaned = _normalizeText(input);
  final chunks = _extractJsonValues(cleaned);
  if (chunks.isEmpty) return null;
  final values = <Object?>[];
  for (final c in chunks) {
    final v = _tryDecode(c);
    if (v != null) values.add(v);
  }
  if (values.isEmpty) return null;
  return values.length == 1 ? values.first : values;
}

String _normalizeText(String s) {
  return s
      .replaceAll('\uFEFF', '')
      .replaceAll(RegExp('[\u200B-\u200D\u2060]'), '')
      .replaceAll(RegExp('[\u201C\u201D\u201E\u201F\u2033\u00AB\u00BB]'), '"')
      .replaceAll(RegExp('[\u2018\u2019\u201A\u201B\u2032]'), "'")
      .replaceAll('\u00A0', ' ')
      .replaceAll(RegExp(r'^\s*```[a-zA-Z0-9_-]*\s*$', multiLine: true), '')
      .replaceAll('```', '');
}

/// Find balanced top-level `{...}` / `[...]` values (string-aware). A
/// truncated final value is returned as-is so repair can try to close it.
List<String> _extractJsonValues(String s) {
  final out = <String>[];
  var i = 0;
  while (i < s.length) {
    final start = _indexOfOpen(s, i);
    if (start < 0) break;
    final stack = <String>[];
    var inStr = false;
    var esc = false;
    var end = -1;
    for (var j = start; j < s.length; j++) {
      final ch = s[j];
      if (inStr) {
        if (esc) {
          esc = false;
        } else if (ch == r'\') {
          esc = true;
        } else if (ch == '"') {
          inStr = false;
        }
        continue;
      }
      if (ch == '"') {
        inStr = true;
      } else if (ch == '{' || ch == '[') {
        stack.add(ch);
      } else if (ch == '}' || ch == ']') {
        if (stack.isNotEmpty) stack.removeLast();
        if (stack.isEmpty) {
          end = j;
          break;
        }
      }
    }
    if (end < 0) {
      out.add(_closeTruncated(s.substring(start)));
      break;
    }
    final chunk = s.substring(start, end + 1);
    // Skip tiny bracket noise in prose like "[1]" unless it is all we have.
    if (chunk.contains(':') || chunk.length > 2) out.add(chunk);
    i = end + 1;
  }
  // Prefer chunks that look like objects with keys.
  final meaningful = out.where((c) => c.contains(':')).toList();
  return meaningful.isEmpty ? out : meaningful;
}

int _indexOfOpen(String s, int from) {
  final a = s.indexOf('{', from);
  final b = s.indexOf('[', from);
  if (a < 0) return b;
  if (b < 0) return a;
  // Prefer '[' only if it opens an array of objects.
  if (b < a && RegExp(r'^\[\s*\{').hasMatch(s.substring(b))) return b;
  return a;
}

String _closeTruncated(String s) {
  final stack = <String>[];
  var inStr = false;
  var esc = false;
  for (var j = 0; j < s.length; j++) {
    final ch = s[j];
    if (inStr) {
      if (esc) {
        esc = false;
      } else if (ch == r'\') {
        esc = true;
      } else if (ch == '"') {
        inStr = false;
      }
      continue;
    }
    if (ch == '"') {
      inStr = true;
    } else if (ch == '{') {
      stack.add('}');
    } else if (ch == '[') {
      stack.add(']');
    } else if ((ch == '}' || ch == ']') && stack.isNotEmpty) {
      stack.removeLast();
    }
  }
  var t = s;
  if (inStr) t += '"';
  t = t.replaceAll(RegExp(r'[,:\s]+$'), '');
  return t + stack.reversed.join();
}

Object? _tryDecode(String chunk) {
  final attempts = <String Function(String)>[
    (s) => s,
    _repair,
    (s) => _repair(_singleToDoubleQuotes(s)),
    (s) => _repair(_quoteKeys(_singleToDoubleQuotes(s))),
  ];
  for (final f in attempts) {
    try {
      return jsonDecode(f(chunk));
    } on FormatException {
      continue;
    }
  }
  return null;
}

/// Apply [f] to every segment that is outside double-quoted strings.
String _mapOutside(String s, String Function(String) f) {
  final buf = StringBuffer();
  final seg = StringBuffer();
  var inStr = false;
  var esc = false;
  for (var i = 0; i < s.length; i++) {
    final ch = s[i];
    if (inStr) {
      buf.write(ch);
      if (esc) {
        esc = false;
      } else if (ch == r'\') {
        esc = true;
      } else if (ch == '"') {
        inStr = false;
      }
      continue;
    }
    if (ch == '"') {
      buf.write(f(seg.toString()));
      seg.clear();
      buf.write(ch);
      inStr = true;
    } else {
      seg.write(ch);
    }
  }
  buf.write(f(seg.toString()));
  return buf.toString();
}

String _repair(String s) {
  // Comments outside strings.
  var t = _mapOutside(s, (seg) => seg
      .replaceAll(RegExp(r'//[^\n]*'), '')
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
      .replaceAll(RegExp(r'^\s*#[^\n]*', multiLine: true), ''));
  t = _mapOutside(t, (seg) {
    var x = seg;
    x = x.replaceAll(RegExp(r'-?\bInfinity\b'), 'null');
    x = x.replaceAll(RegExp(r'\bNaN\b'), 'null');
    x = x.replaceAll(RegExp(r'\bundefined\b'), 'null');
    x = x.replaceAll(RegExp(r'\bNone\b'), 'null');
    x = x.replaceAll(RegExp(r'\bTrue\b'), 'true');
    x = x.replaceAll(RegExp(r'\bFalse\b'), 'false');
    x = x.replaceAll(RegExp(r'\bN/?A\b', caseSensitive: false), 'null');
    x = x.replaceAll(RegExp(r':\s*-(?=\s*[,}\]])'), ': null');
    x = x.replaceAll(RegExp(r':\s*\?(?=\s*[,}\]])'), ': null');
    // Numbers with units: 25g, 12 mg, 400 IU → quoted strings.
    x = x.replaceAllMapped(
      RegExp(r':\s*(-?\d+(?:\.\d+)?)\s*(kcal|kj|mcg|µg|ug|mg|g|iu|ml)\b', caseSensitive: false),
      (m) => ': "${m[1]} ${m[2]}"',
    );
    // Leading "+" and "~" on numbers.
    x = x.replaceAllMapped(RegExp(r':\s*[+~]\s*(\d)'), (m) => ': ${m[1]}');
    // Trailing commas.
    x = x.replaceAll(RegExp(r',\s*(?=[}\]])'), '');
    // Missing commas between "}{" or "]["
    x = x.replaceAll(RegExp(r'}\s*{'), '},{');
    return x;
  });
  // Missing comma between a value and the next key: `1\n "x":` or `"a"\n"b":`.
  t = t.replaceAllMapped(RegExp(r'([0-9el"\]}])\s*\n(\s*")'), (m) => '${m[1]},\n${m[2]}');
  t = t.replaceAll(RegExp(r',\s*,'), ',');
  t = t.replaceAll(RegExp(r'([{\[])\s*,'), r'$1');
  return t;
}

/// Convert single-quoted strings (outside double-quoted ones) to JSON strings.
String _singleToDoubleQuotes(String s) {
  if (!s.contains("'")) return s;
  final buf = StringBuffer();
  var inDouble = false;
  var inSingle = false;
  var esc = false;
  for (var i = 0; i < s.length; i++) {
    final ch = s[i];
    if (inDouble) {
      buf.write(ch);
      if (esc) {
        esc = false;
      } else if (ch == r'\') {
        esc = true;
      } else if (ch == '"') {
        inDouble = false;
      }
      continue;
    }
    if (inSingle) {
      if (esc) {
        buf.write(ch);
        esc = false;
      } else if (ch == r'\') {
        esc = true;
        buf.write(ch);
      } else if (ch == "'") {
        // An apostrophe followed by a letter is inside a word (chef's).
        final next = i + 1 < s.length ? s[i + 1] : '';
        if (RegExp('[A-Za-z]').hasMatch(next)) {
          buf.write("'");
        } else {
          buf.write('"');
          inSingle = false;
        }
      } else if (ch == '"') {
        buf.write(r'\"');
      } else {
        buf.write(ch);
      }
      continue;
    }
    if (ch == '"') {
      inDouble = true;
      buf.write(ch);
    } else if (ch == "'") {
      inSingle = true;
      buf.write('"');
    } else {
      buf.write(ch);
    }
  }
  return buf.toString();
}

String _quoteKeys(String s) => _mapOutside(
      s,
      (seg) => seg.replaceAllMapped(
        RegExp(r'([{,]\s*)([A-Za-z_][A-Za-z0-9_ ]*?)\s*:'),
        (m) => '${m[1]}"${m[2]}":',
      ),
    );

import 'dart:math' as math;

import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/nutrients/units.dart';

/// One word on a photographed label: the middles of its left and right edges,
/// and its height, in pixels from the top left.
class LabelWord {
  const LabelWord(this.text, this.lx, this.ly, this.rx, this.ry, this.h, {this.sure = true});

  /// `[text, lx, ly, rx, ry, h]`, as the phone's text reader sends it.
  factory LabelWord.of(List<Object?> w) {
    double n(int i) => (w[i]! as num).toDouble();
    return LabelWord(w[0]! as String, n(1), n(2), n(3), n(4), n(5));
  }

  final String text;
  final double lx;
  final double ly;
  final double rx;
  final double ry;
  final double h;

  /// False when the reader had doubts about the digits.
  final bool sure;
}

/// What a nutrition label says.
class LabelRead {
  const LabelRead({required this.nutrients, required this.perServing, required this.servingG, required this.check, required this.notes});

  /// Catalog key → value in the catalog unit, per 100 g or per serving.
  static const mainKeys = [NutrientKeys.energy, NutrientKeys.protein, NutrientKeys.carbs, NutrientKeys.fat];

  final Map<String, double> nutrients;
  final bool perServing;
  final double? servingG;

  /// Values that don't fit the rest of the label.
  final Set<String> check;
  final List<String> notes;

  /// The better of two readings has the higher score.
  double get score => 2.0 * mains + nutrients.length - 1.5 * check.length;

  /// How many of calories, protein, carbs and fat were found.
  int get mains => mainKeys.where(nutrients.containsKey).length;
}

/// Pseudo nutrients: salt becomes sodium; [_skip] swallows the values of
/// lines the app has no field for.
const _salt = 'salt';
const _skip = 'skip';

/// Names as they look after [_fold], most specific first: a name that matched
/// is taken out of the line before the next pattern looks at it.
final List<(String, RegExp)> _names = [
  (_skip, RegExp(r'calories (?:from fat|provenant des lipides)|(?:acides? gras )?\btrans\b(?: fat)?|no added sugars?|sans sucres? ajoutes?|polyols?|amidon|\bstarch|omega ?-? ?\d?|\S*غير \S*مشبع\S*|\S*مشبع\S* \S*غير\S*|متحوله')),
  (NutrientKeys.monoFat, RegExp(r'(?:acides? gras )?mono ?-? ?(?:in|un)satur\w*(?: fat)?')),
  (NutrientKeys.polyFat, RegExp(r'(?:acides? gras )?poly ?-? ?(?:in|un)satur\w*(?: fat)?')),
  (NutrientKeys.satFat, RegExp(r'(?:acides? gras |acidi grassi |acidos grasos |ag |ags )?\b(?:satur\w*|gesattigte\w*)(?: fat\w*)?|\S*مشبع\S* \S*دهون|\S*دهون \S*مشبع\S*|\S*مشبع\S*')),
  (NutrientKeys.addedSugars, RegExp(r'added sugars?|(?:de )?sucres? ajoutes?|\S*مضاف\S* \S*سكر(?!\S)|\S*سكر \S*مضاف\S*')),
  (NutrientKeys.fat, RegExp(r'matieres? grasses?|\blipides?|\bgraisses?\b|(?:total )?\bfats?\b|\bfett\b|\bgrassi\b|\bgrasas?\b|\S*دهون|\S*دهنيات|\S*دسم')),
  (NutrientKeys.sugars, RegExp(r'(?:total )?\bsugars?\b|\bsucres?\b|\bzucker\b|\bzuccheri\b|\bazucares\b|\S*سكري?ات|\S*سكر(?!\S)')),
  (NutrientKeys.carbs, RegExp(r'\bglucides?|(?:total )?\bcarbohydrates?|\bcarbs?\b|kohlenhydrate|carboidrati|(?:hidratos|carbohidratos)(?: de carbono)?|\S*كربوهيدرات')),
  (NutrientKeys.fiber, RegExp(r'\bfibres?(?: alimentaires?)?|(?:dietary )?\bfiber|(?:dietary )\bfibre|ballaststoffe|\bfibra|\S*الياف')),
  (NutrientKeys.protein, RegExp(r'\bprot(?:ein|ien)\w*|\beiweiss|\S*روتين\S*')),
  (NutrientKeys.sodium, RegExp(r'\bsodium|\bsodio|\bnatrium|\S*[صس]ود[يب]وم')),
  (_salt, RegExp(r'\bsel\b|\bsalt\b|\bsalz\b|\bsale\b|\bsal\b|\S*ملح(?!\S)')),
  (NutrientKeys.cholesterol, RegExp(r'\bcholesterol\w*|\S*كوليسترول')),
  (NutrientKeys.b12, RegExp(r'(?:vitamin[ea]? |vit\.? )?\bb ?12\b')),
  (NutrientKeys.b6, RegExp(r'(?:vitamin[ea]? |vit\.? )?\bb ?6\b')),
  (NutrientKeys.thiamin, RegExp(r'thiamine?|(?:vitamin[ea]? |vit\.? )\bb ?1\b')),
  (NutrientKeys.riboflavin, RegExp(r'riboflavine?|(?:vitamin[ea]? |vit\.? )\bb ?2\b')),
  (NutrientKeys.niacin, RegExp(r'niacine?|(?:vitamin[ea]? |vit\.? )\bb ?3\b')),
  (NutrientKeys.folate, RegExp(r'folates?|folic acid|acide folique|(?:vitamin[ea]? |vit\.? )\bb ?9\b')),
  (NutrientKeys.vitaminA, RegExp(r'vit(?:amin[ea]?|\.)? a\b')),
  (NutrientKeys.vitaminC, RegExp(r'vit(?:amin[ea]?|\.)? c\b')),
  (NutrientKeys.vitaminD, RegExp(r'vit(?:amin[ea]?|\.)? d ?3?\b')),
  (NutrientKeys.vitaminE, RegExp(r'vit(?:amin[ea]?|\.)? e\b')),
  (NutrientKeys.vitaminK, RegExp(r'vit(?:amin[ea]?|\.)? k ?[12]?\b')),
  (NutrientKeys.potassium, RegExp(r'\bpotassium|\bpotassio|\bkalium')),
  (NutrientKeys.calcium, RegExp(r'\bcalcium|\bcalcio|\S*كالسيوم')),
  (NutrientKeys.iron, RegExp(r'\bfer\b|\biron\b|\bferro\b|\bhierro\b|\S*حديد')),
  (NutrientKeys.magnesium, RegExp(r'\bmagnesium|\bmagnesio')),
  (NutrientKeys.zinc, RegExp(r'\bzinc\b|\bzink\b|\bzinco\b')),
  (NutrientKeys.phosphorus, RegExp(r'\bphosphor\w*')),
  (NutrientKeys.iodine, RegExp(r'\biode\b|\biodine\b')),
  (NutrientKeys.energy, RegExp(r'valeurs? energetiques?|\benerg\w+|\bcalories?\b|\S*طاقه|\S*سعرات(?: \S*حراريه)?')),
];

/// Long names, to forgive one misread letter ("glucldes").
const _spelled = [
  'glucides', 'lipides', 'matieres', 'grasses', 'satures', 'sucres', 'fibres', 'proteines', 'energie', 'energy', 'carbohydrate', 'carbohydrates',
  'saturates', 'saturated', 'sugars', 'protein', 'sodium', 'calories', 'cholesterol', 'potassium', 'calcium', 'portion', 'serving',
  'الدهون', 'دهون', 'الكربوهيدرات', 'كربوهيدرات', 'الالياف', 'السكريات', 'سكريات', 'البروتين', 'بروتين', 'بروتينات', 'الصوديوم', 'صوديوم', 'كوليسترول', 'الكوليسترول', 'السعرات',
];

const _unit = r'(kcal|kj|mg|mcg|ug|g+|ml|cl|%|غرام|جرام|غم|غ|جم|ملغم|ملغ|مغ|مكغم|مكغ|مل|كيلو ?سعر\S*|سعر\S*)(?![a-z\u0620-\u064a])';
final _number = RegExp('(?<![\\d.,a-z\u0620-\u064a])(?:$_unit ?)?[<>~]? ?(\\d{1,2}[ ]\\d{3}(?= ?kj)|\\d{1,4}(?:[.,]\\d+)?)(?:\\)? ?$_unit)?(?![\\da-z\u0620-\u064a])');
final _pair = RegExp(r'(\d+(?:[.,]\d+)?) ?(?:kj)? ?/ ?(\d+(?:[.,]\d+)?)(?: ?kcal)?');
final _per100 = RegExp(r'(?<![\d.,])100 ?(?:g+|9|ml|gr|غرام|جرام|غ|جم|مل)(?![\d.,%a-z])');
final _per100Said = RegExp(r'(?:pour|per|par|pro|por|for|je|لكل|في|معدل) ?100 ?(?:g+|9|ml|gr|غرام|جرام|غ|جم|مل)?(?![\d.,%a-z])|(?<![\d.,])100 (?:مل|غ|غرام|جم) (?:لكل|في)|(?<![\d.,])(?:مل|غ|غرام|جم) 100 (?:لكل|في)|(?<![\d.,])100 لكل');
final _servingWord = RegExp(r'\b(?:portion|serving|biscuits?|pots?|tranche|sachet|barre|verre|unite|piece|slice|bar|cookie|bottle|bouteille|canette|can|porzione|porcion)\b|حصه');
final _size = RegExp(r'\bsize|\btaille|حجم|مقدار|عدد');
final _grams = RegExp(r'(?<![\d.,])(\d+(?:[.,]\d+)?) ?(?:g+|ml|gr|غ|مل)(?![a-z])');
final _american = RegExp('nutrition facts|daily value|total carb|valeur quotidienne|valeur nutritive');
final _aside = RegExp(r'ingredient|reference|adulte?\b|\ba day\b|par jour|daily (?:value \(|diet)|poids net|net w|المكونات');

/// Reads the nutrition table out of the [words] found on a label. Null when
/// there is none. Nothing is made up: what can't be found is left out, and
/// what doesn't add up is listed in [LabelRead.check].
LabelRead? parseLabel(List<LabelWord> words) {
  var rows = _rows(words);
  final all = rows.map((r) => r.text).join('\n');
  final american = _american.hasMatch(all);

  if (_table(rows) case final table?) rows = _rows(table);

  // ---- Columns: where "per 100 g" and "per serving" stand ----
  double? x100;
  double? xServing;
  double? servingG;
  double? y100;
  double? yServing;
  for (final r in rows) {
    final named = r.names.isNotEmpty;
    final m = _per100Said.firstMatch(r.masked) ?? (named ? null : _per100.firstMatch(r.masked));
    if (m != null) {
      if (x100 == null) y100 = r.y;
      x100 ??= r.xOf(m);
      r.mask(m);
      _per100.allMatches(r.masked).toList().forEach(r.mask);
    }
    if (_aside.hasMatch(r.text)) continue;
    final s = _servingWord.firstMatch(r.masked);
    final grams = _grams.allMatches(r.masked).where((g) => _num(g[1]!) > 0);
    final g = s != null
        ? (american ? grams.lastOrNull : grams.where((g) => g.start - s.end < 24).firstOrNull)
        : (m != null && !named ? grams.firstOrNull : null);
    if (s != null && g == null && _size.hasMatch(r.text)) continue;
    if (s != null && (g != null || !named)) {
      if (xServing == null) yServing = r.y;
      xServing ??= r.xOf(s, g);
      if (!named) r.mask(s);
    } else if (g != null) {
      if (xServing == null) yServing = r.y;
      xServing ??= r.xOf(g);
    }
    if (g != null) {
      servingG ??= _num(g[1]!);
      r.mask(g);
    }
  }

  // A serving size on a line of its own is not a column.
  if (y100 != null && yServing != null && (y100 - yServing).abs() > 2.5 * rows.first.h) xServing = null;

  // ---- Values: each belongs to the name before it, or the only one around ----
  final found = <String, List<_Value>>{};
  final kcal = <_Value>[];
  final kj = <_Value>[];
  final bare = <_Value>[];
  final withUnit = rows.expand((r) => r.values).where((v) => v.unit == 'g').length;
  var waiting = const <String>[];
  var waitingY = 0.0;
  for (final r in rows) {
    final aside = _aside.hasMatch(r.text) && r.names.length < 3;
    if (aside) {
      waiting = const [];
      continue;
    }
    final names = r.names;
    final values = [...r.values];
    final hasEnergy = names.any((n) => n.$1 == NutrientKeys.energy);

    // kJ and kcal are always energy, wherever they stand.
    if (hasEnergy || r.text.contains('kcal') || r.text.contains('kj')) {
      for (final m in _pair.allMatches(r.masked)) {
        final a = _num(m[1]!);
        final b = _num(m[2]!);
        final ratio = math.max(a, b) / math.max(1, math.min(a, b));
        if (ratio < 3.7 || ratio > 4.7) continue;
        if (!_has(kcal, r)) kcal.add(_Value(math.min(a, b), 'kcal', r.xOf(m), m.start, r.index, sure: r.sure(m)));
        values.removeWhere((v) => v.at >= m.start && v.at < m.end);
      }
    }
    for (final v in values.where((v) => v.unit == 'kcal' || v.unit == 'kj')) {
      (v.unit == 'kcal' ? kcal : kj).add(v);
    }
    values.removeWhere((v) => v.unit == 'kcal' || v.unit == 'kj' || v.unit == '%');

    final distinct = {for (final n in names) n.$1};
    void give(String key, _Value v) {
      if (key == _skip) return;
      if (key == NutrientKeys.energy) {
        if (v.unit == null) bare.add(v);
        return;
      }
      (found[key] ??= []).add(v);
    }

    final got = <String>{};
    // A line in two languages has a value next to each name.
    final arabicNames = names.where((n) => n.$3).toList();
    final latinNames = names.where((n) => !n.$3).toList();
    final both = arabicNames.isNotEmpty && latinNames.isNotEmpty;
    for (final v in values) {
      if (both && distinct.length > 1 && v.arabic) {
        final after = arabicNames.where((n) => n.$2 > v.at).firstOrNull;
        if (after != null) give(after.$1, v);
        continue;
      }
      final before = (both ? latinNames : names).where((n) => n.$2 <= v.at).lastOrNull?.$1;
      if (distinct.length == 1) {
        give(distinct.first, v);
        got.add(distinct.first);
      } else if (before != null) {
        give(before, v);
        got.add(before);
      } else if (waiting.length == 1 && r.y - waitingY < 3 * r.h) {
        // The name ended the line above.
        give(waiting.first, v);
      }
    }
    waiting = [if (names.isNotEmpty && !got.contains(names.last.$1)) names.last.$1];
    waitingY = r.y;
  }

  // ---- One value per nutrient ----
  final check = <String>{};
  final notes = <String>[];
  final perServing = x100 == null && (xServing != null || servingG != null);
  final out = <String, double>{};
  final other = <String, double>{};

  void choose(String key, List<_Value> all, double? Function(_Value) value) {
    // A name printed twice (ingredients, claims): the first line with a value is the table.
    var line = all.where((v) => v.row == all.first.row).toList()..sort((a, b) => a.x.compareTo(b.x));
    // Next to values with a unit, a bare number is noise, unless its unit was read as a 9.
    if (line.any((v) => v.unit != null)) line = line.where((v) => v.unit != null || v.misread != null).toList();
    // The edge of a torn or folded label can leave half a value without its
    // name: trust the one beside the Arabic name, which stands on the right.
    if (xServing == null && line.length > 1 && rows[line.first.row].names.every((n) => n.$3)) line = [line.last];
    var v = line.first;
    if (x100 != null && xServing != null) {
      final a = x100;
      final b = xServing;
      if (line.length >= 2) {
        v = line.length == 2
            ? (a < b ? line.first : line.last)
            : line.reduce((p, q) => (q.x - a).abs() < (p.x - a).abs() ? q : p);
        final o = line.length == 2 ? (a < b ? line.last : line.first) : line.reduce((p, q) => (q.x - b).abs() < (p.x - b).abs() ? q : p);
        final ov = value(o);
        if (ov != null && o != v) other[key] = ov;
      } else if ((v.x - b).abs() < (v.x - a).abs() && (a - b).abs() > 3 * rows[v.row].h && servingG != null) {
        // Only the serving's value was read: work it out from that.
        final s = value(v);
        if (s == null) return;
        out[key] = double.parse((s * 100 / servingG).toStringAsFixed(2));
        check.add(key);
        return;
      }
    } else if (line.length > 1 && (x100 ?? xServing) != null) {
      final a = (x100 ?? xServing)!;
      v = line.reduce((p, q) => (q.x - a).abs() < (p.x - a).abs() ? q : p);
    }
    final n = value(v);
    if (n == null) return;
    out[key] = n;
    if (!v.sure) check.add(key);
  }

  // Energy the other numbers can explain: used when the first one can't be right.
  final energies = [for (final v in kcal) v.n, for (final v in bare) v.n, for (final v in kj) ...[v.n / kjPerKcal, v.n], for (final v in [...bare, ...kcal]) v.n / 10];
  if (kcal.isNotEmpty) {
    choose(NutrientKeys.energy, kcal, (v) => v.n);
  } else if (kj.isNotEmpty) {
    choose(NutrientKeys.energy, kj, (v) => (v.n / kjPerKcal).roundToDouble());
  } else if (bare.isNotEmpty) {
    choose(NutrientKeys.energy, bare, (v) => v.n);
  }

  for (final e in found.entries) {
    final key = e.key == _salt ? NutrientKeys.sodium : e.key;
    if (e.key == _salt && found.containsKey(NutrientKeys.sodium)) continue;
    final unit = e.key == _salt
        ? 'g'
        : switch (NutrientCatalog.byKey[key]!.unit) {
            NutrientUnit.kcal => 'kcal',
            NutrientUnit.g => 'g',
            NutrientUnit.mg => 'mg',
            NutrientUnit.mcg => 'mcg',
          };
    choose(key, e.value, (v) {
      var n = v.n;
      // "0,5 g" is easily read as "0,59": the unit is missing where the other lines have one.
      if (v.unit == null && unit == 'g' && withUnit >= 3 && v.misread != null) {
        n = v.misread!;
        check.add(key);
      }
      final c = convertToCatalogUnit(key, n, v.unit ?? unit).value;
      if (c == null) return null;
      return e.key == _salt ? double.parse((c / 2.5).toStringAsFixed(2)) : double.parse(c.toStringAsFixed(4));
    });
  }
  if (out.length < 2) return null;

  // ---- Does it add up? ----
  if (!perServing && servingG != null) {
    for (final e in other.entries) {
      final want = (out[e.key] ?? 0) * servingG / 100;
      final slack = switch (NutrientCatalog.byKey[e.key]!.unit) { NutrientUnit.kcal => 4.0, NutrientUnit.g => .6, _ => 25.0 };
      if ((e.value - want).abs() > math.max(slack, want * .15)) check.add(e.key);
    }
  }
  void within(String part, String whole) {
    final p = out[part];
    final w = out[whole];
    if (p != null && w != null && p > w + .11) check.addAll([part, whole]);
  }

  within(NutrientKeys.satFat, NutrientKeys.fat);
  within(NutrientKeys.sugars, NutrientKeys.carbs);
  within(NutrientKeys.addedSugars, NutrientKeys.sugars);
  // European labels leave fibre out of carbohydrate; the app stores the total.
  final total = NutrientMath.totalCarbs(out, separate: !american);
  final nutrients = {for (final e in total.nutrients.entries) if (e.value != null) e.key: e.value!};
  final most = perServing ? servingG : 100.0;
  if (most != null) {
    for (final e in nutrients.entries) {
      if (NutrientCatalog.byKey[e.key]!.unit == NutrientUnit.g && e.value > most + .5) check.add(e.key);
    }
    final parts = [NutrientKeys.fat, NutrientKeys.carbs, NutrientKeys.protein].where(nutrients.containsKey).toList();
    if (parts.fold<double>(0, (t, k) => t + nutrients[k]!) > most * 1.03) check.addAll([...parts, NutrientKeys.fiber]);
    if ((nutrients[NutrientKeys.energy] ?? 0) > most * 9.3) check.add(NutrientKeys.energy);
  }
  if (total.converted) notes.add('The label lists fiber apart from carbs. Forkcast counts them together, so carbs is higher here.');
  if (!NutrientMath.energyPlausible(nutrients)) {
    check.add(NutrientKeys.energy);
    final explained = const [NutrientKeys.protein, NutrientKeys.carbs, NutrientKeys.fat].every(nutrients.containsKey)
        ? energies.where((e) => NutrientMath.energyPlausible({...nutrients, NutrientKeys.energy: e}, tolerance: .05)).firstOrNull
        : null;
    if (explained != null) nutrients[NutrientKeys.energy] = double.parse(explained.toStringAsFixed(1));
    notes.add(explained == null ? 'Calories don’t match protein, carbs and fat.' : 'Calories were hard to read. This is the reading that fits protein, carbs and fat.');
  }
  if (x100 == null && !perServing) notes.add('I couldn’t find whether this is per 100 g or per serving.');
  // Mostly missing or mostly wrong: then nothing else on it can be trusted either.
  final mains = LabelRead.mainKeys.where(nutrients.containsKey);
  if (mains.where((k) => !check.contains(k)).length < 2) {
    check.addAll(nutrients.keys);
    notes.add('This label was hard to read. Check every number, or try a closer, flatter photo.');
  }
  return LabelRead(nutrients: nutrients, perServing: perServing, servingG: servingG, check: check.intersection(nutrients.keys.toSet()), notes: notes);
}

final _arabic = RegExp('[\u0620-\u064a]');
final _isUnit = RegExp('^\\(?$_unit\\)?\$');

/// Packages print ingredients, addresses and barcodes right next to the table,
/// and those end up on its lines. This finds the column of nutrient names and
/// keeps the words around it. Null when the values are not in a table.
List<LabelWord>? _table(List<_Row> rows) {
  if (rows.isEmpty) return null;
  final heights = [for (final r in rows) ...r.spots.map((s) => s.h)]..sort();
  final h = heights[heights.length ~/ 2];

  // Names start (in Arabic: end) at the same place.
  final marks = [
    for (final r in rows)
      if (r.values.any((v) => v.unit != '%'))
        for (final n in r.names)
          if (n.$1 != _skip) (key: n.$1, x: n.$3 ? r.spotAt(n.$2).r : r.spotAt(n.$2).l, row: r, arabic: n.$3),
  ];
  var column = marks.take(0).toList();
  for (final from in marks) {
    final c = marks.where((m) => m.arabic == from.arabic && m.x >= from.x && m.x < from.x + 7 * h).toList();
    if ({for (final m in c) m.key}.length > {for (final m in column) m.key}.length) column = c;
  }
  if ({for (final m in column) m.key}.length < 4) return null;

  // Its longest stretch of lines.
  var best = <_Row>[];
  var run = <_Row>[];
  for (final r in {for (final m in column) m.row}) {
    if (run.isNotEmpty && r.y - run.last.y > 6 * h) run = [];
    run.add(r);
    if (run.length > best.length) best = [...run];
  }
  final top = best.first.y;
  final bottom = best.last.y;
  final inside = rows.where((r) => r.y >= top && r.y <= bottom).toList();

  // Blocks of text with a clear gap between them on nearly every line.
  final words = [for (final r in inside) for (final s in r.spots) (s: s, row: r)]..sort((a, b) => a.s.l.compareTo(b.s.l));
  final left = words.first.s.l;
  final right = words.map((w) => w.s.r).reduce(math.max);
  final step = h / 4;
  final busy = [
    for (var x = left; x <= right; x += step)
      {for (final w in words) if (w.s.l <= x + step && w.s.r >= x) w.row.index}.length > .12 * inside.length,
  ];
  final blocks = <(double, double)>[];
  int? open;
  for (var i = 0; i <= busy.length; i++) {
    final on = i < busy.length && busy[i];
    if (on) open ??= i;
    if (!on && open != null) {
      final from = left + open * step;
      // A space between words is not a gap between columns.
      if (blocks.isNotEmpty && from - blocks.last.$2 < .8 * h) {
        blocks.last = (blocks.last.$1, left + i * step);
      } else {
        blocks.add((from, left + i * step));
      }
      open = null;
    }
  }
  final anchor = column.where((m) => best.contains(m.row)).map((m) => m.x).reduce((a, b) => a + b) / column.where((m) => best.contains(m.row)).length;
  bool belongs((double, double) b) {
    if (anchor >= b.$1 - h && anchor <= b.$2 + h) return true;
    final here = words.where((w) => (w.s.l + w.s.r) / 2 >= b.$1 && (w.s.l + w.s.r) / 2 <= b.$2).toList();
    if (here.isEmpty) return false;
    final names = {for (final r in inside) for (final n in r.names) r.spotAt(n.$2)};
    final ours = here.where((w) => names.contains(w.s) || RegExp(r'^[(<~]*\d{1,4}([.,]\d+)?\)?\D{0,5}$').hasMatch(w.s.text) || _isUnit.hasMatch(w.s.text)).length;
    return ours >= .3 * here.length;
  }

  var first = blocks.indexWhere((b) => anchor >= b.$1 - h && anchor <= b.$2 + h);
  if (first < 0) return null;
  var last = first;
  while (first > 0 && belongs(blocks[first - 1])) {
    first--;
  }
  while (last < blocks.length - 1 && belongs(blocks[last + 1])) {
    last++;
  }
  final from = blocks[first].$1 - h;
  final to = blocks[last].$2 + h;
  final keep = <LabelWord>[];
  for (final r in rows.where((r) => r.y > top - 9 * h && r.y < bottom + 2.5 * h)) {
    final spots = [...r.spots]..sort((a, b) => a.l.compareTo(b.l));
    final kept = spots.where((s) => (s.l + s.r) / 2 > from && (s.l + s.r) / 2 < to).toList();
    if (kept.isEmpty) continue;
    // A heading can be wider than the values under it.
    if (r.y < top) {
      for (final s in spots.skip(spots.indexOf(kept.last) + 1)) {
        if (s.l - kept.last.r > h) break;
        kept.add(s);
      }
    }
    keep.addAll(kept.map((s) => s.word));
  }
  return keep;
}

/// One set of words out of two looks at the same photo: Arabic words, and the
/// numbers beside them, from the [arabic] look; the rest from the [latin] one.
List<LabelWord> mergeLooks(List<LabelWord> latin, List<LabelWord> arabic) {
  bool covers(LabelWord a, LabelWord b) {
    final x = (b.lx + b.rx) / 2;
    final y = (b.ly + b.ry) / 2;
    final dx = a.rx - a.lx;
    final dy = a.ry - a.ly;
    final len = dx * dx + dy * dy;
    final t = len == 0 ? 0.0 : (((x - a.lx) * dx + (y - a.ly) * dy) / len).clamp(0.0, 1.0);
    final ox = x - a.lx - t * dx;
    final oy = y - a.ly - t * dy;
    return ox * ox + oy * oy < .25 * a.h * a.h;
  }

  final script = arabic.where((w) => _arabic.hasMatch(w.text)).toList();
  final keep = [...script];
  for (final n in arabic.where((w) => !_arabic.hasMatch(w.text) && RegExp(r'\d').hasMatch(w.text))) {
    bool touches(LabelWord w) => math.sqrt(math.min(math.pow(n.lx - w.rx, 2) + math.pow(n.ly - w.ry, 2), math.pow(n.rx - w.lx, 2) + math.pow(n.ry - w.ly, 2))) < .8 * n.h;
    if (script.any(touches) || !latin.any((l) => covers(n, l) || covers(l, n))) keep.add(n);
  }
  return [...keep, ...latin.where((l) => !keep.any((k) => covers(k, l) || covers(l, k)))];
}

bool _has(List<_Value> list, _Row r) => list.any((v) => v.row < r.index);

class _Value {
  const _Value(this.n, this.unit, this.x, this.at, this.row, {this.misread, this.arabic = false, this.sure = true});
  final double n;
  final String? unit;
  final double x;

  /// Where it stands in the line's text.
  final int at;
  final int row;

  /// What it says if its first or last 9 is really the "g" of its unit.
  final double? misread;

  /// Stands next to Arabic text.
  final bool arabic;
  final bool sure;
}

double _num(String s) => double.parse(s.replaceAll(' ', '').replaceAll(',', '.'));

/// Words that stand on one line, left to right.
class _Row {
  _Row(this.index, List<_Spot> spots) {
    spots.sort((a, b) => a.l.compareTo(b.l));
    y = spots.map((s) => s.y).reduce((a, b) => a + b) / spots.length;
    h = spots.map((s) => s.h).reduce(math.max);
    final b = StringBuffer();
    for (final s in spots) {
      // A comma read as quotes.
      final t = _spell(_fold(s.text)).replaceAll(RegExp(r"(?<=\d)'+(?=\d)"), '.');
      _at.add((b.length, t.length, s));
      b.write('$t ');
    }
    // A zero read as the letter O.
    text = b.toString().replaceAllMapped(RegExp(r'(?<![a-z\d])o(?=[.,]\d| ?m?c?g\b)'), (_) => '0').replaceAllMapped(RegExp(r'(?<=\d[.,])o'), (_) => '0');
    masked = text;
    for (final (key, pattern) in _names) {
      for (final m in pattern.allMatches(masked).toList()) {
        names.add((key, m.start, _arabic.hasMatch(m[0]!)));
        mask(m);
      }
    }
    names.sort((a, b) => a.$2.compareTo(b.$2));
  }

  final int index;
  final _at = <(int, int, _Spot)>[];
  late final double y;
  late final double h;
  late final String text;

  /// [text] without the parts that are already understood.
  late String masked;
  /// Nutrient, where it starts, and whether it is in Arabic.
  final names = <(String, int, bool)>[];

  List<_Spot> get spots => [for (final w in _at) w.$3];

  _Spot spotAt(int i) => _at.lastWhere((w) => w.$1 <= i).$3;

  void mask(Match m) => masked = masked.replaceRange(m.start, m.end, '|' * (m.end - m.start));

  /// The middle of a stretch of text on the photo.
  double xOf(Match m, [Match? to]) {
    final start = math.min(m.start, to?.start ?? m.start);
    final end = math.max(m.end, to?.end ?? m.end);
    final w = _at.where((w) => w.$1 < end && w.$1 + w.$2 > start);
    if (w.isEmpty) return 0;
    return (w.map((w) => w.$3.l).reduce(math.min) + w.map((w) => w.$3.r).reduce(math.max)) / 2;
  }

  late final List<_Value> values = [
    for (final m in _number.allMatches(masked))
      ?_value(m),
  ];

  _Value? _value(Match m) {
    var raw = m[2]!;
    final unit = _unitOf(m[3] ?? m[1]);
    // "2.044 kJ" and "1,046 kJ": a thousands mark.
    if (unit == 'kj' && RegExp(r'^\d[.,]\d{3}$').hasMatch(raw)) raw = raw.replaceAll(RegExp('[.,]'), '');
    if (unit == 'ml' || unit == 'cl') return null;
    // "0.33 g/L" is how strong an ingredient is.
    if (unit != null && RegExp(r'^\s*/\s*[lL]\b').hasMatch(masked.substring(m.end))) return null;
    // Arabic lines have the unit on the left.
    final arabic = RegExp('[\u0620-\u064a]').hasMatch(text);
    final rest = unit != null
        ? null
        : arabic && raw.startsWith('9')
            ? raw.substring(1)
            : raw.endsWith('9')
                ? raw.substring(0, raw.length - 1)
                : null;
    return _Value(_num(raw), unit, xOf(m), m.start, index, misread: rest == null ? null : double.tryParse(rest.replaceAll(',', '.')), arabic: _besideArabic(m), sure: sure(m));
  }

  /// Whether the reader was sure of every word in this stretch.
  bool sure(Match m) => _at.where((w) => w.$1 < m.end && w.$1 + w.$2 > m.start).every((w) => w.$3.word.sure);

  /// Whether the closest word is an Arabic one (units aside).
  bool _besideArabic(Match m) {
    final x = xOf(m);
    _Spot? close;
    var gap = double.infinity;
    for (final w in _at) {
      final t = text.substring(w.$1, w.$1 + w.$2);
      if (!RegExp('[a-z]{3}|[\u0620-\u064a]{4}').hasMatch(t) || t.contains('kcal')) continue;
      final d = math.max(w.$3.l - x, x - w.$3.r);
      if (d < gap) (gap, close) = (d, w.$3);
    }
    return close != null && _arabic.hasMatch(close.text);
  }

  static String? _unitOf(String? u) => switch (u) {
        null => null,
        'mcg' || 'ug' => 'mcg',
        'ملغ' || 'ملغم' || 'مغ' => 'mg',
        'مكغ' || 'مكغم' => 'mcg',
        'غرام' || 'جرام' || 'غم' || 'غ' || 'جم' => 'g',
        'مل' => 'ml',
        _ when u.startsWith('g') => 'g',
        _ when u.contains('سعر') => 'kcal',
        _ => u,
      };
}

class _Spot {
  const _Spot(this.word, this.l, this.r, this.y, this.h);
  final LabelWord word;
  String get text => word.text;
  final double l;
  final double r;
  final double y;
  final double h;
}

/// Straightens a tilted or slanted photo and groups its words into lines.
List<_Row> _rows(List<LabelWord> words) {
  final ws = words.where((w) => w.text.trim().isNotEmpty && w.h > 0).toList();
  if (ws.isEmpty) return const [];
  // The tilt: which way the long words run. Short ones come back level even on a tilted photo.
  final long = ws.where((w) => (w.rx - w.lx).abs() + (w.ry - w.ly).abs() > 3 * w.h).toList();
  var dx = 0.0;
  var dy = 0.0;
  for (final w in long.isEmpty ? ws : long) {
    dx += w.rx - w.lx;
    dy += w.ry - w.ly;
  }
  final a = -math.atan2(dy, dx);
  final cos = math.cos(a);
  final sin = math.sin(a);
  (double, double) turn(double x, double y) => (x * cos - y * sin, x * sin + y * cos);
  final t = [for (final w in ws) (w, turn(w.lx, w.ly), turn(w.rx, w.ry))];

  // Seen from an angle, lines fan out: their slope changes down the photo.
  var sw = 0.0;
  var sy = 0.0;
  var ss = 0.0;
  var syy = 0.0;
  var sys = 0.0;
  for (final (w, l, r) in t) {
    final len = r.$1 - l.$1;
    if (len < 3 * w.h) continue;
    final s = (r.$2 - l.$2) / len;
    final y = (l.$2 + r.$2) / 2;
    final k = len * len;
    sw += k;
    sy += k * y;
    ss += k * s;
    syy += k * y * y;
    sys += k * y * s;
  }
  var slope = 0.0;
  var fan = 0.0;
  final spread = sw * syy - sy * sy;
  if (sw > 0) slope = ss / sw;
  if (sw > 0 && spread > 1e-6 * sw * syy) fan = (sw * sys - sy * ss) / spread;
  final my = sw > 0 ? sy / sw : 0.0;
  final mx = t.map((e) => (e.$2.$1 + e.$3.$1) / 2).reduce((a, b) => a + b) / t.length;

  final at = [for (final (w, l, r) in t) _Spot(w, math.min(l.$1, r.$1), math.max(l.$1, r.$1), (l.$2 + r.$2) / 2, w.h)];
  final (bend, twist) = _level(at, mx, my, slope, fan);
  final spots = [
    for (final s in at) _Spot(s.word, s.l, s.r, s.y - (bend + twist * (s.y - my)) * ((s.l + s.r) / 2 - mx), s.h),
  ]..sort((a, b) => a.y.compareTo(b.y));

  final lines = <List<_Spot>>[];
  for (final s in spots) {
    final line = lines.lastOrNull;
    final y = line == null ? 0.0 : line.map((e) => e.y).reduce((a, b) => a + b) / line.length;
    if (line != null && s.y - y < .5 * math.min(s.h, line.last.h)) {
      line.add(s);
    } else {
      lines.add([s]);
    }
  }
  return [for (final (i, l) in lines.indexed) _Row(i, l)];
}

/// The words' own slopes are too coarse to line up a value with a name far to
/// its left. Of the slopes close by, this takes the one that lines up the most
/// words; it stays within a word's height, so no value moves to the next line.
(double, double) _level(List<_Spot> spots, double mx, double my, double slope, double fan) {
  final heights = spots.map((s) => s.h).toList()..sort();
  final h = heights[heights.length ~/ 2];
  final xs = [for (final s in spots) (s.l + s.r) / 2 - mx];
  final ys = [for (final s in spots) s.y - my];
  final wide = xs.reduce(math.max) - xs.reduce(math.min);
  final tall = ys.reduce(math.max) - ys.reduce(math.min);
  if (wide < 4 * h || tall < 2 * h) return (slope, 0);
  const steps = 4;
  final reach = .8 * h / wide;
  final near = .4 * h;
  var best = (slope, fan);
  var most = -1.0;
  for (final base in {0.0, fan}) {
    for (var i = -steps; i <= steps; i++) {
      for (var j = -steps; j <= steps; j++) {
        final a = slope + reach * i / steps;
        final b = base + reach * 2 / tall * j / steps;
        final y = [for (var k = 0; k < xs.length; k++) ys[k] - (a + b * ys[k]) * xs[k]];
        var score = 0.0;
        for (var p = 0; p < y.length; p++) {
          for (var q = p + 1; q < y.length; q++) {
            final d = (y[p] - y[q]).abs();
            if (d < near) score += (1 - d / near) * math.min(1, (xs[p] - xs[q]).abs() / (.3 * wide));
          }
        }
        // All else equal, the words' own slope.
        score *= 1 - .01 * (i.abs() + j.abs()) / steps;
        if (score > most) {
          most = score;
          best = (a, b);
        }
      }
    }
  }
  return best;
}

const _from = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿµμأإآٱىة٫٠١٢٣٤٥٦٧٨٩’`';
const _to = "aaaaaaceeeeiiiinooooouuuuyyuuاااايه.0123456789''";

/// Lower case, no accents, Western digits.
String _fold(String s) {
  final b = StringBuffer();
  for (final c in s.toLowerCase().replaceAll('ß', 'ss').replaceAll('≤', '<').split('')) {
    final i = _from.indexOf(c);
    if (i >= 0) {
      b.write(_to[i]);
    } else if (!RegExp(r'[\u0300-\u036f\u064b-\u065f\u0670\u0640]').hasMatch(c)) {
      b.write(c);
    }
  }
  return b.toString();
}

/// Puts back a long name with one wrong letter.
String _spell(String w) => w.replaceAllMapped(RegExp('[a-z]{6,}|[\u0620-\u064a]{5,}'), (m) {
      final s = m[0]!;
      if (_spelled.contains(s)) return s;
      return _spelled.firstWhere((k) => _oneOff(k, s), orElse: () => s);
    });

/// One letter changed, added or missing.
bool _oneOff(String a, String b) {
  if ((a.length - b.length).abs() > 1) return false;
  var i = 0;
  while (i < a.length && i < b.length && a[i] == b[i]) {
    i++;
  }
  return a.substring(math.min(a.length, i + (a.length >= b.length ? 1 : 0))) == b.substring(math.min(b.length, i + (b.length >= a.length ? 1 : 0)));
}

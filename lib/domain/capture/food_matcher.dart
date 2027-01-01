import 'dart:math' as math;

/// Token-based fuzzy matching of free-text food names against the verified
/// database (Dice coefficient over normalised tokens with prefix credit).
abstract final class FoodMatcher {
  static const _stop = {
    'a', 'an', 'the', 'of', 'and', 'with', 'in', 'on', 'or', 'for', 'to', 'style',
    'homemade', 'fresh', 'plain', 'medium', 'large', 'small', 'piece', 'pieces',
    'slice', 'slices', 'cup', 'serving', 'portion', 'approx', 'about', 'my',
  };

  static const _synonyms = {
    'grilled': 'roasted',
    'baked': 'roasted',
    'boiled': 'cooked',
    'steamed': 'cooked',
    'filet': 'fillet',
    'breasts': 'breast',
    'thighs': 'thigh',
    'eggs': 'egg',
    'potatoes': 'potato',
    'tomatoes': 'tomato',
    'chickpea': 'chickpeas',
    'garbanzo': 'chickpeas',
    'yoghurt': 'yogurt',
    'courgette': 'zucchini',
    'aubergine': 'eggplant',
    'prawns': 'shrimp',
    'prawn': 'shrimp',
    'semi': 'reduced',
    'skimmed': 'skim',
  };

  static List<String> tokens(String s) {
    final out = <String>[];
    for (var t in s.toLowerCase().replaceAll(RegExp('[^a-z0-9%]+'), ' ').split(' ')) {
      if (t.isEmpty || _stop.contains(t)) continue;
      t = _synonyms[t] ?? t;
      if (t.length > 3 && t.endsWith('s') && !t.endsWith('ss')) t = t.substring(0, t.length - 1);
      out.add(t);
    }
    return out;
  }

  static double similarity(String a, String b) {
    final ta = tokens(a).toSet();
    final tb = tokens(b).toSet();
    if (ta.isEmpty || tb.isEmpty) return 0;
    var hits = 0.0;
    for (final x in ta) {
      if (tb.contains(x)) {
        hits += 1;
      } else if (tb.any((y) => (y.length >= 4 && x.startsWith(y)) || (x.length >= 4 && y.startsWith(x)))) {
        hits += 0.7;
      }
    }
    final dice = 2 * hits / (ta.length + tb.length);
    // Reward covering all query tokens (query-side recall).
    final recall = hits / ta.length;
    return math.min(1, 0.6 * dice + 0.4 * recall);
  }

  /// Best candidate with a similarity of at least [threshold]. Prepared dishes
  /// ([isDish]) yield to a simple food unless the name fits clearly better.
  static ({T item, double score})? best<T>(String query, Iterable<T> candidates, String Function(T) nameOf, {double threshold = 0.55, bool Function(T)? isDish}) {
    ({T item, double score})? top;
    for (final c in candidates) {
      var s = similarity(query, nameOf(c));
      if (s < 1 && (isDish?.call(c) ?? false)) s -= .15;
      if (top == null || s > top.score) top = (item: c, score: s);
    }
    if (top == null || top.score < threshold) return null;
    return top;
  }
}

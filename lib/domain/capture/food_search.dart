import 'dart:math' as math;

/// How often and when a food was eaten, for ranking.
class FoodUse {
  const FoodUse({this.count = 0, this.nearNow = 0, this.daysSince, this.lastGrams});

  /// Times in the last 90 days.
  final int count;

  /// Of those, how many within about two hours of the current time of day.
  final int nearNow;
  final int? daysSince;
  final double? lastGrams;
}

/// Search that answers every keystroke: prefix first, then words, then small
/// typos, with the foods usually eaten at this hour on top.
abstract final class FoodSearch {
  static const _accents = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'ç': 'c', 'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ñ': 'n', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'œ': 'oe',
  };

  static const _synonyms = {
    'yoghurt': 'yogurt', 'courgette': 'zucchini', 'aubergine': 'eggplant', 'prawn': 'shrimp', 'prawns': 'shrimp',
    'garbanzo': 'chickpea', 'coriander': 'cilantro', 'rocket': 'arugula', 'wholemeal': 'whole', 'porridge': 'oat',
    'fries': 'french', 'chips': 'chip', 'mince': 'ground', 'beetroot': 'beet', 'sweetcorn': 'corn',
  };

  static String fold(String s) {
    final b = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      b.write(_accents[ch] ?? ch);
    }
    return b.toString();
  }

  static List<String> words(String s) =>
      fold(s).split(RegExp(r'[^\p{L}\p{N}%]+', unicode: true)).where((w) => w.isNotEmpty).toList();

  /// Edits allowed for a typed word: none for short ones, so "egg" stays egg.
  static int allowedEdits(String w) => w.length < 4 ? 0 : (w.length < 8 ? 1 : 2);

  /// Damerau–Levenshtein distance of [a] to the best prefix of [b], capped.
  static int prefixDistance(String a, String b, int cap) {
    if (b.startsWith(a)) return 0;
    final n = a.length;
    final m = math.min(b.length, a.length + cap);
    if (n - m > cap) return cap + 1;
    var prev2 = <int>[];
    var prev = List<int>.generate(m + 1, (j) => j);
    for (var i = 1; i <= n; i++) {
      final cur = List<int>.filled(m + 1, 0)..[0] = i;
      var low = i;
      for (var j = 1; j <= m; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        var v = math.min(math.min(prev[j] + 1, cur[j - 1] + 1), prev[j - 1] + cost);
        if (i > 1 && j > 1 && a.codeUnitAt(i - 1) == b.codeUnitAt(j - 2) && a.codeUnitAt(i - 2) == b.codeUnitAt(j - 1)) v = math.min(v, prev2[j - 2] + 1);
        cur[j] = v;
        low = math.min(low, v);
      }
      if (low > cap) return cap + 1;
      prev2 = prev;
      prev = cur;
    }
    return prev.reduce(math.min);
  }

  /// How well [query] matches [name], or null for no match. Higher is better.
  static double? match(List<String> query, List<String> name) {
    if (query.isEmpty) return 0;
    var total = 0.0;
    for (final (i, q0) in query.indexed) {
      double? best;
      for (final q in {q0, _synonyms[q0] ?? q0}) {
        final cap = allowedEdits(q);
        for (final (j, w) in name.indexed) {
          double? s;
          if (w == q) {
            s = 10;
          } else if (w.startsWith(q)) {
            s = 8 + 1.5 * q.length / w.length;
          } else if (cap > 0) {
            final d = prefixDistance(q, w, cap);
            if (d <= cap) s = 5.0 - 1.5 * d;
          }
          if (s == null) continue;
          // The first word names the food; the rest describes it.
          if (j == 0) s += i == 0 ? 3 : 1;
          if (best == null || s > best) best = s;
        }
      }
      if (best == null) return null;
      total += best;
    }
    return total / query.length - math.min(name.length, 8) * .12;
  }

  static double habit(FoodUse u) {
    if (u.count == 0) return 0;
    final recency = u.daysSince == null ? 0.0 : math.max(0, 14 - u.daysSince!) / 14;
    return 1.2 + math.log(1 + u.count) * .8 + math.log(1 + u.nearNow) * 1.8 + recency;
  }
}

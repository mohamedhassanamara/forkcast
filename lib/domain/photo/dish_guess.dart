import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

/// A food the photo recognizer can name.
class DishLabel {
  const DishLabel(this.name, this.foodRef, {this.standIn = false, this.rare = false});
  final String name;

  /// `source_ref` of the bundled food with its nutrition.
  final String foodRef;

  /// The food is a similar dish, not this one.
  final bool standIn;

  /// Seldom eaten: gives way to a common food on a close call.
  final bool rare;
}

class DishGuess {
  const DishGuess(this.label, this.confidence);
  final DishLabel label;

  /// 0..1 among the foods it knows. Not a probability of being right.
  final double confidence;
}

/// The foods a photo is compared with: one vector per wording, several
/// wordings per food. Built by `tool/build_photo_index.py`.
class PhotoIndex {
  PhotoIndex._(this.foods, this._owner, this._vectors, this._dim, this._scale, this._rare);

  factory PhotoIndex.parse(String json, Int8List vectors) {
    final doc = jsonDecode(json) as Map<String, dynamic>;
    final dim = doc['dim'] as int;
    final owner = (doc['words'] as List<dynamic>).cast<int>();
    if (vectors.length != owner.length * dim) throw const FormatException('The photo index and its vectors do not match');
    return PhotoIndex._(
      [
        for (final f in (doc['foods'] as List<dynamic>).cast<List<dynamic>>()) DishLabel(f[0] as String, f[1] as String, standIn: f.length > 2, rare: f.length > 2 && f[2] == 2),
      ],
      owner,
      vectors,
      dim,
      (doc['scale'] as num).toDouble() * (doc['step'] as num).toDouble(),
      (doc['rare'] as num).toDouble(),
    );
  }

  final List<DishLabel> foods;
  final List<int> _owner;
  final Int8List _vectors;
  final int _dim;
  final double _scale;
  final double _rare;

  /// The likeliest foods for a photo [vector], best first.
  List<DishGuess> rank(List<double> vector, {int limit = 5}) {
    if (vector.length != _dim) throw ArgumentError.value(vector.length, 'vector', 'expected $_dim numbers');
    final best = List<double>.filled(foods.length, double.negativeInfinity);
    for (var w = 0, o = 0; w < _owner.length; w++) {
      var s = 0.0;
      for (var i = 0; i < _dim; i++) {
        s += vector[i] * _vectors[o++];
      }
      best[_owner[w]] = math.max(best[_owner[w]], s * _scale);
    }
    for (var i = 0; i < best.length; i++) {
      if (foods[i].rare) best[i] -= _rare;
    }
    final order = List<int>.generate(foods.length, (i) => i)..sort((a, b) => best[b] != best[a] ? best[b].compareTo(best[a]) : a.compareTo(b));
    final top = best[order.first];
    final total = best.fold<double>(0, (t, s) => t + math.exp(s - top));
    return [for (final i in order.take(limit)) DishGuess(foods[i], math.exp(best[i] - top) / total)];
  }
}

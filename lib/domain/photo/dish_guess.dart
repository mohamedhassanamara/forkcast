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

/// A part of a photo, as fractions of its width and height.
class PhotoArea {
  const PhotoArea(this.left, this.top, this.right, this.bottom);
  static const whole = PhotoArea(0, 0, 1, 1);
  final double left;
  final double top;
  final double right;
  final double bottom;

  double get _size => (right - left) * (bottom - top);

  /// How much of the smaller of the two lies in the other.
  double overlap(PhotoArea o) {
    final w = math.min(right, o.right) - math.max(left, o.left);
    final h = math.min(bottom, o.bottom) - math.max(top, o.top);
    return w <= 0 || h <= 0 ? 0 : w * h / math.min(_size, o._size);
  }
}

/// One food in a photo: what it could be, best first, and where it is.
class FoodSpot {
  const FoodSpot(this.guesses, [this.area = PhotoArea.whole]);
  final List<DishGuess> guesses;
  final PhotoArea area;
}

/// Where to look in a photo of [width] × [height]: all of it, then
/// overlapping squares in two sizes, so that each food on the table fills one
/// of them. The model names one food at a time.
List<PhotoArea> photoAreas(num width, num height) {
  final out = [PhotoArea.whole];
  for (final part in const [.66, .45]) {
    final side = math.min(width, height) * part;
    // A panorama gets wider steps instead of hundreds of squares.
    int steps(num length) => ((length - side) / (side / 2)).ceil().clamp(1, 12);
    final nx = steps(width);
    final ny = steps(height);
    for (var y = 0; y <= ny; y++) {
      for (var x = 0; x <= nx; x++) {
        final l = (width - side) * x / nx;
        final t = (height - side) * y / ny;
        out.add(PhotoArea(l / width, t / height, (l + side) / width, (t + side) / height));
      }
    }
  }
  return out;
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

  /// Below this a guess is more often wrong than right.
  static const sure = .35;

  /// A square with a food in the middle scores 33 to 40; walls, tables and
  /// plants stay below.
  static const _food = 33.0;

  /// A food that scores this close to the best one may be the same thing.
  static const _same = 2.5;

  /// The foods in a photo, from the vectors of its [areas] (see [photoAreas]).
  /// Starts at the square that looks most like a food and leaves out the
  /// squares that show that food again. One food: the guesses for the photo.
  List<FoodSpot> spots(List<List<double>> vectors, List<PhotoArea> areas) {
    final scores = [for (final v in vectors) _scores(v)];
    final best = [for (final s in scores) s.indexOf(s.reduce(math.max))];
    final order = List<int>.generate(areas.length - 1, (i) => i + 1)..sort((a, b) => scores[b][best[b]].compareTo(scores[a][best[a]]));
    final found = <int>[];
    for (final i in order) {
      final top = scores[i][best[i]];
      if (top < _food) break;
      if (found.any((f) => scores[i][best[f]] > top - _same || areas[i].overlap(areas[f]) > .3)) continue;
      if (_rank(scores[i], 1).first.confidence < .2) continue;
      found.add(i);
    }
    if (found.length > 1) return [for (final i in found) FoodSpot(_rank(scores[i], 5), areas[i])];
    final whole = _rank(scores.first, 5);
    return [FoodSpot(found.isNotEmpty && whole.first.confidence < sure ? _rank(scores[found.single], 5) : whole)];
  }

  /// The likeliest foods for a photo [vector], best first.
  List<DishGuess> rank(List<double> vector, {int limit = 5}) => _rank(_scores(vector), limit);

  List<double> _scores(List<double> vector) {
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
    return best;
  }

  List<DishGuess> _rank(List<double> best, int limit) {
    final order = List<int>.generate(foods.length, (i) => i)..sort((a, b) => best[b] != best[a] ? best[b].compareTo(best[a]) : a.compareTo(b));
    final top = best[order.first];
    final total = best.fold<double>(0, (t, s) => t + math.exp(s - top));
    return [for (final i in order.take(limit)) DishGuess(foods[i], math.exp(best[i] - top) / total)];
  }
}

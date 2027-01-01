import 'dart:math' as math;
import 'dart:typed_data';

import 'package:forkcast/domain/label/label_parser.dart';

/// A photo as RGBA bytes.
class Pixels {
  const Pixels(this.rgba, this.width, this.height);
  final Uint8List rgba;
  final int width;
  final int height;
}

/// One line of text on a photo: its middle, size and tilt.
class TextLine {
  const TextLine(this.x, this.y, this.width, this.height, this.angle);
  final double x;
  final double y;
  final double width;
  final double height;
  final double angle;

  /// The point [t] of the way along the line, 0 to 1.
  (double, double) at(double t) => (x + math.cos(angle) * (t - .5) * width, y + math.sin(angle) * (t - .5) * width);

  TextLine get upsideDown => TextLine(x, y, width, height, angle + math.pi);

  TextLine part(double from, double to) {
    final (mx, my) = at((from + to) / 2);
    return TextLine(mx, my, (to - from) * width, height, angle);
  }
}

/// A character the reader saw, where along the line, and how sure it is.
typedef Glyph = ({String char, double at, double sure});

/// What PaddleOCR's text finder and Arabic reader need around them: the
/// pictures they look at, and the meaning of the numbers they return.
abstract final class TextLines {
  /// The finder looks at a square picture with this side.
  static const findSide = 1280;

  /// The reader looks at one line, this wide and high.
  static const readWidth = 480;
  static const readHeight = 48;

  /// [photo] in the corner of the finder's square, blue first, as it was trained.
  static Float32List findInput(Pixels photo) {
    final scale = findSide / math.max(photo.width, photo.height);
    final w = (photo.width * scale).round();
    final h = (photo.height * scale).round();
    const mean = [.485, .456, .406];
    const spread = [.229, .224, .225];
    final out = Float32List(findSide * findSide * 3);
    for (var c = 0; c < 3; c++) {
      final empty = -mean[c] / spread[c];
      for (var i = c; i < out.length; i += 3) {
        out[i] = empty;
      }
    }
    for (var y = 0; y < h; y++) {
      final y0 = y * photo.height ~/ h;
      final y1 = math.max(y0 + 1, (y + 1) * photo.height ~/ h);
      for (var x = 0; x < w; x++) {
        final x0 = x * photo.width ~/ w;
        final x1 = math.max(x0 + 1, (x + 1) * photo.width ~/ w);
        var r = 0;
        var g = 0;
        var b = 0;
        for (var sy = y0; sy < y1; sy++) {
          for (var sx = x0; sx < x1; sx++) {
            final i = (sy * photo.width + sx) * 4;
            r += photo.rgba[i];
            g += photo.rgba[i + 1];
            b += photo.rgba[i + 2];
          }
        }
        final n = 255.0 * (y1 - y0) * (x1 - x0);
        final o = (y * findSide + x) * 3;
        out[o] = (b / n - mean[0]) / spread[0];
        out[o + 1] = (g / n - mean[1]) / spread[1];
        out[o + 2] = (r / n - mean[2]) / spread[2];
      }
    }
    return out;
  }

  /// The lines in the finder's [map]: how likely each dot is text. All of them
  /// run the same way, but that may still be upside down.
  static List<TextLine> lines(Float32List map, int width, int height, {int side = findSide}) {
    final scale = math.max(width, height) / side;
    final seen = Uint8List(map.length);
    final found = <TextLine>[];
    final stack = <int>[];
    for (var start = 0; start < map.length; start++) {
      if (seen[start] != 0 || map[start] <= .3) continue;
      // One blob of text: its left and right end on each row are enough for its outline.
      final ends = <int, (int, int)>{};
      var total = 0.0;
      var count = 0;
      seen[start] = 1;
      stack.add(start);
      while (stack.isNotEmpty) {
        final i = stack.removeLast();
        final x = i % side;
        final y = i ~/ side;
        total += map[i];
        count++;
        final e = ends[y];
        ends[y] = e == null ? (x, x) : (math.min(e.$1, x), math.max(e.$2, x));
        for (var ny = math.max(0, y - 1); ny <= math.min(side - 1, y + 1); ny++) {
          for (var nx = math.max(0, x - 1); nx <= math.min(side - 1, x + 1); nx++) {
            final n = ny * side + nx;
            if (seen[n] != 0 || map[n] <= .3) continue;
            seen[n] = 1;
            stack.add(n);
          }
        }
      }
      if (total / count < .6) continue;
      final box = _box([for (final MapEntry(key: y, value: (l, r)) in ends.entries) ...[(l.toDouble(), y.toDouble()), if (r != l) (r.toDouble(), y.toDouble())]]);
      if (box == null || box.height < 3) continue;
      // The finder marks the core of a line: grow it back to its full size.
      final grow = box.width * box.height * 1.5 / (box.width + box.height);
      found.add(TextLine(box.x * scale, box.y * scale, (box.width + grow) * scale, (box.height + grow) * scale, box.angle));
    }

    // Short words can come back a quarter turn off: the long lines decide.
    var sin = 0.0;
    var cos = 0.0;
    for (final l in found.where((l) => l.width > 3 * l.height)) {
      sin += l.width * math.sin(2 * l.angle);
      cos += l.width * math.cos(2 * l.angle);
    }
    final way = math.atan2(sin, cos) / 2;
    return [
      for (final l in found)
        if (math.cos(l.angle - way).abs() < .7)
          TextLine(l.x, l.y, l.height, l.width, _near(l.angle + math.pi / 2, way))
        else
          TextLine(l.x, l.y, l.width, l.height, _near(l.angle, way)),
    ];
  }

  /// [angle] or its opposite, whichever is closer to [way].
  static double _near(double angle, double way) => way + (angle - way + math.pi / 2) % math.pi - math.pi / 2;

  /// The smallest box around [points].
  static TextLine? _box(List<(double, double)> points) {
    final hull = _hull(points);
    if (hull.length < 3) return null;
    TextLine? best;
    for (var i = 0; i < hull.length; i++) {
      final (ax, ay) = hull[i];
      final (bx, by) = hull[(i + 1) % hull.length];
      final a = math.atan2(by - ay, bx - ax);
      final c = math.cos(a);
      final s = math.sin(a);
      var l = double.infinity;
      var r = double.negativeInfinity;
      var t = double.infinity;
      var b = double.negativeInfinity;
      for (final (x, y) in hull) {
        final u = x * c + y * s;
        final v = y * c - x * s;
        l = math.min(l, u);
        r = math.max(r, u);
        t = math.min(t, v);
        b = math.max(b, v);
      }
      if (best != null && (r - l) * (b - t) >= best.width * best.height) continue;
      final u = (l + r) / 2;
      final v = (t + b) / 2;
      final x = u * c - v * s;
      final y = u * s + v * c;
      best = r - l >= b - t ? TextLine(x, y, r - l, b - t, a) : TextLine(x, y, b - t, r - l, a + math.pi / 2);
    }
    return best;
  }

  static List<(double, double)> _hull(List<(double, double)> points) {
    final p = [...points]..sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
    List<(double, double)> half(Iterable<(double, double)> from) {
      final out = <(double, double)>[];
      for (final q in from) {
        while (out.length > 1) {
          final a = out[out.length - 2];
          final b = out.last;
          if ((b.$1 - a.$1) * (q.$2 - a.$2) - (b.$2 - a.$2) * (q.$1 - a.$1) > 0) break;
          out.removeLast();
        }
        out.add(q);
      }
      return out..removeLast();
    }

    return p.length < 3 ? p : [...half(p), ...half(p.reversed)];
  }

  /// How much of the reader's width [line] takes.
  static int _readSize(TextLine line) => (line.width * readHeight / math.max(1, line.height)).round().clamp(16, readWidth);

  /// [line] cut out of [photo], level, as the reader wants it.
  static Float32List readInput(Pixels photo, TextLine line) {
    final w = _readSize(line);
    final out = Float32List(readWidth * readHeight * 3);
    final c = math.cos(line.angle);
    final s = math.sin(line.angle);
    // Big print: look at several dots for each one, or thin strokes break up.
    final n = (line.height / readHeight).round().clamp(1, 3);
    final data = photo.rgba;
    for (var y = 0; y < readHeight; y++) {
      for (var x = 0; x < w; x++) {
        var r = 0.0;
        var g = 0.0;
        var b = 0.0;
        for (var k = 0; k < n * n; k++) {
          final u = ((x + (k % n + .5) / n) / w - .5) * line.width;
          final v = ((y + (k ~/ n + .5) / n) / readHeight - .5) * line.height;
          final px = (line.x + c * u - s * v - .5).clamp(0.0, photo.width - 1.0);
          final py = (line.y + s * u + c * v - .5).clamp(0.0, photo.height - 1.0);
          final x0 = px.floor();
          final y0 = py.floor();
          final x1 = math.min(x0 + 1, photo.width - 1);
          final y1 = math.min(y0 + 1, photo.height - 1);
          final fx = px - x0;
          final fy = py - y0;
          final i00 = (y0 * photo.width + x0) * 4;
          final i01 = (y0 * photo.width + x1) * 4;
          final i10 = (y1 * photo.width + x0) * 4;
          final i11 = (y1 * photo.width + x1) * 4;
          double mix(int o) => (data[i00 + o] * (1 - fx) + data[i01 + o] * fx) * (1 - fy) + (data[i10 + o] * (1 - fx) + data[i11 + o] * fx) * fy;
          r += mix(0);
          g += mix(1);
          b += mix(2);
        }
        final o = (y * readWidth + x) * 3;
        final t = 127.5 * n * n;
        out[o] = b / t - 1;
        out[o + 1] = g / t - 1;
        out[o + 2] = r / t - 1;
      }
    }
    return out;
  }

  /// The reader's [scores] (a row for each step along the line) as characters,
  /// left to right. [alphabet] starts at 1: 0 means nothing new.
  static List<Glyph> glyphs(Float32List scores, List<String> alphabet, TextLine line) {
    final wide = alphabet.length + 2; // nothing, the alphabet, a space
    final steps = scores.length ~/ wide;
    final used = _readSize(line) / readWidth;
    final out = <Glyph>[];
    var last = 0;
    for (var t = 0; t < steps; t++) {
      var k = 0;
      for (var i = 1; i < wide; i++) {
        if (scores[t * wide + i] > scores[t * wide + k]) k = i;
      }
      final at = (t + .5) / steps / used;
      if (k != 0 && k != last && at <= 1.1) out.add((char: k > alphabet.length ? ' ' : alphabet[k - 1], at: math.min(1, at), sure: scores[t * wide + k]));
      last = k;
    }
    return out;
  }

  static final _digit = RegExp('[0-9\u0660-\u0669]');
  static final _eastern = RegExp('[\u0660-\u0669]');
  static final _mark = RegExp('[.,\u060c\u066b]');
  static final _letter = RegExp('[\u0620-\u065f\u066e-\u06d3]');

  static double sureness(List<Glyph> g) => g.isEmpty ? 0 : g.fold<double>(0, (t, x) => t + x.sure) / g.length;

  /// The words of a [line] that was read as [glyphs]. [look] reads a part of a
  /// line: digits between Arabic letters come out better on their own.
  static List<LabelWord> words(TextLine line, List<Glyph> glyphs, List<Glyph> Function(TextLine part) look) {
    final out = <LabelWord>[];
    final edge = .35 * line.height / line.width;
    void put(String text, double from, double to, {bool sure = true}) {
      final l = line.at(math.max(0, from - edge));
      final r = line.at(math.min(1, to + edge));
      out.add(LabelWord(text, l.$1, l.$2, r.$1, r.$2, line.height * .75, sure: sure));
    }

    final arabic = glyphs.any((g) => _letter.hasMatch(g.char));
    final rest = <Glyph>[];
    for (var i = 0; i < glyphs.length; i++) {
      if (!arabic || !_digit.hasMatch(glyphs[i].char)) {
        rest.add(glyphs[i]);
        continue;
      }
      var j = i;
      while (j + 1 < glyphs.length && (_digit.hasMatch(glyphs[j + 1].char) || _mark.hasMatch(glyphs[j + 1].char))) {
        j++;
      }
      final inLine = glyphs.sublist(i, j + 1);
      final number = _number(line, inLine, look);
      if (number != null) put(number.$1, inLine.first.at, inLine.last.at, sure: number.$2);
      rest.add((char: ' ', at: inLine.first.at, sure: 1));
      i = j;
    }

    var word = <Glyph>[];
    for (final g in <Glyph>[...rest, (char: ' ', at: 1, sure: 1)]) {
      if (g.char != ' ') {
        word.add(g);
        continue;
      }
      if (word.isNotEmpty) {
        final text = word.map((g) => g.char).join();
        final digits = word.where((g) => _digit.hasMatch(g.char));
        // The reader goes left to right; Arabic is written the other way.
        put(
          digits.isNotEmpty ? _western(text) : (_letter.hasMatch(text) ? text.split('').reversed.join() : text),
          word.first.at,
          word.last.at,
          sure: digits.every((g) => g.sure > .7 && !_eastern.hasMatch(g.char)),
        );
      }
      word = [];
    }
    return out;
  }

  /// The number that [inLine] stands for, and whether two readings agree.
  static (String, bool)? _number(TextLine line, List<Glyph> inLine, List<Glyph> Function(TextLine part) look) {
    List<Glyph> cut(double margin) {
      final m = margin * line.height / line.width;
      final g = look(line.part(math.max(0, inLine.first.at - m), math.min(1, inLine.last.at + m))).where((g) => _digit.hasMatch(g.char) || _mark.hasMatch(g.char)).toList();
      while (g.isNotEmpty && !_digit.hasMatch(g.first.char)) {
        g.removeAt(0);
      }
      while (g.isNotEmpty && !_digit.hasMatch(g.last.char)) {
        g.removeLast();
      }
      return g;
    }

    String text(List<Glyph> g) => _western(g.map((g) => g.char).join());
    bool clear(List<Glyph> g, double at) => g.where((g) => _digit.hasMatch(g.char)).every((g) => g.sure > at);
    final wide = cut(.8);
    if (wide.any((g) => _eastern.hasMatch(g.char))) {
      // Eastern digits read better with the line around them, but never well
      // enough to go unchecked. A mark at the end means the decimals were lost.
      if (_mark.hasMatch(inLine.last.char) || !clear(inLine, .5)) return null;
      return (text(inLine), false);
    }
    if (wide.isEmpty || !clear(wide, .5)) return null;
    return (text(wide), clear(wide, .7) && text(cut(.5)) == text(wide));
  }

  static String _western(String s) => String.fromCharCodes([
        for (final c in s.codeUnits)
          if (c >= 0x660 && c <= 0x669) c - 0x660 + 0x30 else if (c == 0x66b || c == 0x60c) 0x2e else c,
      ]);
}

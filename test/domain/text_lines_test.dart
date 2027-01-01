import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/domain/label/text_lines.dart';

/// Glyphs spread evenly over a line, left to right.
List<Glyph> read(String text, {double sure = .95}) => [
      for (final (i, c) in text.split('').indexed) (char: c, at: (i + .5) / text.length, sure: sure),
    ];

/// The finder's picture with one bar of text on it.
Float32List bar(double cx, double cy, double w, double h, double angle, {int side = 200}) {
  final map = Float32List(side * side);
  for (var y = 0; y < side; y++) {
    for (var x = 0; x < side; x++) {
      final u = (x - cx) * math.cos(angle) + (y - cy) * math.sin(angle);
      final v = (y - cy) * math.cos(angle) - (x - cx) * math.sin(angle);
      if (u.abs() <= w / 2 && v.abs() <= h / 2) map[y * side + x] = .9;
    }
  }
  return map;
}

void main() {
  const line = TextLine(100, 50, 200, 20, 0);
  List<Glyph> none(TextLine _) => const [];

  group('lines', () {
    for (final degrees in [0, 20, -35]) {
      test('finds a line tilted by $degrees°', () {
        final angle = degrees * math.pi / 180;
        final l = TextLines.lines(bar(100, 90, 120, 12, angle), 400, 400, side: 200).single;
        expect(l.x, closeTo(200, 3));
        expect(l.y, closeTo(180, 3));
        expect(l.angle, closeTo(angle, .03));
        // Grown from the core of the line, and back at the photo's size.
        expect(l.width, closeTo(2 * (120 + 1.5 * 120 * 12 / 132), 8));
        expect(l.height, closeTo(2 * (12 + 1.5 * 120 * 12 / 132), 8));
      });
    }

    test('a short word follows the long lines', () {
      final map = bar(100, 50, 140, 10, 0);
      final word = bar(100, 120, 10, 14, 0);
      for (var i = 0; i < map.length; i++) {
        map[i] = math.max(map[i], word[i]);
      }
      for (final l in TextLines.lines(map, 200, 200, side: 200)) {
        expect(math.cos(l.angle).abs(), greaterThan(.99));
      }
    });

    test('leaves faint marks out', () {
      final map = bar(100, 90, 120, 12, 0);
      for (var i = 0; i < map.length; i++) {
        map[i] *= .5;
      }
      expect(TextLines.lines(map, 200, 200, side: 200), isEmpty);
    });
  });

  test('a line is cut out level, and turned over on request', () {
    // Left half black, right half white.
    final rgba = Uint8List(100 * 40 * 4);
    for (var i = 0; i < 100 * 40; i++) {
      rgba.fillRange(i * 4, i * 4 + 4, i % 100 < 50 ? 0 : 255);
    }
    const l = TextLine(50, 20, 80, 20, 0);
    double at(Float32List v, int x) => v[(24 * TextLines.readWidth + x) * 3];
    final up = TextLines.readInput(Pixels(rgba, 100, 40), l);
    final down = TextLines.readInput(Pixels(rgba, 100, 40), l.upsideDown);
    expect([at(up, 20), at(up, 170)], [-1, 1]);
    expect([at(down, 20), at(down, 170)], [1, -1]);
  });

  test('scores become characters, without repeats and blanks', () {
    const letters = ['a', 'b'];
    final best = [0, 1, 1, 0, 1, 2, 3, 2];
    final scores = Float32List(best.length * 4);
    for (final (t, k) in best.indexed) {
      scores[t * 4 + k] = .9;
    }
    // Wide enough to fill the reader.
    final g = TextLines.glyphs(scores, letters, const TextLine(0, 0, 1000, 10, 0));
    expect(g.map((g) => g.char).join(), 'aab b');
  });

  group('words', () {
    test('Arabic is turned the right way round', () {
      final w = TextLines.words(line, read('نوهدلا'), none).single;
      expect(w.text, 'الدهون');
      expect(w.sure, isTrue);
    });

    test('a number beside Arabic is read again on its own', () {
      final w = TextLines.words(line, read('غ 11,5'), (_) => read('11,6'));
      expect(w.map((w) => w.text), ['11,6', 'غ']);
      expect(w.first.sure, isTrue);
      expect(w.first.lx, greaterThan(w.last.lx));
    });

    test('two readings that differ leave a doubt', () {
      var looks = 0;
      final w = TextLines.words(line, read('غ 32,5'), (_) => read(looks++ == 0 ? '432,5' : '32,5'));
      expect(w.first.sure, isFalse);
    });

    test('a number nobody can read is left out', () {
      expect(TextLines.words(line, read('غ 7'), none).map((w) => w.text), ['غ']);
      expect(TextLines.words(line, read('غ 7'), (_) => read('7', sure: .4)).map((w) => w.text), ['غ']);
    });

    test('Eastern digits become ours, and always need a check', () {
      final w = TextLines.words(line, read('غ ٢٢٫٥'), (_) => read('٢٢٫٥'));
      expect(w.first.text, '22.5');
      expect(w.first.sure, isFalse);
      final alone = TextLines.words(line, read('٤٨٥'), none).single;
      expect(alone.text, '485');
      expect(alone.sure, isFalse);
    });

    test('Eastern digits that lost their decimals are left out', () {
      expect(TextLines.words(line, read('غ ٢٢،'), (_) => read('٢٢')).map((w) => w.text), ['غ']);
    });

    test('a line in Latin letters stays as it is', () {
      expect(TextLines.words(line, read('Fat 3,2 g'), none).map((w) => w.text), ['Fat', '3,2', 'g']);
    });
  });
}

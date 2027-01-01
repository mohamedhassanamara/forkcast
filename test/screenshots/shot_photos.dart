// The two pictures the photo screens show in screenshots, drawn with the app's
// own art: a breakfast and the back of a granola pack. What the app finds in
// them is real. Food: PE-Core S on `breakfastPhoto`. Label: Apple's text reader
// on `labelPhoto`, saved as test/fixtures/labels/shot_granola.json.
// PHOTOS_DIR=/path writes both, to repeat that after changing a picture.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/services/dish_recognizer.dart';
import 'package:forkcast/data/services/label_reader.dart';
import 'package:forkcast/domain/label/label_parser.dart';
import 'package:forkcast/domain/photo/dish_guess.dart';
import 'package:material_ui/material_ui.dart';

/// Where PE-Core S found each food, and what it took it for.
const _found = [
  (PhotoArea(0, .183, .338, .633), {'Fried egg': .78, 'Boiled egg': .16}),
  (PhotoArea(.505, 0, 1, .66), {'Avocado': .99}),
  (PhotoArea(.331, .55, .669, 1), {'Tomato': .5, 'Persimmon': .09}),
];

/// Answers the camera with [photo] and the recognizers with what they found.
class PhotoStandIn implements PhotoSource, DishRecognizer, LabelReader {
  PhotoStandIn(this.photo);
  final Uint8List photo;

  late final overrides = [
    photoSourceProvider.overrideWithValue(this),
    dishRecognizerProvider.overrideWithValue(this),
    labelReaderProvider.overrideWithValue(this),
  ];

  @override
  Future<Uint8List?> take({required bool camera, double side = 0}) async => photo;

  @override
  Future<List<FoodSpot>> recognize(Uint8List photo) async {
    final index = PhotoIndex.parse(File('assets/ml/photo_foods.json').readAsStringSync(), File('assets/ml/photo_foods.bin').readAsBytesSync().buffer.asInt8List());
    final labels = {for (final l in index.foods) l.name: l};
    return [
      for (final (area, guesses) in _found) FoodSpot([for (final g in guesses.entries) DishGuess(labels[g.key]!, g.value)], area),
    ];
  }

  @override
  Future<LabelRead?> read(Uint8List photo) async =>
      parseLabel([for (final w in jsonDecode(File('test/fixtures/labels/shot_granola.json').readAsStringSync()) as List) LabelWord.of(w as List)]);
}

const breakfast = [
  (FoodArt.egg, Rect.fromLTWH(60, 60, 400, 400)),
  (FoodArt.avocado, Rect.fromLTWH(560, 40, 410, 410)),
  (FoodArt.tomato, Rect.fromLTWH(330, 420, 330, 330)),
];

Future<Uint8List> breakfastPhoto(WidgetTester t) => _png(t, const Size(1024, 768), (c, size) {
      c.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFE9D6BE));
      final grain = Paint()
        ..color = const Color(0x14804A1E)
        ..strokeWidth = 3;
      for (var y = 128.0; y < size.height; y += 128) {
        c.drawLine(Offset(0, y), Offset(size.width, y), grain);
      }
      for (final (art, at) in breakfast) {
        c
          ..drawOval(
            Rect.fromCenter(center: at.center.translate(0, at.height * .36), width: at.width * .8, height: at.height * .26),
            Paint()
              ..color = const Color(0x40502A10)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
          )
          ..save()
          ..translate(at.left, at.top);
        FoodPainter(art).paint(c, at.size);
        c.restore();
      }
    });

const _label = [
  ('Nutrition', 'per 100 g'),
  ('Energy', '1790 kJ / 428 kcal'),
  ('Fat', '14 g'),
  ('of which saturates', '2.1 g'),
  ('Carbohydrate', '61 g'),
  ('of which sugars', '17 g'),
  ('Fibre', '7.5 g'),
  ('Protein', '10 g'),
  ('Salt', '0.25 g'),
];

Future<Uint8List> labelPhoto(WidgetTester t) => _png(t, const Size(1400, 700), (c, size) {
      c
        ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFF3F7D5B))
        ..translate(size.width / 2, size.height / 2)
        ..rotate(-.035)
        ..translate(-size.width / 2, -size.height / 2);
      const card = Rect.fromLTWH(230, 40, 940, 620);
      c.drawRRect(RRect.fromRectAndRadius(card, const Radius.circular(18)), Paint()..color = const Color(0xFFFDFBF6));
      for (final (i, (name, value)) in _label.indexed) {
        final y = card.top + 14 + i * 66.0;
        final style = TextStyle(fontFamily: 'Roboto', fontSize: 40, color: const Color(0xFF1B1B1B), fontWeight: i < 2 ? FontWeight.w700 : FontWeight.w400);
        final left = TextPainter(text: TextSpan(text: name, style: style), textDirection: TextDirection.ltr)..layout();
        final right = TextPainter(text: TextSpan(text: value, style: style), textDirection: TextDirection.ltr)..layout();
        left.paint(c, Offset(card.left + (name.startsWith('of') ? 70 : 36), y));
        right.paint(c, Offset(card.right - 36 - right.width, y));
        if (i > 0) c.drawLine(Offset(card.left + 36, y - 6), Offset(card.right - 36, y - 6), Paint()..color = const Color(0xFF9A9A9A)..strokeWidth = 2);
      }
    });

Future<Uint8List> _png(WidgetTester t, Size size, void Function(Canvas, Size) draw) async => (await t.runAsync(() async {
      final r = ui.PictureRecorder();
      draw(Canvas(r), size);
      final image = await r.endRecording().toImage(size.width.round(), size.height.round());
      return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    }))!;

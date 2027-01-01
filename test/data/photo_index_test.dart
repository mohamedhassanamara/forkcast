import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/bootstrap.dart';
import 'package:forkcast/data/services/dish_recognizer.dart';
import 'package:forkcast/domain/engine/gap_fixer.dart';
import 'package:forkcast/domain/photo/dish_guess.dart';

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final foods = ((jsonDecode(foodsJson()) as Map<String, dynamic>)['foods'] as List<dynamic>).cast<Map<String, dynamic>>();
  final index = PhotoIndex.parse(File('assets/ml/photo_foods.json').readAsStringSync(), File('assets/ml/photo_foods.bin').readAsBytesSync().buffer.asInt8List());

  test('every name leads to a bundled food and appears once', () {
    final refs = {for (final f in foods) f['source_ref']: f['name'] as String};
    for (final l in index.foods) {
      expect(refs, contains(l.foodRef), reason: l.name);
    }
    expect({for (final l in index.foods) l.name.toLowerCase()}, hasLength(index.foods.length));
    String foodOf(String name) => refs[index.foods.firstWhere((l) => l.name == name).foodRef]!;
    expect(foodOf('Orange'), 'Orange');
    expect(foodOf('Green olives'), 'Green olives');
    expect(foodOf('Lasagne'), 'Lasagna with meat');
    expect(index.foods.firstWhere((l) => l.name == 'Shakshouka').standIn, isTrue);
  });

  test('knows everyday foods, not only dishes', () {
    final names = {for (final l in index.foods) l.name};
    expect(
      names,
      containsAll([
        'Orange', 'Apple', 'Banana', 'Green olives', 'Yellow rice', 'White rice', 'Cheese pizza', 'Tomato', 'Cucumber', 'Boiled egg', //
        'Chicken breast', 'Steak', 'Yogurt', 'White bread', 'Dates', 'Avocado', 'Coffee', 'Couscous', 'Lentils', 'French fries',
      ]),
    );
  });

  test('ranks by the best wording of each food', () {
    final i = PhotoIndex.parse(
      '{"dim":2,"step":0.01,"scale":10,"rare":1,"foods":[["A","a"],["B","b",1],["C","c"]],"words":[0,1,1,2]}',
      Int8List.fromList([50, 0, -100, 0, 100, 0, 0, 100]),
    );
    final r = i.rank([1, 0], limit: 2);
    expect(r.map((g) => g.label.name), ['B', 'A']);
    expect(r.first.label.standIn, isTrue);
    expect(r.first.confidence, closeTo(.9933, .001));
    final close = PhotoIndex.parse('{"dim":2,"step":0.01,"scale":10,"rare":1,"foods":[["Rare","r",2],["Common","c"]],"words":[0,1]}', Int8List.fromList([95, 0, 90, 0]));
    expect(close.rank([1, 0]).first.label.name, 'Common');
    expect(() => i.rank([1, 0, 0]), throwsArgumentError);
    expect(() => PhotoIndex.parse('{"dim":2,"step":1,"scale":1,"rare":1,"foods":[["A","a"]],"words":[0]}', Int8List(3)), throwsFormatException);
  });

  group('several foods', () {
    final three = PhotoIndex.parse('{"dim":4,"step":0.01,"scale":40,"rare":0,"foods":[["A","a"],["B","b"],["C","c"]],"words":[0,1,2]}', Int8List.fromList([100, 0, 0, 0, 0, 100, 0, 0, 0, 0, 100, 0]));
    const left = PhotoArea(0, 0, .4, 1);
    const leftToo = PhotoArea(.1, 0, .5, 1);
    const right = PhotoArea(.6, 0, 1, 1);
    List<String> names(List<FoodSpot> s) => [for (final f in s) f.guesses.first.label.name];

    test('one spot for each food, the clearest first', () {
      final s = three.spots([[.5, .5, 0, 0], [.9, 0, 0, 0], [.85, 0, 0, 0], [0, .95, 0, 0]], const [PhotoArea.whole, left, leftToo, right]);
      expect(names(s), ['B', 'A']);
      expect(s.first.area, right);
    });

    test('the same food twice, or something that is no food, is not a second one', () {
      expect(three.spots([[.9, 0, 0, 0], [.9, 0, 0, 0], [.88, 0, 0, 0], [.86, .9, 0, 0]], const [PhotoArea.whole, left, leftToo, right]), hasLength(1));
      final s = three.spots([[.9, 0, 0, 0], [.9, 0, 0, 0], [.9, 0, 0, 0], [0, .6, 0, 0]], const [PhotoArea.whole, left, leftToo, right]);
      expect(names(s), ['A']);
      expect(s.single.area, PhotoArea.whole);
    });

    test('the squares cover the photo and stay inside it', () {
      for (final (w, h) in const [(1024, 768), (768, 1024), (1024, 300), (500, 500)]) {
        final all = photoAreas(w, h);
        expect(all.length, lessThan(90));
        for (final a in all.skip(1)) {
          expect(a.left >= -1e-9 && a.top >= -1e-9 && a.right <= 1 + 1e-9 && a.bottom <= 1 + 1e-9, isTrue);
          expect((a.right - a.left) * w, closeTo((a.bottom - a.top) * h, .01));
        }
      }
    });
  });

  test('prepared dishes are never offered to fill a nutrient gap', () {
    expect(GapFixer.eligibleGroups, isNot(contains('dish')));
    expect(foods.where((f) => f['group'] == 'dish').length, greaterThan(400));
  });

  test('an older install gets only the foods it lacks and keeps its own', () async {
    expect(foods, hasLength(bundledFoods));
    final (db, repo) = await seededDb();
    addTearDown(db.close);
    final pizza = (await repo.search('Pizza, pepperoni')).first;
    final rice = (await repo.search('White rice, cooked')).first;
    await (db.delete(db.foodNutrients)..where((t) => t.foodId.equals(pizza.id))).go();
    await (db.delete(db.foodPortions)..where((t) => t.foodId.equals(pizza.id))).go();
    await (db.delete(db.foods)..where((t) => t.id.equals(pizza.id))).go();
    expect(await repo.countVerified(), bundledFoods - 1);

    await ensureFoodDb(db, repo: repo);
    expect(await repo.countVerified(), bundledFoods);
    final again = (await repo.search('Pizza, pepperoni')).first;
    expect(again.name, 'Pizza, pepperoni');
    expect(again.kcalPer100, 282);
    expect((await repo.search('White rice, cooked')).first.id, rice.id);
    expect(await repo.seedFromJson(foodsJson()), 0);
  });

  test('a photo becomes RGB bytes, rows first', () async {
    final rec = ui.PictureRecorder();
    ui.Canvas(rec)
      ..drawRect(const ui.Rect.fromLTWH(0, 0, 80, 20), ui.Paint()..color = const ui.Color(0xFFFF0000))
      ..drawRect(const ui.Rect.fromLTWH(0, 20, 80, 20), ui.Paint()..color = const ui.Color(0xFF0000FF));
    final png = (await (await rec.endRecording().toImage(80, 40)).toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    final (pictures, areas) = await rgbSquares(png, 8);
    expect(pictures, hasLength(areas.length));
    final rgb = pictures.first;
    expect(rgb, hasLength(8 * 8 * 3));
    expect(rgb.sublist(0, 3), Uint8List.fromList([255, 0, 0]));
    expect(rgb.sublist(rgb.length - 3), Uint8List.fromList([0, 0, 255]));
  });
}

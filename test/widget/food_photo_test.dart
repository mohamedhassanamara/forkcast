import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/data/services/dish_recognizer.dart';
import 'package:forkcast/domain/photo/dish_guess.dart';
import 'package:forkcast/features/log/log_screen.dart';
import 'package:forkcast/features/photo/food_photo_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_helpers.dart';

final _png = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

class _Photos implements PhotoSource {
  _Photos(this.answer);
  final Future<Uint8List?> Function() answer;
  final asked = <bool>[];
  @override
  Future<Uint8List?> take({required bool camera, double side = 0}) {
    asked.add(camera);
    return answer();
  }
}

class _Model implements DishRecognizer {
  _Model(this.dishes, [this.more = const []]);
  final List<Map<String, double>> more;

  /// Null: the model fails.
  final Map<String, double>? dishes;
  static final _labels = {for (final l in PhotoIndex.parse(File('assets/ml/photo_foods.json').readAsStringSync(), File('assets/ml/photo_foods.bin').readAsBytesSync().buffer.asInt8List()).foods) l.name: l};
  @override
  Future<List<FoodSpot>> recognize(Uint8List photo) async => [
        for (final d in [dishes ?? (throw StateError('no model')), ...more])
          FoodSpot([for (final e in d.entries) DishGuess(_labels[e.key]!, e.value)], more.isEmpty ? PhotoArea.whole : const PhotoArea(0, 0, .5, .5)),
      ];
}

void main() {
  Future<(TestApp, _Photos)> start(WidgetTester tester, Map<String, double>? dishes, {Future<Uint8List?> Function()? photo, String from = 'photo-camera', List<Map<String, double>> more = const []}) async {
    final photos = _Photos(photo ?? () async => _png);
    final app = await pumpForkcast(tester, overrides: [
      photoSourceProvider.overrideWithValue(photos),
      dishRecognizerProvider.overrideWithValue(_Model(dishes, more)),
    ]);
    await tapAndSettle(tester, find.bySemanticsLabel('Add food').first);
    await tapAndSettle(tester, find.text('Photo'));
    await tapAndSettle(tester, find.byKey(Key(from)));
    return (app, photos);
  }

  testWidgets('photo → dish → amount is logged under the name of the dish', (tester) async {
    final (app, photos) = await start(tester, {'Shakshouka': .7, 'Lasagne': .1});
    expect(photos.asked, [true]);
    expect(find.text('Is it one of these?'), findsOneWidget);
    expect(find.textContaining('Closest match: Eggs with tomatoes'), findsOneWidget);
    await tapAndSettle(tester, find.text('Shakshouka'));
    await tapAndSettle(tester, find.byKey(const Key('add-food')));
    expect(find.byType(FoodPhotoScreen), findsNothing);
    expect(find.byType(LogScreen), findsOneWidget);
    final e = (await tester.runAsync(() => app.db.select(app.db.logEntries).get()))!.single;
    expect(e.name, 'Shakshouka');
    expect(e.foodId, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('several foods: correct one, leave one out, add all at once', (tester) async {
    final (app, _) = await start(tester, {'Chickpeas': .7, 'Peanuts': .1}, more: [{'Lemon': .6, 'Orange': .2}, {'Mango': .2, 'Persimmon': .1}]);
    // The picture is decoded outside the test's fake clock.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await settle(tester);
    expect(find.text('3 foods'), findsOneWidget);
    expect(find.textContaining('not sure'), findsOneWidget);

    await tapAndSettle(tester, find.text('Lemon'));
    await tapAndSettle(tester, find.text('Orange'));
    await tester.enterText(find.byKey(const Key('grams-field')), '200');
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('photo-item-done')));
    expect(find.text('Lemon'), findsNothing);
    expect(find.textContaining('200 g'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const ValueKey('photo-tick-Mango')));
    await tester.ensureVisible(find.byKey(const Key('photo-add-all')));
    await settle(tester);
    expect(find.textContaining('Add 2 foods'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('photo-add-all')));
    await settle(tester);
    expect(find.byType(FoodPhotoScreen), findsNothing);
    final rows = (await tester.runAsync(() => app.db.select(app.db.logEntries).get()))!;
    expect({for (final e in rows) e.name}, {'Chickpeas', 'Orange'});
    expect(rows.firstWhere((e) => e.name == 'Orange').grams, 200);
    expect(tester.takeException(), isNull);
  });

  testWidgets('says so when it is not sure, and a typed name can be created', (tester) async {
    await start(tester, {'Orange': .2}, from: 'photo-library');
    expect(find.text('Not sure about this one'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('photo-search')), 'bsisa');
    await settle(tester);
    expect(find.byKey(const Key('photo-create')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('typing works when the photo cannot be read', (tester) async {
    await start(tester, null);
    expect(find.text('What is it?'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('photo-search')), 'banana');
    await settle(tester);
    expect(find.byType(FoodHitTile), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no permission explains itself, cancelling stays put', (tester) async {
    await start(tester, {}, photo: () => throw PlatformException(code: 'camera_access_denied'));
    expect(find.textContaining('Allow the camera for Forkcast'), findsOneWidget);
    expect(find.byType(FoodPhotoScreen), findsNothing);
  });
}

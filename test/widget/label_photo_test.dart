import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/services/dish_recognizer.dart';
import 'package:forkcast/data/services/label_reader.dart';
import 'package:forkcast/domain/label/label_parser.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/foods/custom_food_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_helpers.dart';

final _png = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

class _Photos implements PhotoSource {
  double? side;
  @override
  Future<Uint8List?> take({required bool camera, double side = 0}) async {
    this.side = side;
    return _png;
  }
}

class _Reader implements LabelReader {
  _Reader(this.answer);
  final LabelRead? Function() answer;
  @override
  Future<LabelRead?> read(Uint8List photo) async => answer();
}

List<Object?> _words(String name) => jsonDecode(File('test/fixtures/labels/$name.json').readAsStringSync()) as List;

final form = find.descendant(of: find.byType(CustomFoodScreen), matching: find.byType(Scrollable)).first;

void main() {
  Future<(TestApp, _Photos)> start(WidgetTester tester, LabelRead? Function() answer) async {
    final photos = _Photos();
    final app = await pumpForkcast(tester, overrides: [photoSourceProvider.overrideWithValue(photos), labelReaderProvider.overrideWithValue(_Reader(answer))]);
    await tapAndSettle(tester, find.bySemanticsLabel('Add food').first);
    await tapAndSettle(tester, find.text('New food').last);
    await tapAndSettle(tester, find.byKey(const Key('label-read')));
    await tapAndSettle(tester, find.byKey(const Key('photo-camera')));
    return (app, photos);
  }

  testWidgets('label photo fills the form; nothing is saved until Save', (tester) async {
    final (app, photos) = await start(tester, () => parseLabel([for (final w in _words('fr_two_columns.latin')) LabelWord.of(w! as List)]));
    expect(photos.side, DeviceLabelReader.side);
    expect(find.text('Compare with the label'), findsOneWidget);
    expect(await tester.runAsync(() => FoodRepository(app.db).search('petit beurre maison')), isEmpty);
    final name = find.byKey(const Key('food-name'));
    await tester.scrollUntilVisible(name, 200, scrollable: form);
    await tester.enterText(name, 'Petit beurre maison');
    await tapAndSettle(tester, find.byKey(const Key('food-save')));
    final foods = FoodRepository(app.db);
    final hit = (await tester.runAsync(() => foods.search('petit beurre maison')))!.first;
    final per100 = (await tester.runAsync(() => foods.per100(hit.id)))!;
    expect((per100[NutrientKeys.energy], per100[NutrientKeys.fat], per100[NutrientKeys.carbs]), (489, 22.5, 67.1));
    expect(per100[NutrientKeys.calcium], isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a doubtful value is marked until it is edited', (tester) async {
    await start(tester, () => const LabelRead(nutrients: {NutrientKeys.energy: 100, NutrientKeys.fat: 64}, perServing: false, servingG: null, check: {NutrientKeys.fat}, notes: []));
    expect(find.text('Check the marked value'), findsOneWidget);
    final fat = find.byKey(const Key('nutrient-${NutrientKeys.fat}'));
    await tester.scrollUntilVisible(fat, 200, scrollable: form);
    expect(find.byIcon(FcIcons.warning), findsOneWidget);
    await tester.enterText(fat, '6.4');
    await settle(tester);
    expect(find.byIcon(FcIcons.warning), findsNothing);
  });

  testWidgets('no table: says so and leaves the form alone', (tester) async {
    await start(tester, () => null);
    expect(find.textContaining('couldn’t find a nutrition table'), findsOneWidget);
    expect(find.text('Photograph the label'), findsOneWidget);
  });

  testWidgets('a reader that fails does not break the form', (tester) async {
    await start(tester, () => throw MissingPluginException());
    expect(find.textContaining('couldn’t find a nutrition table'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic is tried only when the first look finds too little', (tester) async {
    final asked = <bool>[];
    void answer(String latin) => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('forkcast/label'), (call) async {
          final arabic = (call.arguments as Map)['arabic'] as bool;
          asked.add(arabic);
          return _words(arabic ? 'arabic.arabic' : latin);
        });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('forkcast/label'), null));
    answer('italian.latin');
    final asArabic = <Uint8List>[];
    Future<List<LabelWord>> arabic(Uint8List photo) async {
      asArabic.add(photo);
      return [for (final w in _words('arabic.arabic')) LabelWord.of(w! as List<Object?>)];
    }

    // iPhones read Arabic themselves; on Android it is a reader of our own.
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final iphone = DeviceLabelReader();
    debugDefaultTargetPlatformOverride = null;
    expect((await iphone.read(_png))!.nutrients[NutrientKeys.energy], 359);
    expect(asked, [false]);
    answer('arabic.latin');
    expect((await iphone.read(_png))!.nutrients[NutrientKeys.protein], 12);
    expect(asked, [false, false, true]);
    expect((await DeviceLabelReader(arabic: arabic).read(_png))!.nutrients[NutrientKeys.protein], 12);
    expect(asked, [false, false, true, false]);
    expect(asArabic, hasLength(1));
    // What the first look found still counts when the second one fails.
    final broken = DeviceLabelReader(arabic: (_) => throw StateError('no memory'));
    final first = parseLabel([for (final w in _words('arabic.latin')) LabelWord.of(w! as List<Object?>)]);
    if (first == null) {
      await expectLater(broken.read(_png), throwsStateError);
    } else {
      expect((await broken.read(_png))!.nutrients, first.nutrients);
    }
  });
}

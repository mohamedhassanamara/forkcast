import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/services/backup_service.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/foods/custom_food_screen.dart';
import 'package:forkcast/features/log/log_screen.dart';
import 'package:forkcast/features/today/today_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import 'widget_helpers.dart';

void main() {
  FoodLook shown(WidgetTester t, Finder inside) => t.widget<FoodGlyph>(find.descendant(of: inside, matching: find.byType(FoodGlyph)).first).art;
  final button = find.byKey(const Key('food-icon'));

  Future<void> open(WidgetTester tester, Widget page) async {
    Navigator.of(tester.element(find.byType(TodayScreen))).push(MaterialPageRoute<void>(builder: (_) => page));
    await settle(tester);
  }

  testWidgets('the app guesses the icon, a picked one wins and shows wherever the food does', (tester) async {
    final app = await pumpForkcast(tester);
    final foods = FoodRepository(app.db);
    await open(tester, const CustomFoodScreen());
    expect(shown(tester, button), FoodArt.dish);
    await tester.enterText(find.byKey(const Key('food-name')), 'Lemon chicken');
    await settle(tester);
    expect(shown(tester, button), FoodArt.drumstick, reason: 'follows the name while typing');

    await tapAndSettle(tester, button);
    await tester.ensureVisible(find.byKey(const Key('icon-stew')));
    await tapAndSettle(tester, find.byKey(const Key('icon-stew')));
    expect(shown(tester, button), FoodArt.stew);
    await tester.enterText(find.byKey(const Key('food-name')), 'Lemon pasta');
    await tester.ensureVisible(find.byKey(const Key('nutrient-energy_kcal')));
    await tester.enterText(find.byKey(const Key('nutrient-energy_kcal')), '120');
    await settle(tester);
    expect(shown(tester, button), FoodArt.stew, reason: 'a picked icon stays when the name changes');
    await tapAndSettle(tester, find.byKey(const Key('food-save')));

    final icons = (await tester.runAsync(foods.pickedIcons))!;
    expect(icons.values, ['stew']);
    final id = icons.keys.single;

    // In the list of foods.
    await tapAndSettle(tester, find.bySemanticsLabel('Add food').first);
    await tapAndSettle(tester, find.text('My foods'));
    expect(shown(tester, find.widgetWithText(FoodHitTile, 'Lemon pasta')), FoodArt.stew);
    Navigator.of(tester.element(find.byType(LogScreen))).pop();
    await settle(tester);

    // Back to automatic.
    await open(tester, CustomFoodScreen(foodId: id));
    expect(shown(tester, button), FoodArt.stew);
    await tapAndSettle(tester, button);
    await tapAndSettle(tester, find.byKey(const Key('icon-auto')));
    expect(shown(tester, button), FoodArt.pasta);
    await tapAndSettle(tester, find.byKey(const Key('food-save')));
    expect(await tester.runAsync(foods.pickedIcons), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('juice takes its colour from the name, and another one from the picker', (tester) async {
    final app = await pumpForkcast(tester);
    final foods = FoodRepository(app.db);
    await open(tester, const CustomFoodScreen());
    await tester.enterText(find.byKey(const Key('food-name')), 'Kiwi juice');
    await settle(tester);
    expect(shown(tester, button).key, 'juice:green');

    // One colour: closes at once. Several: stays open to choose.
    await tapAndSettle(tester, button);
    await tapAndSettle(tester, find.byKey(const Key('tint-red')));
    expect(find.text('Choose an icon'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('icon-done')));
    expect(find.text('Choose an icon'), findsNothing);
    expect(shown(tester, button).key, 'juice:red');

    await tester.ensureVisible(find.byKey(const Key('nutrient-energy_kcal')));
    await tester.enterText(find.byKey(const Key('nutrient-energy_kcal')), '45');
    await tapAndSettle(tester, find.byKey(const Key('food-save')));
    final icons = (await tester.runAsync(foods.pickedIcons))!;
    expect(icons.values, ['juice:red']);
    await open(tester, CustomFoodScreen(foodId: icons.keys.single));
    expect(shown(tester, button).key, 'juice:red');
    await tapAndSettle(tester, button);
    await tapAndSettle(tester, find.byKey(const Key('tint-own')));
    expect(shown(tester, button), FoodArt.juice);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the picker fits large text on a narrow phone', (tester) async {
    await pumpForkcast(tester);
    tester.view.physicalSize = Size(320 * tester.view.devicePixelRatio, 640 * tester.view.devicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, const CustomFoodScreen());
    await tester.scrollUntilVisible(button, 100, scrollable: find.byType(Scrollable).last);
    await tapAndSettle(tester, button);
    expect(find.text('Choose an icon'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('icon-iceCream')));
    await tapAndSettle(tester, find.byKey(const Key('icon-iceCream')));
    expect(find.byKey(const Key('icon-done')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('every icon has its own name', () {
    expect({for (final a in FoodArt.values) a.label}, hasLength(FoodArt.values.length));
  });

  test('a picked icon survives a backup, and an unknown one falls back to the guess', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final foods = FoodRepository(db);
    final id = await foods.createFood(name: 'Grandma mix', source: FoodSource.custom, per100: const {NutrientKeys.energy: 100}, icon: 'stew');
    final other = await foods.createFood(name: 'Beef mix', source: FoodSource.custom, per100: const {NutrientKeys.energy: 100}, icon: 'from_a_newer_app');
    final fresh = memoryDb();
    addTearDown(fresh.close);
    await BackupService(fresh).import(await BackupService(db).export());
    final container = ProviderContainer(overrides: [dbProvider.overrideWithValue(fresh)]);
    addTearDown(container.dispose);
    final icons = await container.read(foodIconsProvider.future);
    expect(icons.of('Grandma mix', foodId: id), FoodArt.stew);
    expect(icons.of('Beef mix', foodId: other), FoodArt.steak);
  });
}

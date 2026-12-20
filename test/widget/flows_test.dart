import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/capture/food_json.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/features/today/today_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_helpers.dart';

void main() {
  testWidgets('onboarding happy path ends on Today with a target', (tester) async {
    final app = await pumpForkcast(tester, withProfile: false);
    expect(find.text('Get started'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('onb-next')));
    // Body page: Continue is disabled until birth date, height and weight are valid.
    final next = find.byKey(const Key('onb-next'));
    expect(tester.widget<FcButton>(next).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('onb-height')), '175');
    await tester.enterText(find.byKey(const Key('onb-weight')), '80');
    await tapAndSettle(tester, find.byKey(const Key('onb-birth')));
    await tapAndSettle(tester, find.text('OK'));
    await tester.pump();
    expect(tester.widget<FcButton>(next).onPressed, isNotNull);

    await tapAndSettle(tester, next); // → activity
    await tapAndSettle(tester, next); // → goal
    expect(find.text('Starting target'), findsOneWidget);
    await tapAndSettle(tester, next); // → Apple Health
    await tapAndSettle(tester, next); // → reminders
    await tapAndSettle(tester, next); // → summary
    expect(find.text('Start tracking'), findsOneWidget);
    await tapAndSettle(tester, next);
    await settle(tester, rounds: 10);

    expect(find.byType(TodayScreen), findsOneWidget);
    final profile = await tester.runAsync(() => app.db.select(app.db.userProfiles).getSingle());
    expect(profile!.heightCm, 175);
    final weights = await tester.runAsync(() => app.db.select(app.db.weightEntries).get());
    expect(weights!.single.kg, 80);
  });

  testWidgets('paste → review → save logs the captured items', (tester) async {
    final app = await pumpForkcast(tester);
    const json = '''
{"schema":"forkcast.capture.v1","meal":"lunch","items":[
 {"name":"Grilled chicken breast","quantity":150,"unit":"g","basis":"portion","confidence":0.9,
  "nutrients":{"energy_kcal":248,"protein_g":46.5,"fat_g":5.4,"carbs_g":0}},
 {"name":"White rice, cooked","quantity":180,"unit":"g","basis":"portion","confidence":0.8,
  "nutrients":{"energy_kcal":234,"protein_g":4.9,"fat_g":0.5,"carbs_g":50.4}}
]}''';
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') return {'text': json};
      if (call.method == 'Clipboard.hasStrings') return {'value': true};
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tapAndSettle(tester, find.byKey(const Key('paste-capture')));
    await settle(tester, rounds: 10);

    expect(find.text('Grilled chicken breast'), findsWidgets);
    await tapAndSettle(tester, find.byKey(const Key('capture-save')));
    await settle(tester, rounds: 10);

    final entries = await tester.runAsync(() => LogRepository(app.db).forDay(dayOf(testNow)));
    expect(entries!.length, 2);
    final kcal = entries.fold<double>(0, (a, e) => a + e.kcal);
    expect(kcal, closeTo(248 + 234, 40)); // a verified match may adjust slightly
  });

  testWidgets('logging a food from search adds it to the day', (tester) async {
    final app = await pumpForkcast(tester);
    await tapAndSettle(tester, find.text('Log'));
    await tester.enterText(find.byKey(const Key('food-search')), 'banana');
    await settle(tester);
    final hit = find.textContaining('Banana').first;
    await tapAndSettle(tester, hit);
    await tester.enterText(find.byKey(const Key('grams-field')), '120');
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('add-food')));
    await settle(tester);

    final entries = await tester.runAsync(() => LogRepository(app.db).forDay(dayOf(testNow)));
    expect(entries!.single.grams, 120);
    expect(entries.single.kcal, closeTo(107, 3)); // USDA banana ≈ 89 kcal/100 g
  });

  testWidgets('close day shows the result reveal and stores the closed day', (tester) async {
    final app = await pumpForkcast(tester);
    await tester.runAsync(() async {
      final day = dayOf(testNow);
      final foods = FoodRepository(app.db);
      final log = LogRepository(app.db);
      Future<void> eat(String q, double g, MealSlot slot) async {
        final hit = (await foods.search(q)).first;
        final per100 = await foods.per100(hit.id);
        await log.add(LogDraft(name: hit.name, slot: slot, eatenAt: day.add(const Duration(hours: 9)), grams: g, nutrients: NutrientMath.scalePer100(per100, g), foodId: hit.id));
      }

      await eat('oats', 80, MealSlot.breakfast);
      await eat('chicken breast', 250, MealSlot.lunch);
      await eat('rice cooked', 300, MealSlot.lunch);
      await eat('salmon', 200, MealSlot.dinner);
      await eat('lentils', 250, MealSlot.dinner);
    });
    await settle(tester);
    // Today only refreshes on data changes the app makes; nudge it like the app does.
    final container = ProviderScope.containerOf(tester.element(find.byType(TodayScreen)));
    container.read(appActionsProvider).changed();
    await settle(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('close-day')), 300, scrollable: find.byType(Scrollable).first);
    await tapAndSettle(tester, find.byKey(const Key('close-day')));
    await settle(tester, rounds: 10);

    expect(find.textContaining('XP'), findsWidgets);
    expect(find.textContaining(RegExp('Win|Draw|Loss')), findsWidgets);
    final days = await tester.runAsync(() => app.db.select(app.db.dayStatuses).get());
    expect(days!.any((d) => d.closedAt != null), isTrue);
  });

  testWidgets('create food: copy template, paste JSON fills the form, save', (tester) async {
    final app = await pumpForkcast(tester);
    String? copied;
    const json = '{"schema":"forkcast.food.v1","name":"Acme crunch bar","brand":"Acme","basis":"per_serving","serving_g":50, '
        '"nutrients":{"energy_kcal":200,"protein_g":20,"carbs_g":20,"fat_g":5,"calcium_mg":150,"vitamin_c_mg":null}}';
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
      if (call.method == 'Clipboard.getData') return {'text': json};
      if (call.method == 'Clipboard.hasStrings') return {'value': true};
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await tapAndSettle(tester, find.text('Log'));
    await tapAndSettle(tester, find.text('Create food').last);
    await tapAndSettle(tester, find.byKey(const Key('food-json-copy')));
    expect(copied, foodJsonTemplate);

    await tapAndSettle(tester, find.byKey(const Key('food-json-paste')));
    expect(tester.widget<TextField>(find.byKey(const Key('food-name'))).controller!.text, 'Acme crunch bar');
    expect(tester.widget<TextField>(find.byKey(const Key('nutrient-${NutrientKeys.energy}'))).controller!.text, '200');

    await tapAndSettle(tester, find.widgetWithText(TextButton, 'Save'));
    final foods = FoodRepository(app.db);
    final hit = (await tester.runAsync(() => foods.search('acme crunch')))!.single;
    final per100 = (await tester.runAsync(() => foods.per100(hit.id)))!;
    expect(per100[NutrientKeys.energy], closeTo(400, 1e-6)); // 200 kcal per 50 g serving
    expect(per100[NutrientKeys.calcium], closeTo(300, 1e-6));
    expect(per100[NutrientKeys.vitaminC], isNull);
  });
}

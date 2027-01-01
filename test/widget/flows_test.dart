import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/capture/food_json.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/features/foods/custom_food_screen.dart';
import 'package:forkcast/features/game/celebrations.dart';
import 'package:forkcast/features/pantry/pantry_screen.dart';
import 'package:forkcast/features/today/close_day.dart';
import 'package:forkcast/features/today/today_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_helpers.dart';

void main() {
  testWidgets('onboarding happy path ends on Today with a target', (tester) async {
    final app = await pumpForkcast(tester, withProfile: false);
    expect(find.text('Set my table'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('onb-next')));
    // Continue stays off until sex and birthday are known.
    final next = find.byKey(const Key('onb-next'));
    expect(tester.widget<FcButton>(next).onPressed, isNull);
    await tapAndSettle(tester, find.text('Male'));
    expect(tester.widget<FcButton>(next).onPressed, isNull);
    await tapAndSettle(tester, find.byKey(const Key('onb-birth')));
    await tapAndSettle(tester, find.byKey(const Key('wheel-done')));
    expect(tester.widget<FcButton>(next).onPressed, isNotNull);
    await tapAndSettle(tester, next); // → height
    await tapAndSettle(tester, find.text('cm, kg'));
    await tester.enterText(find.byKey(const Key('onb-height')), '90');
    await tester.pump();
    expect(tester.widget<FcButton>(next).onPressed, isNull, reason: 'not a real height');
    await tester.enterText(find.byKey(const Key('onb-height')), '175');
    await tester.pump();
    await tapAndSettle(tester, next); // → weight
    await tester.enterText(find.byKey(const Key('onb-weight')), '80');
    await tester.pump();
    await tapAndSettle(tester, next); // → activity
    await tapAndSettle(tester, next); // → goal
    expect(tester.widget<FcButton>(next).onPressed, isNull, reason: 'the goal is never guessed');
    await tapAndSettle(tester, find.text('Lose weight, gently'));
    await tapAndSettle(tester, next); // → Apple Health
    await tapAndSettle(tester, find.byKey(const Key('onb-skip'))); // → plan
    expect(find.text('kcal a day to start with'), findsOneWidget);

    // It ends with a first logged meal: common foods wait, two taps log one.
    await tapAndSettle(tester, next);
    await settle(tester, rounds: 10);
    await tapAndSettle(tester, find.text('Chicken breast, roasted'));
    await tapAndSettle(tester, find.byKey(const Key('add-food')));
    final logged = await tester.runAsync(() => LogRepository(app.db).forDay(dayOf(testNow)));
    expect(logged, hasLength(1));
    await tapAndSettle(tester, find.bySemanticsLabel('Close'));
    await settle(tester);
    // Reminders are asked about only now, with the reason.
    expect(find.byKey(const Key('first-reminders')), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('first-reminders-skip')));
    expect(find.text('Want a 3-minute tour?'), findsNothing, reason: 'one thing at a time');

    expect(find.byType(TodayScreen), findsOneWidget);
    final profile = await tester.runAsync(() => app.db.select(app.db.userProfiles).getSingle());
    expect(profile!.heightCm, 175);
    final weights = await tester.runAsync(() => app.db.select(app.db.weightEntries).get());
    expect(weights!.single.kg, 80);
  });

  testWidgets('a food that fills an empty jar is one tap from Today, at midday, and can be undone', (tester) async {
    final app = await pumpForkcast(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(TodayScreen)));
    await tester.runAsync(() async {
      for (var back = 1; back <= 4; back++) {
        final day = dayOf(testNow).subtract(Duration(days: back));
        await LogRepository(app.db).add(LogDraft(name: 'Rice bowl', slot: MealSlot.lunch, eatenAt: day.add(const Duration(hours: 12)), grams: 300, nutrients: const {NutrientKeys.energy: 750, NutrientKeys.vitaminC: 1}));
      }
    });
    container.read(appActionsProvider).changed();
    await settle(tester, rounds: 10);
    expect(testNow.hour, lessThan(17));
    final chip = find.descendant(of: find.byType(JarShelfPreview), matching: find.byType(FcChoiceChip)).first;
    await tester.scrollUntilVisible(find.byType(JarShelfPreview), 200, scrollable: find.byType(Scrollable).first);
    await tapAndSettle(tester, chip);
    expect(await tester.runAsync(() => LogRepository(app.db).forDay(dayOf(testNow))), hasLength(1));
    await tapAndSettle(tester, find.text('Undo'));
    expect(await tester.runAsync(() => LogRepository(app.db).forDay(dayOf(testNow))), isEmpty);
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
    // Pasting is one of the ways under Add food, not a button over Today.
    expect(find.textContaining('Paste'), findsNothing);
    await tapAndSettle(tester, find.byKey(const Key('today-add-food')));
    await tapAndSettle(tester, find.byKey(const Key('log-paste')));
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
    await tapAndSettle(tester, find.byKey(const Key('today-add-food')));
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
    // The lid takes its time: rattle, lift, then the result.
    await settle(tester, rounds: 40);

    expect(find.textContaining('XP'), findsWidgets);
    final days = await tester.runAsync(() => app.db.select(app.db.dayStatuses).get());
    final closed = days!.singleWhere((d) => d.closedAt != null);
    expect(find.text(MatchResult.values.byName(closed.matchResult!).label), findsWidgets, reason: 'the reveal names the stored result');
  });

  testWidgets('the result stays under the lid, and a streak is celebrated after it', (tester) async {
    final app = await pumpForkcast(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(TodayScreen)));
    await tester.runAsync(() async {
      for (var back = 2; back >= 0; back--) {
        final day = dayOf(testNow).subtract(Duration(days: back));
        for (final slot in [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner]) {
          await LogRepository(app.db).add(LogDraft(name: 'Rice bowl', slot: slot, eatenAt: day.add(const Duration(hours: 9)), grams: 300, nutrients: const {NutrientKeys.energy: 750, NutrientKeys.protein: 50}));
        }
        if (back > 0) await container.read(dayServiceProvider).closeDay(day, at: day.add(const Duration(hours: 21)));
      }
    });
    container.read(appActionsProvider).changed();
    await settle(tester, rounds: 10);
    await tester.scrollUntilVisible(find.byKey(const Key('close-day')), 300, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.byKey(const Key('close-day')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('close-day')));
    for (var i = 0; i < 60 && find.byType(ResultReveal).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.textContaining('Today is closed', skipOffstage: false), findsNothing, reason: 'no spoiler before the lid lifts');
    }
    expect(find.byType(ResultReveal), findsOneWidget);
    await settle(tester, rounds: 40);
    await tester.tap(find.text('Continue'));
    await settle(tester, rounds: 20);
    expect(find.byType(MomentScreen), findsOneWidget, reason: 'three days logged in a row');
  });

  testWidgets('Today shows what was eaten as well as what is left', (tester) async {
    final app = await pumpForkcast(tester);
    String line() => tester.widget<Text>(find.byKey(const Key('today-eaten'))).data!;
    expect(line(), startsWith('0 eaten of '));
    await tester.runAsync(() => LogRepository(app.db).add(
          LogDraft(name: 'Soup', grams: 300, slot: MealSlot.lunch, eatenAt: testNow, day: dayOf(testNow), nutrients: const {NutrientKeys.energy: 300, NutrientKeys.protein: 20}),
        ));
    ProviderScope.containerOf(tester.element(find.byType(TodayScreen))).read(appActionsProvider).changed();
    await settle(tester, rounds: 10);
    expect(line(), startsWith('300 eaten of '));
    expect(find.textContaining(RegExp(r'^20 of \d+ g$')), findsOneWidget);
  });

  testWidgets('My foods keeps its create button when foods are already there', (tester) async {
    final app = await pumpForkcast(tester);
    await tester.runAsync(() => FoodRepository(app.db).createFood(name: 'House granola', source: FoodSource.custom, per100: const {NutrientKeys.energy: 450}));
    await tapAndSettle(tester, find.bySemanticsLabel('Add food').first);
    await tapAndSettle(tester, find.text('My foods'));
    expect(find.text('House granola'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('my-foods-create')));
    expect(find.byType(CustomFoodScreen), findsOneWidget);
  });

  testWidgets('Tempo: the photo answer is logged and waits in its tab with the time left', (tester) async {
    final app = await pumpForkcast(tester);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      if (call.method == 'Clipboard.getData') return {'text': '{"schema":"forkcast.capture.v1","items":[{"name":"Street kafteji","quantity":350,"unit":"g","confidence":0.8,"nutrients":{"energy_kcal":520,"protein_g":18,"fat_g":30,"carbs_g":45}}]}'};
      if (call.method == 'Clipboard.hasStrings') return {'value': true};
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tapAndSettle(tester, find.bySemanticsLabel('Add food').first);
    expect(find.text('From Gemini'), findsNothing);
    await tester.drag(find.text('Verified'), const Offset(-250, 0));
    await settle(tester);
    await tapAndSettle(tester, find.text('Tempo'));
    await tapAndSettle(tester, find.byKey(const Key('tempo-copy')));
    expect(copied, contains('ONE PHOTO'));
    await tapAndSettle(tester, find.byKey(const Key('tempo-paste')));
    expect(find.text('Keep this food for good'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('capture-save')));
    await settle(tester, rounds: 10);
    expect(await tester.runAsync(() => LogRepository(app.db).forDay(dayOf(testNow))), hasLength(1));
    expect(find.text('Street kafteji'), findsWidgets);
    expect(find.textContaining('h left'), findsOneWidget);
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

    await tapAndSettle(tester, find.byKey(const Key('today-add-food')));
    await tapAndSettle(tester, find.text('New food').last);
    await tapAndSettle(tester, find.byKey(const Key('food-json-copy')));
    expect(copied, foodJsonTemplate);

    await tapAndSettle(tester, find.byKey(const Key('food-json-paste')));
    expect(tester.widget<TextField>(find.byKey(const Key('food-name'))).controller!.text, 'Acme crunch bar');
    expect(tester.widget<TextField>(find.byKey(const Key('nutrient-${NutrientKeys.energy}'))).controller!.text, '200');

    await tapAndSettle(tester, find.byKey(const Key('food-save')));
    final foods = FoodRepository(app.db);
    final hit = (await tester.runAsync(() => foods.search('acme crunch')))!.single;
    final per100 = (await tester.runAsync(() => foods.per100(hit.id)))!;
    expect(per100[NutrientKeys.energy], closeTo(400, 1e-6)); // 200 kcal per 50 g serving
    expect(per100[NutrientKeys.calcium], closeTo(300, 1e-6));
    expect(per100[NutrientKeys.vitaminC], isNull);
  });
}

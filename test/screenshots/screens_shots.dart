import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/capture/capture_prompt_screen.dart';
import 'package:forkcast/features/foods/custom_food_screen.dart';
import 'package:forkcast/features/foods/food_detail_screen.dart';
import 'package:forkcast/features/foods/recipe_composer_screen.dart';
import 'package:forkcast/features/game/live_walk.dart';
import 'package:forkcast/features/game/shop_screen.dart';
import 'package:forkcast/features/log/log_screen.dart';
import 'package:forkcast/features/pantry/pantry_screen.dart';
import 'package:forkcast/features/pantry/supplement_screen.dart';
import 'package:forkcast/features/progress/weekly_review_screen.dart';
import 'package:forkcast/features/settings/about_screen.dart';
import 'package:forkcast/features/settings/developer_screen.dart';
import 'package:forkcast/features/settings/health_settings_screen.dart';
import 'package:forkcast/features/settings/profile_screen.dart';
import 'package:forkcast/features/settings/reminders_screen.dart';
import 'package:forkcast/features/settings/settings_screen.dart';
import 'package:forkcast/features/today/water.dart';
import 'package:material_ui/material_ui.dart';

import '../widget/widget_helpers.dart' show settle;
import 'shot_harness.dart';
import 'shot_photos.dart';

Future<void> _scrollShots(Shooter s, String base, {int pages = 3}) async {
  await s.shot('${base}_1');
  for (var i = 2; i <= pages; i++) {
    final scrollables = find.byType(Scrollable);
    if (scrollables.evaluate().isEmpty) return;
    await s.tester.drag(scrollables.first, const Offset(0, -620));
    await settle(s.tester, rounds: 3);
    await s.shot('${base}_$i');
  }
  final scrollables = find.byType(Scrollable);
  if (scrollables.evaluate().isNotEmpty) {
    await s.tester.drag(scrollables.first, const Offset(0, 5000));
    await settle(s.tester, rounds: 3);
  }
}

Future<void> _reveal(Shooter s, Finder f) async {
  for (var i = 0; i < 20 && f.evaluate().isEmpty; i++) {
    await s.tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await s.tester.pump(const Duration(milliseconds: 100));
  }
  await s.tester.ensureVisible(f);
  await settle(s.tester, rounds: 2);
}

/// Every screen in one appearance; one file per appearance, so they run side by side.
void screenShots(Brightness mode) {
  setUpAll(loadShotFonts);
  final skip = !shotsEnabled;

    final m = mode == Brightness.dark ? 'dark' : 'light';

    testWidgets('onboarding $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.none, brightness: mode);
      await s.shot('${m}_01_onboarding_1_welcome');
      final next = find.byKey(const Key('onb-next'));
      await tester.tap(next);
      await settle(tester);
      await tester.tap(find.text('Male'));
      await tester.tap(find.byKey(const Key('onb-birth')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('wheel-done')));
      await settle(tester);
      await s.shot('${m}_01_onboarding_2_you');
      for (final name in ['3_height', '4_weight', '5_activity', '6_goal']) {
        await tester.tap(next);
        await settle(tester);
        if (name == '6_goal') {
          await tester.tap(find.text('Lose weight, gently'));
          await settle(tester);
        }
        await s.shot('${m}_01_onboarding_$name');
      }
      await tester.tap(next);
      await settle(tester);
      await s.shot('${m}_01_onboarding_7_health');
      await tester.tap(find.byKey(const Key('onb-skip')));
      await settle(tester);
      await s.shot('${m}_01_onboarding_8_plan');
    });

    testWidgets('today and log, demo $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode);
      await _scrollShots(s, '${m}_02_today_midday', pages: 4);
      await _reveal(s, find.byType(WaterSection));
      await Scrollable.ensureVisible(tester.element(find.byType(WaterSection)), alignment: .3);
      await settle(tester, rounds: 2);
      await s.shot('${m}_02_water');
      await tester.tap(find.bySemanticsLabel('Water settings'));
      await settle(tester);
      await s.shot('${m}_02_water_settings');
      await s.popAll();
      await s.tab(1);
      await _scrollShots(s, '${m}_03_pantry', pages: 2);
      await tester.tap(find.byType(JarTile).hitTestable().first);
      await settle(tester);
      await s.shot('${m}_03_jar');
      await _reveal(s, find.byKey(const Key('jar-add-supplement')));
      await s.shot('${m}_03_jar_supplements');
      await s.popAll();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
      await settle(tester);
      await tester.tap(find.byKey(const Key('supplement-chip-1')));
      await settle(tester);
      await s.shot('${m}_03_pantry_taken');
      await tester.tap(find.byKey(const Key('supplements-open')));
      await settle(tester);
      await s.shot('${m}_03_supplements');
      await s.popAll();
      await s.push(const SupplementScreen(nutrientKey: NutrientKeys.folate));
      await s.shot('${m}_03_supplement_form');
      await s.popAll();
      await s.tab(0);
      await tester.tap(find.byKey(const Key('today-add-food')));
      await settle(tester);
      await _scrollShots(s, '${m}_03_log_browse', pages: 2);
      await tester.enterText(find.byKey(const Key('food-search')), 'chicken');
      await settle(tester);
      await s.shot('${m}_03_log_search');
      await tester.tap(find.byType(FoodHitTile).first);
      await settle(tester);
      await s.shot('${m}_03_log_add_sheet');
    });

    testWidgets('my foods $m', skip: skip, (tester) async {
      await _mine(await pumpShots(tester, data: ShotData.demo, brightness: mode), m);
    });

    testWidgets('tempo $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode);
      await _tempo(s, m);
    });

    testWidgets('capture review $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode);
      s.clipboard(sampleCapture);
      await tester.tap(find.byKey(const Key('today-add-food')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('log-paste')));
      await settle(tester, rounds: 10);
      await _scrollShots(s, '${m}_04_capture_review', pages: 2);
    });

    testWidgets('food photo $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode, overrides: PhotoStandIn(await breakfastPhoto(tester)).overrides);
      await tester.tap(find.byKey(const Key('today-add-food')));
      await settle(tester);
      await tester.tap(find.text('Photo'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('photo-camera')));
      await settle(tester, rounds: 12);
      await s.shot('${m}_03_photo');
    });

    testWidgets('label photo $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode, overrides: PhotoStandIn(await labelPhoto(tester)).overrides);
      await s.push(const CustomFoodScreen(initialName: 'Granola'));
      await tester.tap(find.byKey(const Key('label-read')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('photo-camera')));
      await settle(tester, rounds: 12);
      await s.shot('${m}_03_label');
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -760));
      await settle(tester, rounds: 3);
      await s.shot('${m}_03_label_2');
    });

    testWidgets('close day reveal $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode, now: DateTime(2026, 12, 16, 21, 30));
      await _reveal(s, find.byKey(const Key('close-day')));
      await tester.tap(find.byKey(const Key('close-day')));
      await settle(tester, rounds: 40);
      await s.shot('${m}_05_match_reveal');
      await s.popAll();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
      await settle(tester);
      await s.shot('${m}_05_today_closed');
    });

    testWidgets('progress game settings $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode);
      await s.tab(2);
      await _scrollShots(s, '${m}_06_progress');
      await s.push(const WeeklyReviewScreen());
      await _scrollShots(s, '${m}_06_weekly_review', pages: 2);
      await s.popAll();
      await s.tab(3);
      await settle(tester, rounds: 8);
      await s.shot('${m}_07_rank_up');
      await s.popAll();
      await _scrollShots(s, '${m}_07_game', pages: 4);
      await s.push(const ShopScreen());
      await _scrollShots(s, '${m}_07_shop', pages: 2);
      await s.popAll();
      await s.push(const SettingsScreen());
      await _scrollShots(s, '${m}_08_settings', pages: 2);
      await s.popAll();
      await s.push(const HealthSettingsScreen());
      await s.shot('${m}_08_health');
      await s.popAll();
      await s.push(const ProfileScreen());
      await s.shot('${m}_08_profile');
      await s.popAll();
      await s.push(const RemindersScreen());
      await s.shot('${m}_08_reminders');
      await s.popAll();
      await s.push(const DeveloperScreen());
      await s.shot('${m}_08_developer');
      await s.popAll();
      await s.push(const AboutScreen());
      await s.shot('${m}_08_about');
      await s.popAll();
    });

    testWidgets('foods $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode);
      final id = await tester.runAsync(() async => (await s.db.select(s.db.foods).get()).firstWhere((f) => f.name.startsWith('Salmon')).id);
      await s.push(FoodDetailScreen(foodId: id!));
      await _scrollShots(s, '${m}_09_food_detail', pages: 2);
      await s.popAll();
      await s.push(const RecipeComposerScreen());
      await s.shot('${m}_09_recipe_composer');
      await s.popAll();
      await s.push(const RecipeComposerScreen(recipeId: 1));
      await _scrollShots(s, '${m}_09_recipe_full', pages: 2);
      await s.popAll();
      await s.push(const CustomFoodScreen());
      await s.shot('${m}_09_custom_food');
      await tester.tap(find.byKey(const Key('food-icon')));
      await settle(tester);
      await s.shot('${m}_09_food_icon');
      await s.popAll();
      await s.push(const CapturePromptScreen());
      await s.shot('${m}_09_capture_prompt');
    });

    testWidgets('live walk $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode, now: DateTime(2026, 12, 16, 13, 34));
      await _reveal(s, find.byType(LiveWalk));
      await s.shot('${m}_11_live_walk');
    });

    testWidgets('empty states $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.profileOnly, brightness: mode);
      await _scrollShots(s, '${m}_10_empty_today', pages: 2);
      await s.tab(1);
      await s.shot('${m}_10_empty_pantry');
      await s.tab(0);
      await tester.tap(find.byKey(const Key('today-add-food')));
      await settle(tester);
      await s.shot('${m}_10_empty_log');
      await tester.enterText(find.byKey(const Key('food-search')), 'zzzqx');
      await settle(tester);
      await s.shot('${m}_10_empty_search');
      await s.popAll();
      await s.tab(2);
      await s.shot('${m}_10_empty_progress');
      await s.tab(3);
      await _scrollShots(s, '${m}_10_empty_game', pages: 2);
    });
}

/// My foods with foods in it.
Future<void> _mine(Shooter s, String m) async {
  final tester = s.tester;
  await tester.runAsync(() => s.container.read(foodRepoProvider).createFood(name: 'House granola', source: FoodSource.custom, per100: const {NutrientKeys.energy: 450}));
  await tester.tap(find.byKey(const Key('today-add-food')));
  await settle(tester);
  await tester.tap(find.text('My foods'));
  await settle(tester);
  await s.shot('${m}_13_my_foods');
}

/// Tempo empty, its review, and with foods waiting.
Future<void> _tempo(Shooter s, String m) async {
  final tester = s.tester;
  s.clipboard(sampleCapture);
  await tester.tap(find.byKey(const Key('today-add-food')));
  await settle(tester);
  final chip = find.text('Tempo');
  await tester.drag(find.text('Verified'), const Offset(-60, 0));
  await settle(tester);
  await tester.tap(chip);
  await settle(tester);
  await s.shot('${m}_12_tempo_empty');
  await tester.runAsync(() async {
    final foods = s.container.read(foodRepoProvider);
    for (final (name, kcal) in [('Couscous with lamb', 165.0), ('Lemon tart, one slice', 310.0)]) {
      await foods.createFood(name: name, source: FoodSource.tempo, per100: {NutrientKeys.energy: kcal, NutrientKeys.protein: 8});
    }
  });
  s.container.read(appActionsProvider).changed();
  await settle(tester, rounds: 10);
  await s.shot('${m}_12_tempo');
  await tester.tap(find.byKey(const Key('tempo-paste')));
  await settle(tester, rounds: 10);
  await tester.scrollUntilVisible(find.byType(Switch), 200, scrollable: find.byType(Scrollable).last);
  await settle(tester);
  await s.shot('${m}_12_tempo_review');
}

void largeTextShots() {
  setUpAll(loadShotFonts);
  final skip = !shotsEnabled;

  testWidgets('large text', skip: skip, (tester) async {
    final s = await pumpShots(tester, data: ShotData.demo, textScale: 1.8);
    await _scrollShots(s, 'xl_02_today');
    await s.tab(1);
    await s.shot('xl_03_pantry');
    await s.tab(3);
    await settle(tester, rounds: 8);
    await s.popAll();
    await _scrollShots(s, 'xl_07_game', pages: 2);
  });

  testWidgets('today on a small iPhone', skip: skip, (tester) async {
    final s = await pumpShots(tester, data: ShotData.demo);
    tester.view.physicalSize = const Size(375 * 3, 667 * 3);
    await settle(tester);
    await s.shot('se_02_today');
  });

  testWidgets('large text, tempo', skip: skip, (tester) async {
    await _tempo(await pumpShots(tester, data: ShotData.demo, textScale: 1.8), 'xl');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/features/capture/capture_prompt_screen.dart';
import 'package:forkcast/features/foods/custom_food_screen.dart';
import 'package:forkcast/features/foods/food_detail_screen.dart';
import 'package:forkcast/features/foods/recipe_composer_screen.dart';
import 'package:forkcast/features/log/log_screen.dart';
import 'package:forkcast/features/progress/weekly_review_screen.dart';
import 'package:forkcast/features/settings/about_screen.dart';
import 'package:forkcast/features/settings/developer_screen.dart';
import 'package:forkcast/features/settings/health_settings_screen.dart';
import 'package:forkcast/features/settings/profile_screen.dart';
import 'package:forkcast/features/settings/reminders_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../widget/widget_helpers.dart' show settle;
import 'shot_harness.dart';

const sampleCapture = """
Here's your lunch:
```json
{"schema":"forkcast.capture.v1","meal":"lunch","items":[
 {"name":"Grilled chicken breast","quantity":150,"unit":"g","household_measure":"1 breast","basis":"portion","confidence":0.85,"assumptions":"skinless, little oil",
  "nutrients":{"energy_kcal":248,"protein_g":46.5,"fat_g":5.4,"carbs_g":0,"sodium_mg":110,"potassium_mg":390}},
 {"name":"Brown rice, cooked","quantity":180,"unit":"g","basis":"portion","confidence":0.7,
  "nutrients":{"energy_kcal":222,"protein_g":4.6,"fat_g":1.6,"carbs_g":46,"fiber_g":3.2,"magnesium_mg":77}},
 {"name":"Side salad with vinaigrette","unit":"g","household_measure":"1 small bowl","basis":"portion","confidence":0.4,
  "nutrients":{"energy_kcal":90,"fat_g":7,"carbs_g":5,"fiber_g":1.5}}
]}
```
""";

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

void main() {
  setUpAll(loadShotFonts);
  final skip = !shotsEnabled;

  for (final mode in [Brightness.dark, Brightness.light]) {
    final m = mode == Brightness.dark ? 'dark' : 'light';

    testWidgets('onboarding $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.none, brightness: mode);
      await s.shot('${m}_01_onboarding_1_welcome');
      final next = find.byKey(const Key('onb-next'));
      await tester.tap(next);
      await settle(tester);
      await s.shot('${m}_01_onboarding_2_body');
      await tester.enterText(find.byKey(const Key('onb-height')), '178');
      await tester.enterText(find.byKey(const Key('onb-weight')), '84');
      await tester.tap(find.byKey(const Key('onb-birth')));
      await settle(tester);
      await tester.tap(find.text('OK').last);
      await settle(tester);
      for (final name in ['3_activity', '4_goal', '5_health', '6_summary']) {
        await tester.ensureVisible(next);
        await tester.tap(next);
        await settle(tester);
        await s.shot('${m}_01_onboarding_$name');
      }
    });

    testWidgets('today and log, demo $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode);
      await _scrollShots(s, '${m}_02_today_midday', pages: 4);
      await s.tab(1);
      await _scrollShots(s, '${m}_03_log_browse', pages: 2);
      await tester.enterText(find.byKey(const Key('food-search')), 'chicken');
      await settle(tester);
      await s.shot('${m}_03_log_search');
      await tester.tap(find.byType(FoodHitTile).first);
      await settle(tester);
      await s.shot('${m}_03_log_add_sheet');
    });

    testWidgets('capture review $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode);
      s.clipboard(sampleCapture);
      await tester.tap(find.byKey(const Key('paste-capture')));
      await settle(tester, rounds: 10);
      await _scrollShots(s, '${m}_04_capture_review', pages: 2);
    });

    testWidgets('close day reveal $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode, now: DateTime(2026, 12, 16, 21, 30));
      await _reveal(s, find.byKey(const Key('close-day')));
      await tester.tap(find.byKey(const Key('close-day')));
      await settle(tester, rounds: 14);
      await s.shot('${m}_05_match_reveal');
      await s.popAll();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
      await settle(tester);
      await s.shot('${m}_05_today_closed');
    });

    testWidgets('progress game settings $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: mode);
      await s.tab(2);
      await _scrollShots(s, '${m}_06_progress', pages: 3);
      await s.push(const WeeklyReviewScreen());
      await _scrollShots(s, '${m}_06_weekly_review', pages: 2);
      await s.popAll();
      await s.tab(3);
      await settle(tester, rounds: 8);
      await s.shot('${m}_07_rank_up');
      await s.popAll();
      await _scrollShots(s, '${m}_07_game', pages: 4);
      await s.tab(4);
      await _scrollShots(s, '${m}_08_settings', pages: 2);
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
      await s.push(const CustomFoodScreen());
      await s.shot('${m}_09_custom_food');
      await s.popAll();
      await s.push(const CapturePromptScreen());
      await s.shot('${m}_09_capture_prompt');
    });

    testWidgets('empty states $m', skip: skip, (tester) async {
      final s = await pumpShots(tester, data: ShotData.profileOnly, brightness: mode);
      await _scrollShots(s, '${m}_10_empty_today', pages: 2);
      await s.tab(1);
      await s.shot('${m}_10_empty_log');
      await tester.enterText(find.byKey(const Key('food-search')), 'zzzqx');
      await settle(tester);
      await s.shot('${m}_10_empty_search');
      await s.tab(2);
      await s.shot('${m}_10_empty_progress');
      await s.tab(3);
      await _scrollShots(s, '${m}_10_empty_game', pages: 2);
    });
  }

  testWidgets('large text', skip: skip, (tester) async {
    final s = await pumpShots(tester, data: ShotData.demo, textScale: 1.8);
    await _scrollShots(s, 'xl_02_today', pages: 3);
    await s.tab(1);
    await s.shot('xl_03_log');
    await s.tab(3);
    await settle(tester, rounds: 8);
    await s.popAll();
    await _scrollShots(s, 'xl_07_game', pages: 2);
  });
}

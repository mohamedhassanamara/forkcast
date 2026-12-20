// Captures the website screenshots (and one per tour step) on a real iOS
// simulator. Run through tool/capture_screenshots.sh, which boots a fixed
// device, pins the status bar and saves the PNGs via test_driver/.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/app.dart';
import 'package:forkcast/app/home_shell.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/domain/nutrients/dri.dart';
import 'package:forkcast/features/foods/recipe_composer_screen.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/features/tour/tour_content.dart';
import 'package:forkcast/features/tour/tour_host.dart';
import 'package:forkcast/features/tour/tour_models.dart';
import 'package:forkcast/features/tour/tour_samples.dart';
import 'package:forkcast/features/tour/tour_sandbox.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/tour/tour_test_helpers.dart';
import '../test/widget/widget_helpers.dart' show settle;

/// A fixed day, so every run looks the same. Evening for most screens (the day
/// is mostly eaten, so closing it shows a typical result); mid-day for Today
/// and the tour, where a half-full ring reads better.
final shotNow = DateTime(2026, 12, 16, 20, 40);
final middayNow = DateTime(2026, 12, 16, 13, 10);

/// Tour steps are captured in light mode only (one set is enough for review).
const tourShotsMode = ThemeMode.light;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shot(String name) async {
    await settle(_tester!, rounds: 2);
    await binding.takeScreenshot(name);
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    final m = mode.name;
    testWidgets('website today and tour $m', (t) async {
      _tester = t;
      await _pumpDemo(t, mode, now: middayNow);
      await shot('$m/today');
      TourLauncher.of(t.element(find.byType(HomeShell))).start(TourId.essentials, atStep: 'ess.ring');
      await waitForSandbox(t);
      await waitStep(t, 'ess.ring', rounds: 120);
      await shot('$m/tour_spotlight');
      await t.tap(find.text('Skip tour'));
      await settle(t, rounds: 10);
    });

    testWidgets('website screens $m', (t) async {
      _tester = t;
      final sandbox = await _pumpDemo(t, mode);
      final c = realContainer(t);
      NavigatorState nav() => t.state<NavigatorState>(find.byType(Navigator).first);

      Future<void> tab(AppTab tab) async {
        nav().popUntil((r) => r.isFirst);
        c.read(tabProvider.notifier).go(tab);
        await settle(t, rounds: 10);
      }

      Future<void> reveal(TourTarget target, {double alignment = 0.2}) async {
        final f = find.byWidgetPredicate((w) => w is TourAnchor && w.target == target);
        // Lazy lists build only what's near the screen: scroll until it exists.
        if (f.evaluate().isEmpty) {
          await t.scrollUntilVisible(f, 300, scrollable: find.byType(Scrollable).first);
        }
        await Scrollable.ensureVisible(t.element(f.first), alignment: alignment);
        await settle(t);
      }

      await tab(AppTab.log);
      await t.enterText(find.byKey(const Key('food-search')), 'chicken');
      await settle(t, rounds: 10);
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(t);
      await shot('$m/food_search');

      await tab(AppTab.log);
      nav().push(MaterialPageRoute<void>(builder: (_) => RecipeComposerScreen(recipeId: sandbox.recipeId)));
      await settle(t, rounds: 12);
      await shot('$m/recipe_composer');

      await tab(AppTab.progress);
      await shot('$m/progress');
      await reveal(TourTarget.progressHeatmap);
      await shot('$m/micros_heatmap');

      await tab(AppTab.game);
      await shot('$m/game');
      await reveal(TourTarget.gameBoss);
      await shot('$m/boss');

      // Capture review from the sample lunch, through the real paste button.
      await tab(AppTab.today);
      _mockClipboard(t, tourSampleCapture);
      await reveal(TourTarget.todayPaste, alignment: 0.5);
      await t.tap(find.byWidgetPredicate((w) => w is TourAnchor && w.target == TourTarget.todayPaste));
      await settle(t, rounds: 12);
      await shot('$m/capture_review');
      _clearClipboard(t);

      // Finish the day with a dessert yogurt, then close it for the reveal.
      await tab(AppTab.today);
      await t.tap(find.byKey(const Key('today-add-food')));
      await settle(t, rounds: 8);
      await t.enterText(find.byKey(const Key('food-search')), 'greek yogurt');
      await settle(t, rounds: 10);
      await t.tap(find.textContaining('Greek yogurt').first);
      await settle(t, rounds: 8);
      await t.enterText(find.byKey(const Key('grams-field')), '170');
      await settle(t);
      await t.tap(find.byKey(const Key('add-food')));
      await settle(t, rounds: 10);
      await tab(AppTab.today);
      await reveal(TourTarget.todayCloseDay, alignment: 0.6);
      await t.tap(find.byKey(const Key('close-day')));
      await settle(t, rounds: 30);
      await shot('$m/match_result');
    });
  }

  testWidgets('every tour step', (t) async {
    _tester = t;
    await _pumpDemo(t, tourShotsMode, now: middayNow);
    for (final tour in Tours.all) {
      TourLauncher.of(t.element(find.byType(HomeShell))).start(tour.id);
      await waitForSandbox(t);
      for (final (i, s) in tour.steps.indexed) {
        await waitStep(t, s.id, rounds: 160);
        await shot('tour/${tour.id.name}/${(i + 1).toString().padLeft(2, '0')}_${s.id.replaceAll('.', '_')}');
        await _advance(t, s);
      }
      await settle(t, rounds: 10);
    }
  });
}

WidgetTester? _tester;

/// Does what the user would do on [s], then moves on.
Future<void> _advance(WidgetTester t, TourStep s) async {
  switch (s.id) {
    case 'ess.add':
      await t.tap(find.byKey(const Key('today-add-food')));
    case 'ess.search':
      await t.enterText(find.byKey(const Key('food-search')), 'greek yogurt');
    case 'ess.pick':
      await t.tap(find.textContaining('Greek yogurt').first);
    case 'ess.grams':
      await t.enterText(find.byKey(const Key('grams-field')), '150');
      await tapNext(t);
    case 'ess.addIt':
      await t.tap(find.byKey(const Key('add-food')));
    case 'ess.close':
      await t.tap(find.byKey(const Key('close-day')));
    case 'cap.prompt':
      await t.tap(find.text('Copy prompt'));
    case 'cap.sample':
      await t.tap(find.text('Paste sample lunch'));
    case 'cap.save':
      await t.tap(find.byKey(const Key('capture-save')));
    default:
      await tapNext(t);
  }
  await spin(t, rounds: 4);
}

void _clearClipboard(WidgetTester t) => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null);

void _mockClipboard(WidgetTester t, String text) {
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.getData') return {'text': text};
    if (call.method == 'Clipboard.hasStrings') return {'value': true};
    return null;
  });
}

class _Demo {
  _Demo(this.recipeId);
  final int recipeId;
}

/// The real app on an in-memory database seeded with the same demo history
/// the tour uses (60 days, a plateau, a recipe).
Future<_Demo> _pumpDemo(WidgetTester t, ThemeMode mode, {DateTime? now}) async {
  final dri = DriTable.fromJson(jsonDecode(await rootBundle.loadString('assets/db/dri.json')) as Map<String, dynamic>);
  final sandbox = TourSandbox(db: AppDatabase(NativeDatabase.memory()), dri: dri, clock: () => now ?? shotNow, themeMode: mode);
  await sandbox.seed();
  final recipeId = await sandbox.demoRecipeId();
  // The demo history ranks up; mark it seen so Game opens without the celebration.
  await sandbox.db.customStatement('UPDATE rank_states SET last_seen_division = 999');
  addTearDown(sandbox.dispose);
  await t.pumpWidget(UncontrolledProviderScope(container: sandbox.container, child: const ForkcastApp()));
  await settle(t, rounds: 20);
  return _Demo(recipeId!);
}

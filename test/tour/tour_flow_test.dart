import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/features/tour/tour_entry.dart';
import 'package:forkcast/features/tour/tour_models.dart';
import 'package:forkcast/features/tour/tour_overlay.dart';
import 'package:forkcast/features/tour/tour_prefs.dart';
import 'package:material_ui/material_ui.dart';

import '../widget/widget_helpers.dart';
import 'tour_test_helpers.dart';

Future<Map<String, int>> rowCounts(AppDatabase db) async => {
      for (final t in db.allTables)
        t.actualTableName: (await db.customSelect('SELECT COUNT(*) AS n FROM ${t.actualTableName}').getSingle()).read<int>('n'),
    };

/// Awaits [f] while pumping, so drift locks held in the fake-async zone free up.
Future<T> pumpUntil<T>(WidgetTester t, Future<T> f) async {
  T? value;
  var done = false;
  unawaited(f.then((v) {
    value = v;
    done = true;
  }));
  for (var i = 0; i < 200 && !done; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await t.pump(const Duration(milliseconds: 20));
  }
  expect(done, isTrue);
  return value as T;
}

void main() {
  // rootBundle caches a future from the previous test's fake-async zone; seeding
  // in the next test would wait on it forever.
  setUp(rootBundle.clear);

  testWidgets('The essentials runs end to end in the sandbox and never writes to real data', (t) async {
    final health = FakeHealthGateway();
    final app = await pumpForkcast(t, health: health);
    await settle(t);

    final before = await pumpUntil(t, rowCounts(app.db));
    final scheduledBefore = app.notifications.scheduleCalls;
    var realWrites = 0;
    final sub = app.db.tableUpdates().listen((_) => realWrites++);

    await startTourFromHub(t, TourId.essentials);
    expect(find.text('Tour mode — your data is safe'), findsOneWidget);

    await nextThrough(t, ['ess.welcome', 'ess.ring', 'ess.macros', 'ess.micros', 'ess.match', 'ess.projection']);

    // Hands-on: Add food → search → pick → 150 g → Add.
    await waitStep(t, 'ess.add');
    await t.tap(find.byKey(const Key('today-add-food')));
    await waitStep(t, 'ess.search');
    await t.enterText(find.byKey(const Key('food-search')), 'greek yogurt');
    await waitStep(t, 'ess.pick');
    await t.tap(find.textContaining('Greek yogurt').first);
    await waitStep(t, 'ess.grams');
    await t.enterText(find.byKey(const Key('grams-field')), '150');
    await tapNext(t);
    await waitStep(t, 'ess.addIt');
    await t.tap(find.byKey(const Key('add-food')));
    await waitStep(t, 'ess.paste');
    await tapNext(t);
    await waitStep(t, 'ess.quests');
    await tapNext(t);

    // Close the day and see the reveal, all inside the sandbox.
    await waitStep(t, 'ess.close');
    await t.tap(find.byKey(const Key('close-day')));
    await waitStep(t, 'ess.reveal', rounds: 160);
    await tapNext(t);
    await waitStep(t, 'ess.next');
    await tapNext(t);
        await spin(t, rounds: 10);

    // Sandbox gone, real app back, tour marked done.
    expect(find.byType(TourOverlay), findsNothing);
    expect(realContainer(t).read(tourPrefsProvider).completed, contains(TourId.essentials));

    // Zero writes to the real database, Health and notifications.
    await settle(t);
    expect(realWrites, 0, reason: 'the real database saw writes during the tour');
    expect(await pumpUntil(t, rowCounts(app.db)), before);
    expect(health.samples, isEmpty);
    expect(app.notifications.scheduleCalls, scheduledBefore);
    unawaited(sub.cancel());
  });

  testWidgets('Capture with AI runs end to end: copy (no-op), sample paste, review, save', (t) async {
    final app = await pumpForkcast(t);
    final before = await pumpUntil(t, rowCounts(app.db));
    var clipboardWrites = 0;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clipboardWrites++;
      if (call.method == 'Clipboard.hasStrings') return {'value': false};
      return null;
    });

    await startTourFromHub(t, TourId.capture);
    await waitStep(t, 'cap.prompt');
    await t.tap(find.text('Copy prompt'));
    await waitStep(t, 'cap.photo');
    expect(clipboardWrites, 0, reason: 'the tour must not touch the clipboard');
    await tapNext(t);
    await waitStep(t, 'cap.sample');
    await t.tap(find.text('Paste sample lunch'));
    await nextThrough(t, ['cap.warn', 'cap.conf', 'cap.verified', 'cap.saveFood']);
    await waitStep(t, 'cap.save');
    await t.tap(find.byKey(const Key('capture-save')));
    await waitStep(t, 'cap.done', rounds: 120);
    await tapNext(t);
    await spin(t, rounds: 10);

    expect(find.byType(TourOverlay), findsNothing);
    expect(realContainer(t).read(tourPrefsProvider).completed, contains(TourId.capture));
    expect(await pumpUntil(t, rowCounts(app.db)), before);
  });

  testWidgets('every other tour runs to the end on Next alone', (t) async {
    await pumpForkcast(t);
    for (final id in [TourId.foods, TourId.micros, TourId.engine, TourId.game, TourId.health]) {
      await startTourFromHub(t, id);
      final tour = tourController(t)!.tour;
      for (final s in tour.steps) {
        await waitStep(t, s.id, rounds: 120);
        expect(tourController(t)!.fallback, isFalse, reason: '${s.id} lost its target');
        await tapNext(t);
      }
      await spin(t, rounds: 10);
      expect(find.byType(TourOverlay), findsNothing);
      expect(realContainer(t).read(tourPrefsProvider).completed, contains(id));
      // Close the hub; the next tour starts from Settings again.
      Navigator.of(t.element(find.byType(TourHubScreen))).pop();
      await settle(t);
    }
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/app.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/features/tour/tour_controller.dart';
import 'package:forkcast/features/tour/tour_models.dart';
import 'package:forkcast/features/tour/tour_overlay.dart';
import 'package:material_ui/material_ui.dart';

import '../widget/widget_helpers.dart';

ProviderContainer realContainer(WidgetTester t) => ProviderScope.containerOf(t.element(find.byType(ForkcastApp)));

/// Lets real async work (sandbox seeding, DB queries) run, then pumps frames.
Future<void> spin(WidgetTester t, {int rounds = 1}) async {
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 60));
  }
}

TourController? tourController(WidgetTester t) {
  final f = find.byType(TourOverlay);
  if (f.evaluate().isEmpty) return null;
  return t.widget<TourOverlay>(f).session.controller;
}

/// Settings → Help → Take a tour → [id], then waits for the sandbox.
Future<void> startTourFromHub(WidgetTester t, TourId id) async {
  realContainer(t).read(tabProvider.notifier).go(AppTab.settings);
  await settle(t);
  final row = find.byKey(const Key('settings-take-tour'));
  await t.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).first);
  await t.tap(row);
  await settle(t);
  final tour = find.byKey(Key('tour-${id.name}'));
  await t.scrollUntilVisible(tour, 200, scrollable: find.byType(Scrollable).last);
  await settle(t);
  await t.tap(tour);
  await waitForSandbox(t);
}

Future<void> waitForSandbox(WidgetTester t) async {
  for (var i = 0; i < 600 && find.byType(TourOverlay).evaluate().isEmpty; i++) {
    await spin(t);
  }
  expect(find.byType(TourOverlay), findsOneWidget, reason: 'sandbox never became ready');
  await spin(t, rounds: 10);
}

/// Pumps until the tour reaches [stepId] (navigation, target lookup, events).
Future<void> waitStep(WidgetTester t, String stepId, {int rounds = 80}) async {
  for (var i = 0; i < rounds; i++) {
    final c = tourController(t);
    if (c != null && c.step.id == stepId && find.byType(TourCard).evaluate().isNotEmpty) {
      await spin(t, rounds: 8);
      return;
    }
    await spin(t);
  }
  fail('Tour did not reach $stepId (at ${tourController(t)?.step.id})');
}

/// Taps the card's Next (or Done).
Future<void> tapNext(WidgetTester t) async {
  final c = tourController(t)!;
  final label = c.isLast ? 'Done' : 'Next';
  if (find.text(label).evaluate().isEmpty) {
    fail('No $label button at ${c.step.id} (fallback ${c.fallback}, cards ${find.byType(TourCard).evaluate().length})');
  }
  await t.tap(find.text(label).last);
  await spin(t, rounds: 4);
}

/// Walks [ids] with Next, checking each.
Future<void> nextThrough(WidgetTester t, List<String> ids) async {
  for (final id in ids) {
    await waitStep(t, id);
    await tapNext(t);
  }
}

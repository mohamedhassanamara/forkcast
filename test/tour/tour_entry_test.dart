import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/features/settings/settings_screen.dart';
import 'package:forkcast/features/today/today_screen.dart';
import 'package:forkcast/features/tour/tour_models.dart';
import 'package:forkcast/features/tour/tour_overlay.dart';
import 'package:forkcast/features/tour/tour_prefs.dart';
import 'package:material_ui/material_ui.dart';

import '../widget/widget_helpers.dart';
import 'tour_test_helpers.dart';

void main() {
  setUp(rootBundle.clear);

  testWidgets('hub lists every tour and checks off completed ones', (t) async {
    final store = MemoryTourPrefsStore()..data = {'completed': ['game']};
    await pumpForkcast(t, tourPrefs: store);
    unawaited(openSettings(t.element(find.byType(TodayScreen))));
    await settle(t);
    final row = find.byKey(const Key('settings-take-tour'));
    await t.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).last);
    await t.ensureVisible(row);
    await settle(t);
    expect(find.text('Take a tour'), findsOneWidget);
    await t.tap(row);
    await settle(t);
    for (final id in TourId.values) {
      final r = find.byKey(Key('tour-${id.name}'));
      await t.scrollUntilVisible(r, 200, scrollable: find.byType(Scrollable).last);
      expect(r, findsOneWidget);
    }
    expect(find.byIcon(FcIcons.check), findsOneWidget);
  });

  testWidgets('post-onboarding offer: Later, then a one-time hint the next day', (t) async {
    final store = MemoryTourPrefsStore()..data = {'offerPending': true};
    await pumpForkcast(t, tourPrefs: store);
    expect(find.text('Want a 3-minute tour?'), findsOneWidget);
    await t.tap(find.byKey(const Key('tour-offer-later')));
    await settle(t);
    expect(find.text('Want a 3-minute tour?'), findsNothing);
    expect(find.byKey(const Key('tour-hint')), findsNothing, reason: 'not on the same day');
    expect(store.data!['offerPending'], isFalse);

    // Next day, fresh launch: the hint shows once and is remembered.
    await t.pumpWidget(const SizedBox());
    final store2 = MemoryTourPrefsStore()..data = {...store.data!};
    await pumpForkcast(t, tourPrefs: store2, now: testNow.add(const Duration(days: 1)));
    expect(find.text('Want a 3-minute tour?'), findsNothing);
    expect(find.byKey(const Key('tour-hint')), findsOneWidget);
    expect(store2.data!['hintShown'], isTrue);
  });

  testWidgets('Start tour from the offer opens the sandbox', (t) async {
    await pumpForkcast(t, tourPrefs: MemoryTourPrefsStore()..data = {'offerPending': true});
    await t.tap(find.byKey(const Key('tour-offer-start')));
    await waitForSandbox(t);
    expect(find.text('Tour mode. Your data is safe.'), findsOneWidget);
    expect(tourController(t)!.tour.id, TourId.essentials);
    await t.tap(find.text('Skip tour'));
    await spin(t, rounds: 10);
    expect(find.byType(TourOverlay), findsNothing);
  });

  testWidgets('"?" on Progress starts the engine tour at the chart', (t) async {
    await pumpForkcast(t);
    realContainer(t).read(tabProvider.notifier).go(AppTab.progress);
    await settle(t);
    await t.tap(find.byKey(const Key('tour-help-progress')));
    await waitForSandbox(t);
    await waitStep(t, 'eng.trend');
    expect(tourController(t)!.tour.id, TourId.engine);
  });
}

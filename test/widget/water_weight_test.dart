import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/features/today/today_screen.dart';
import 'package:forkcast/features/today/water.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_helpers.dart';

void main() {
  ProviderContainer container(WidgetTester t) => ProviderScope.containerOf(t.element(find.byType(TodayScreen, skipOffstage: false)));

  testWidgets('a glass is one tap, and one tap back', (tester) async {
    final app = await pumpForkcast(tester);
    Future<int> glasses() async => (await tester.runAsync(() => app.db.select(app.db.waterEntries).get()))!.length;
    String shown() => (tester.widget<Text>(find.byKey(const Key('water-amount'))).textSpan!).toPlainText();
    await tester.scrollUntilVisible(find.byKey(const Key('water-add')), 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.byKey(const Key('water-add')));
    await settle(tester);
    expect(shown(), '0 ml  of 2.8 L');
    await tapAndSettle(tester, find.byKey(const Key('water-add')));
    await tapAndSettle(tester, find.byKey(const Key('water-add')));
    expect(shown(), '500 ml  of 2.8 L');
    await tapAndSettle(tester, find.byKey(const Key('water-undo')));
    expect(shown(), '250 ml  of 2.8 L');
    expect(await glasses(), 1);
    // "Drank a glass" on a reminder.
    unawaited(container(tester).read(appActionsProvider).drink());
    await settle(tester);
    expect(shown(), '500 ml  of 2.8 L');

    await tapAndSettle(tester, find.descendant(of: find.byType(WaterSection), matching: find.bySemanticsLabel('Water settings')));
    expect(find.textContaining('Forkcast recommends 2.8 L a day'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a scale reading in Apple Health shows up as the weight', (tester) async {
    final health = FakeHealthGateway();
    for (var i = 9; i > 0; i--) {
      health.addExternalWeight(addDays(testNow, -i), 92);
    }
    final app = await pumpForkcast(tester, health: health);
    unawaited(ProfileRepository(app.db).update(const UserProfilesCompanion(healthEnabled: Value(true))));
    await settle(tester);
    health.addExternalWeight(atMinute(dayOf(testNow), 432), 91.4);
    unawaited(container(tester).read(appActionsProvider).foreground());
    await settle(tester);
    container(tester).read(tabProvider.notifier).go(AppTab.progress);
    await settle(tester, rounds: 12);
    expect(find.text('91.4'), findsOneWidget);
    expect(find.textContaining('from ${Phone.health}'), findsOneWidget);
    expect(find.text('Trend 91.9 kg'), findsOneWidget);
  });
}

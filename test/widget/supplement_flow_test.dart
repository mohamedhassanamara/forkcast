import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/features/pantry/pantry_screen.dart';
import 'package:forkcast/features/today/today_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_helpers.dart';

void main() {
  Future<TestApp> pantry(WidgetTester tester) async {
    final app = await pumpForkcast(tester);
    ProviderScope.containerOf(tester.element(find.byType(TodayScreen, skipOffstage: false))).read(tabProvider.notifier).go(AppTab.pantry);
    await settle(tester);
    return app;
  }

  JarTile jar(WidgetTester t, String key) => t.widgetList<JarTile>(find.byType(JarTile, skipOffstage: false)).firstWhere((j) => j.jar.nutrient.key == key);

  testWidgets('from a jar: add a supplement in IU, take it, take it back', (tester) async {
    await pantry(tester);
    final tile = find.byWidgetPredicate((w) => w is JarTile && w.jar.nutrient.key == 'vitamin_d_mcg');
    await tapAndSettle(tester, tile);
    await tapAndSettle(tester, find.byKey(const Key('jar-add-supplement')));
    expect(find.widgetWithText(TextField, 'Vitamin D'), findsOneWidget, reason: 'named after the jar');
    expect(find.byKey(const Key('dose-zinc_mg')), findsNothing);
    await tester.enterText(find.byKey(const Key('dose-vitamin_d_mcg')), '1000');
    await settle(tester);
    expect(find.textContaining('above the upper limit'), findsOneWidget, reason: '1000 µg is a unit mix-up');
    await tapAndSettle(tester, find.byKey(const Key('unit-vitamin_d_mcg')));
    await tapAndSettle(tester, find.text('IU').last);
    expect(find.textContaining('above the upper limit'), findsNothing);
    await tapAndSettle(tester, find.byKey(const Key('supplement-save')));

    // Back in the jar, which now offers it.
    await tapAndSettle(tester, find.byKey(const Key('supplement-take-1')));
    expect(find.textContaining('taken at'), findsOneWidget);
    expect(jar(tester, 'vitamin_d_mcg').jar.state, JarState.covered);
    expect(jar(tester, 'vitamin_d_mcg').jar.value, 25);
    await tapAndSettle(tester, find.byKey(const Key('supplement-untake-1')));
    expect(jar(tester, 'vitamin_d_mcg').jar.value, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('from the pantry: one tap takes it, a second tap does not double it', (tester) async {
    await pantry(tester);
    await tapAndSettle(tester, find.byKey(const Key('supplement-add')));
    await tapAndSettle(tester, find.byKey(const Key('supplement-save')));
    expect(find.text('Give it a name.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('supplement-name')), 'Magnesium');
    await tester.scrollUntilVisible(find.byKey(const Key('dose-magnesium_mg')), 100, scrollable: find.byType(Scrollable).last);
    await tester.enterText(find.byKey(const Key('dose-magnesium_mg')), '200,5');
    await tapAndSettle(tester, find.byKey(const Key('supplement-save')));

    final chip = find.byKey(const Key('supplement-chip-1'));
    await tapAndSettle(tester, chip);
    expect(find.text('Magnesium, taken'), findsOneWidget);
    expect(jar(tester, 'magnesium_mg').jar.value, 200.5);
    await tapAndSettle(tester, chip);
    expect(find.text('Your supplements'), findsOneWidget);
    expect(jar(tester, 'magnesium_mg').jar.value, 200.5);
    // A second dose on purpose goes past the limit, and says so.
    await tapAndSettle(tester, find.byKey(const Key('supplement-take-1')));
    expect(find.textContaining('today is above the upper limit of 350 mg from supplements'), findsOneWidget);
    expect(find.textContaining('2 taken, last at'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

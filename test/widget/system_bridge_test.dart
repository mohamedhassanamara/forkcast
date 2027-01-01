import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/data/services/system_bridge.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/capture/capture_review_screen.dart';
import 'package:forkcast/features/log/log_screen.dart';

import '../screenshots/shot_harness.dart' show sampleCapture;
import '../tour/tour_test_helpers.dart' show realContainer;
import 'widget_helpers.dart';

class FakeBridge extends SystemBridge {
  FakeBridge({this.link, this.shared});
  String? link;
  String? shared;
  final published = <Map<String, Object?>?>[];
  @override
  Future<void> publish(Dashboard? d) async => published.add(d == null ? null : SystemBridge.snapshot(d));
  @override
  Future<({String? link, String? shared})> take() async {
    final r = (link: link, shared: shared);
    link = shared = null;
    return r;
  }
}

void main() {
  testWidgets('a reply from the share sheet opens its review once', (t) async {
    final bridge = FakeBridge(shared: sampleCapture);
    await pumpForkcast(t, overrides: [systemBridgeProvider.overrideWithValue(bridge)]);
    await settle(t, rounds: 10);
    expect(find.byType(CaptureReviewScreen), findsOneWidget);
    expect(bridge.shared, isNull);
  });

  testWidgets('the widget’s Log link opens the finder', (t) async {
    await pumpForkcast(t, overrides: [systemBridgeProvider.overrideWithValue(FakeBridge(link: 'log'))]);
    await settle(t, rounds: 10);
    expect(find.byType(LogScreen), findsOneWidget);
  });

  testWidgets('widgets follow every change', (t) async {
    final bridge = FakeBridge();
    final app = await pumpForkcast(t, overrides: [systemBridgeProvider.overrideWithValue(bridge)]);
    await settle(t);
    expect(bridge.published.last!['eaten'], 0);
    expect(bridge.published.last!['line'], 'A fresh plate');
    await t.runAsync(() => LogRepository(app.db).add(LogDraft(name: 'Rice', slot: MealSlot.lunch, eatenAt: testNow, grams: 200, nutrients: const {NutrientKeys.energy: 260, NutrientKeys.protein: 5})));
    realContainer(t).read(appActionsProvider).changed();
    await settle(t, rounds: 10);
    expect(bridge.published.last!['eaten'], 260);
    expect(bridge.published.last!['protein'], 5);
  });

  testWidgets('widgets are up to date when the app is left from another screen', (t) async {
    final bridge = FakeBridge(link: 'log');
    final app = await pumpForkcast(t, overrides: [systemBridgeProvider.overrideWithValue(bridge)]);
    await settle(t, rounds: 10);
    // Today is covered, and nothing else asks for the day's numbers.
    expect(find.byType(LogScreen), findsOneWidget);
    await t.runAsync(() => LogRepository(app.db).add(LogDraft(name: 'Egg', slot: MealSlot.lunch, eatenAt: testNow, grams: 46, nutrients: const {NutrientKeys.energy: 90})));
    realContainer(t).read(appActionsProvider).changed();
    await settle(t);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await settle(t, rounds: 10);
    expect(bridge.published.last!['eaten'], 90);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(t);
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../screenshots/shot_harness.dart';
import 'widget_helpers.dart' show settle;

/// Dynamic Type at about accessibility size 2 (2.0×): the main screens must lay
/// out without overflow. Any RenderFlex overflow fails the test on its own.
///
/// Uses the real SF Pro metrics from macOS; the test font's square glyphs are
/// far wider than any real font, so elsewhere the test is skipped.
void main() {
  final hasSystemFont = File('/System/Library/Fonts/SFNS.ttf').existsSync();
  final skip = hasSystemFont ? null : 'needs macOS system fonts for realistic text metrics';

  setUpAll(() async {
    if (hasSystemFont) await loadShotFonts();
  });

  Future<void> scrollThrough(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      final scrollables = find.byType(Scrollable);
      if (scrollables.evaluate().isEmpty) return;
      await tester.drag(scrollables.first, const Offset(0, -600));
      await settle(tester, rounds: 3);
    }
  }

  testWidgets('every tab and the finder fit at 2× text', skip: skip != null, (tester) async {
    final s = await pumpShots(tester, data: ShotData.demo, textScale: 2);
    for (var i = 0; i < 4; i++) {
      await s.tab(i);
      await settle(tester);
      await scrollThrough(tester);
    }
    await s.popAll(); // a rank-up celebration may be on top
    await s.tab(0);
    await tester.tap(find.byKey(const Key('today-add-food')));
    await settle(tester);
    expect(find.byKey(const Key('food-search')), findsOneWidget);
    await scrollThrough(tester);
  });

  testWidgets('Capture review fits at 2× text', skip: skip != null, (tester) async {
    final s = await pumpShots(tester, data: ShotData.demo, textScale: 2);
    s.clipboard(sampleCapture);
    await tester.tap(find.byKey(const Key('today-add-food')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('log-paste')));
    await settle(tester, rounds: 10);
    expect(find.byKey(const Key('capture-save')), findsOneWidget);
    await scrollThrough(tester);
  });
}

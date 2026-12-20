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

  testWidgets('Today, Log and Game fit at 2× text', skip: skip != null, (tester) async {
    final s = await pumpShots(tester, data: ShotData.demo, textScale: 2);
    expect(find.text('Paste capture'), findsWidgets);
    await scrollThrough(tester);
    await s.tab(1);
    expect(find.text('Log food'), findsWidgets);
    await scrollThrough(tester);
    await s.tab(3);
    await settle(tester, rounds: 8);
    await s.popAll(); // a rank-up celebration may be on top
    await scrollThrough(tester);
  });

  testWidgets('Capture review fits at 2× text', skip: skip != null, (tester) async {
    final s = await pumpShots(tester, data: ShotData.demo, textScale: 2);
    s.clipboard(sampleCapture);
    await tester.tap(find.byKey(const Key('paste-capture')));
    await settle(tester, rounds: 10);
    expect(find.text('Review capture'), findsOneWidget);
    await scrollThrough(tester);
  });
}

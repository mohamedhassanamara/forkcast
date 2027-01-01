import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import 'shot_harness.dart';

/// Contact sheet of the code-drawn art: SHOTS_DIR=… flutter test test/screenshots/art_shot_test.dart
void main() {
  setUpAll(() async {
    if (shotsEnabled) await loadShotFonts();
  });
  for (final b in Brightness.values) {
    testWidgets('icon colours ${b.name}', (tester) async {
      tester.view.physicalSize = const Size(1000, 1360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(MaterialApp(
        theme: b == Brightness.dark ? FcTheme.dark() : FcTheme.light(),
        home: RepaintBoundary(
          key: key,
          child: Scaffold(
            body: Column(children: [
              for (final a in FoodArt.values)
                if (a.tints.isNotEmpty)
                  Row(children: [for (final l in [a, for (final t in a.tints) a.tinted(t)]) Padding(padding: Insets.all(4), child: FoodGlyph(l, size: 80))]),
            ]),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final bytes = await (await ro.toImage()).toByteData(format: ui.ImageByteFormat.png);
        File('$shotsDir/tints_${b.name}.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }, skip: !shotsEnabled);
    testWidgets('icons ${b.name}', (tester) async {
      tester.view.physicalSize = const Size(1330, 1650);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(MaterialApp(
        theme: b == Brightness.dark ? FcTheme.dark() : FcTheme.light(),
        home: RepaintBoundary(
          key: key,
          child: Scaffold(
            body: Wrap(children: [
              for (final (_, icons) in FoodArt.sections)
                for (final a in icons)
                  SizedBox(width: 133, height: 150, child: Column(children: [FoodGlyph(a, size: 110), Text(a.label, style: FcType.footnote)])),
            ]),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final bytes = await (await ro.toImage()).toByteData(format: ui.ImageByteFormat.png);
        File('$shotsDir/icons_${b.name}.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }, skip: !shotsEnabled);
    testWidgets('art ${b.name}', (tester) async {
      tester.view.physicalSize = const Size(1000, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(MaterialApp(
        theme: b == Brightness.dark ? FcTheme.dark() : FcTheme.light(),
        home: RepaintBoundary(
          key: key,
          child: Scaffold(
            body: Builder(builder: (context) {
              final c = context.fc;
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(children: [for (final a in FoodArt.values) Padding(padding: Insets.all(6), child: FoodGlyph(a, size: 78))]),
                Row(children: [
                  for (final m in FigMood.values) FigView(mood: m, size: 140),
                ]),
                Row(children: [for (final o in FigOutfit.values) FigView(outfit: o, size: 120)]),
                Row(children: [
                  for (var i = 0; i < 6; i++) Padding(padding: Insets.all(4), child: RankMedal(tier: i, division: 3 - i % 3, label: '', size: 150, frame: MedalFrame.values[i % 5])),
                ]),
                Row(children: [
                  for (final (r, k, t) in const [(.15, 1.0, 0), (.6, 1.0, 1), (1.0, 1.0, 2), (.8, 1.0, 3), (.3, .2, 0), (0.0, 0.0, 1)]) Padding(padding: Insets.all(8), child: NutrientJar(color: c.protein, ratio: r, known: k, tier: t, width: 64)),
                  const BossView(hp: .5, size: 200),
                  const BossView(hp: 0, defeated: true, size: 200),
                ]),
                Row(children: [
                  const PlateView(size: 260, progress: .62, items: [
                    PlateItem(id: 1, art: FoodArt.egg, weight: 200),
                    PlateItem(id: 2, art: FoodArt.bread, weight: 180),
                    PlateItem(id: 3, art: FoodArt.avocado, weight: 100),
                    PlateItem(id: 4, art: FoodArt.coffee, weight: 5),
                    PlateItem(id: 5, art: FoodArt.drumstick, weight: 300),
                    PlateItem(id: 6, art: FoodArt.rice, weight: 280),
                    PlateItem(id: 7, art: FoodArt.broccoli, weight: 50),
                  ]),
                  for (final t in const [.15, .36, 1.0])
                    SizedBox.square(
                      dimension: 220,
                      child: CustomPaint(painter: ClochePainter(t: t, c: c, glow: c.carbs), foregroundPainter: ClocheDome(ClochePainter(t: t, c: c, glow: c.carbs))),
                    ),
                ]),
              ]);
            }),
          ),
        ),
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final img = await ro.toImage();
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$shotsDir/art_${b.name}.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }, skip: !shotsEnabled);
  }
}

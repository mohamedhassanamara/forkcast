import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import 'shot_harness.dart' show loadShotFonts;

/// Renders the brand images from the app's own painters: app icon, launch
/// image, and the art the website uses.
///
///   ART_DIR=/path flutter test test/screenshots/brand_art_test.dart
void main() {
  final dir = Platform.environment['ART_DIR'];
  final skip = dir == null;

  Future<void> render(WidgetTester t, String name, double size, Widget child, {double? height, Brightness b = Brightness.dark}) async {
    final key = GlobalKey();
    t.view.physicalSize = Size(size, height ?? size);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: b == Brightness.dark ? FcTheme.dark() : FcTheme.light(),
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: RepaintBoundary(key: key, child: Center(child: child)),
      ),
    ));
    // The medal loads its shader and maps for real.
    for (var i = 0; i < 6; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pump(const Duration(milliseconds: 100));
    }
    final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = await t.runAsync(() async {
      final img = await box.toImage();
      return (await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    });
    File('$dir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!);
  }

  Widget icon(Color bg, {double plate = 940}) => SizedBox.square(
        dimension: 1024,
        child: ColoredBox(
          color: bg,
          child: Stack(alignment: Alignment.center, children: [
            Container(width: plate, height: plate, decoration: const BoxDecoration(color: FoodInk.cream, shape: BoxShape.circle)),
            Container(width: plate * .78, height: plate * .78, decoration: const BoxDecoration(color: Color(0xFFF3E0C6), shape: BoxShape.circle)),
            const Padding(padding: EdgeInsets.only(top: 34), child: FigView(mood: FigMood.happy, size: 850)),
          ]),
        ),
      );
  const gray = ColorFilter.matrix([.3, .59, .11, 0, 0, .3, .59, .11, 0, 0, .3, .59, .11, 0, 0, 0, 0, 0, 1, 0]);

  testWidgets('app icon and launch image', skip: skip, (t) async {
    await render(t, 'icon', 1024, icon(const Color(0xFFFF7D52)));
    await render(t, 'icon_dark', 1024, icon(const Color(0xFF2A1F21)));
    await render(t, 'icon_tinted', 1024, ColorFiltered(colorFilter: gray, child: icon(const Color(0xFF000000))));
    await render(t, 'launch', 540, const Padding(padding: EdgeInsets.only(top: 40), child: FigView(mood: FigMood.happy, size: 440)));
  });

  testWidgets('share image', skip: skip, (t) async {
    await loadShotFonts();
    await render(
      t,
      'og',
      1200,
      height: 630,
      Container(
        width: 1200,
        height: 630,
        color: const Color(0xFFFF7D52),
        child: Stack(children: [
          Positioned(left: 690, top: -15, child: SizedBox.square(dimension: 660, child: FittedBox(child: icon(const Color(0x00000000))))),
          const Positioned(
            left: 72,
            top: 190,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Forkcast', style: TextStyle(fontFamily: '.AppleSystemUIFontRounded', fontSize: 40, fontWeight: FontWeight.w700, color: Color(0xFF2A0E06), decoration: TextDecoration.none)),
              SizedBox(height: 12),
              Text('Eat well.\nSee it work.', style: TextStyle(fontFamily: '.AppleSystemUIFontRounded', fontSize: 104, height: 1.02, fontWeight: FontWeight.w800, letterSpacing: -2, color: Color(0xFF2A0E06), decoration: TextDecoration.none)),
            ]),
          ),
        ]),
      ),
    );
  });

  testWidgets('art for the website', skip: skip, (t) async {
    for (final m in FigMood.values) {
      await render(t, 'fig_${m.name}', 640, Padding(padding: const EdgeInsets.only(top: 60), child: FigView(mood: m, size: 500)));
    }
    for (final o in FigOutfit.values) {
      if (o != FigOutfit.none) await render(t, 'fig_wears_${o.name}', 400, Padding(padding: const EdgeInsets.only(top: 50), child: FigView(mood: FigMood.happy, outfit: o, size: 300)));
    }
    for (final a in FoodArt.values) {
      await render(t, 'food_${a.name}', 256, FoodGlyph(a, size: 240));
    }
    for (var i = 0; i < RankGradients.tiers.length; i++) {
      await render(t, 'medal_$i', 560, RankMedal(tier: i, division: 1, label: 'Rank', size: 480, interactive: false));
    }
    await render(t, 'boss', 640, const BossView(hp: .7, size: 560));
    await render(t, 'cloche', 640, const ClocheView(size: 540));
  });
}

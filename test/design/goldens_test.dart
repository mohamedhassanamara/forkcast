import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:material_ui/material_ui.dart';

import '../screenshots/shot_harness.dart';
import '../widget/widget_helpers.dart' show settle;

/// Golden images of the core components and of Today with demo data, light
/// and dark. Rendered with the macOS system font, so they run only on macOS.
/// Update with: flutter test test/design/goldens_test.dart --update-goldens
void main() {
  final hasSystemFont = File('/System/Library/Fonts/SFNS.ttf').existsSync();

  setUpAll(() async {
    if (hasSystemFont) await loadShotFonts();
  });

  Widget board(BuildContext context) {
    final c = context.fc;
    return Padding(
      padding: Insets.screen,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        FcButton(label: 'Paste capture', icon: FcIcons.paste, onPressed: () {}),
        Gap.v8,
        Row(children: [
          Expanded(child: FcButton.secondary(label: 'Secondary', onPressed: () {})),
          Gap.h8,
          const Expanded(child: FcButton(label: 'Disabled', onPressed: null)),
        ]),
        Gap.v8,
        Row(children: [
          FcButton.tertiary(label: 'Tertiary', onPressed: () {}),
          const Spacer(),
          FcButton.destructive(label: 'Delete', expand: false, onPressed: () {}),
        ]),
        Gap.v16,
        Row(children: [
          const PlateView(
            size: 130,
            progress: .7,
            items: [PlateItem(id: 1, art: FoodArt.egg, weight: 200), PlateItem(id: 2, art: FoodArt.broccoli, weight: 90), PlateItem(id: 3, art: FoodArt.fish, weight: 300)],
          ),
          Gap.h16,
          Expanded(
            child: MacroTrio(items: [
              (label: 'Protein', value: 96, target: 150, color: c.protein),
              (label: 'Carbs', value: 120, target: 210, color: c.carbs),
              (label: 'Fat', value: 70, target: 65, color: c.fat),
            ]),
          ),
        ]),
        Gap.v16,
        Wrap(spacing: Space.x2, runSpacing: Space.x2, children: [
          for (final r in [MatchResult.win, MatchResult.draw, MatchResult.loss, MatchResult.underFueled]) MatchBadge(r),
          const MatchBadge(MatchResult.win, live: true),
          for (final o in [FoodOrigin.verified, FoodOrigin.ai, FoodOrigin.custom]) SourceBadge(o),
          const WarningChip('Grams unknown'),
        ]),
        Gap.v16,
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          NutrientJar(color: c.mineral(0, 6), ratio: .8, tier: 1, width: 44),
          NutrientJar(color: c.mineral(3, 6), ratio: .3, known: .2, width: 44),
          NutrientJar(color: c.vitamin(1, 6), ratio: 1.2, tier: 3, width: 44),
          const FigView(size: 64),
          const RankMedal(tier: 2, division: 2, label: 'Cook II', size: 64),
        ]),
        Gap.v16,
        FcCard(
          padding: Insets.hv(Space.x4, Space.x1),
          child: const Column(children: [
            QuestCard(title: 'Hit your protein', subtitle: 'Protein was short on 4 of the last 7 days', xp: 30, state: QuestCardState.active, icon: FcIcons.protein),
            QuestCard(title: '15-min walk', xp: 40, state: QuestCardState.upcoming, icon: FcIcons.walk, window: '7:50–8:05 PM'),
            QuestCard(title: 'Morning weigh-in', xp: 20, state: QuestCardState.done, icon: FcIcons.scale),
          ]),
        ),
        Gap.v16,
        MealSection(
          title: 'Breakfast',
          onAdd: () {},
          entries: const [
            MealEntryView(id: 1, name: 'Egg, scrambled', meta: '150 g · P 15 g', kcal: 224, origin: FoodOrigin.verified),
            MealEntryView(id: 2, name: 'Grilled chicken', meta: '150 g · P 47 g', kcal: 248, origin: FoodOrigin.ai),
          ],
        ),
      ]),
    );
  }

  for (final b in Brightness.values) {
    testWidgets('components ${b.name}', skip: !hasSystemFont, (tester) async {
      tester.view.physicalSize = const Size(402 * 2, 1000 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: b == Brightness.dark ? FcTheme.dark() : FcTheme.light(),
        // Reduce Motion: goldens capture end states, not mid-animation frames.
        home: MediaQuery(
          data: const MediaQueryData(size: Size(402, 1000), disableAnimations: true),
          child: Scaffold(body: Builder(builder: board)),
        ),
      ));
      await tester.pump(const Duration(seconds: 2));
      await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/components_${b.name}.png'));
    });

    testWidgets('today demo ${b.name}', skip: !hasSystemFont, (tester) async {
      await pumpShots(tester, data: ShotData.demo, brightness: b, reduceMotion: true);
      await tester.pump(const Duration(seconds: 2));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/today_demo_${b.name}.png'));
    });

    testWidgets('pantry, progress and game demo ${b.name}', skip: !hasSystemFont, (tester) async {
      final s = await pumpShots(tester, data: ShotData.demo, brightness: b, reduceMotion: true);
      for (final (i, name) in [(1, 'pantry'), (2, 'progress'), (3, 'game')]) {
        await s.tab(i);
        await s.popAll(); // a rank-up celebration may be on top of Game
        await settle(tester);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/${name}_demo_${b.name}.png'));
      }
    });

    testWidgets('tour spotlight ${b.name}', skip: !hasSystemFont, (tester) async {
      tester.view.physicalSize = const Size(402 * 2, 640 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: b == Brightness.dark ? FcTheme.dark() : FcTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(size: Size(402, 640), disableAnimations: true),
          child: Scaffold(
            body: Builder(builder: (context) {
              final c = context.fc;
              return Stack(children: [
                Padding(
                  padding: Insets.screen,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Gap.v24,
                    const PlateView(size: 140, progress: .7, items: [PlateItem(id: 1, art: FoodArt.egg, weight: 200), PlateItem(id: 2, art: FoodArt.broccoli, weight: 90)]),
                    Gap.v16,
                    MacroTrio(items: [(label: 'Protein', value: 96, target: 150, color: c.protein)]),
                    const SizedBox(height: 230),
                    FcCard(
                      padding: Insets.hv(Space.x4, Space.x1),
                      child: const Column(children: [
                        QuestCard(title: 'Hit your protein', subtitle: 'Protein was short on 4 of the last 7 days', xp: 30, state: QuestCardState.active, icon: FcIcons.protein),
                        QuestCard(title: '15-min walk', xp: 40, state: QuestCardState.upcoming, icon: FcIcons.walk, window: '7:50–8:05 PM'),
                      ]),
                    ),
                  ]),
                ),
                const Positioned.fill(child: SpotlightScrim(hole: Rect.fromLTWH(12, 20, 164, 164), passThrough: false)),
                Positioned(
                  left: Space.x4,
                  right: Space.x4,
                  top: 200,
                  child: TourCard(
                    title: 'Your day at a glance',
                    body: 'The rim shows how much of today you have eaten. It fills as you log.',
                    progress: const TourProgress(index: 1, total: 16, label: '2 / 16', semanticLabel: 'Step 2 of 16'),
                    skipLabel: 'Skip tour',
                    onSkip: () {},
                    backLabel: 'Back',
                    onBack: () {},
                    primaryLabel: 'Next',
                    onPrimary: () {},
                  ),
                ),
              ]);
            }),
          ),
        ),
      ));
      await tester.pump(const Duration(seconds: 2));
      await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/tour_spotlight_${b.name}.png'));
    });
  }
}

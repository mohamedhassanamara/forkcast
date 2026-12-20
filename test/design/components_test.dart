import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:material_ui/material_ui.dart';

/// Behaviour of the shared components, in both themes.
void main() {
  Future<void> pump(WidgetTester tester, Widget child, {Brightness brightness = Brightness.dark, bool reduceMotion = false}) async {
    await tester.pumpWidget(MaterialApp(
      theme: brightness == Brightness.dark ? FcTheme.dark() : FcTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion, size: const Size(402, 874)),
        child: Scaffold(body: SingleChildScrollView(child: Padding(padding: Insets.screen, child: child))),
      ),
    ));
    // Spinners, live dots and shimmer loop forever: pump time rather than settle.
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  }

  for (final b in Brightness.values) {
    group('${b.name} theme', () {
      testWidgets('FcButton: enabled taps, disabled and loading do not', (tester) async {
        var taps = 0;
        await pump(
          tester,
          brightness: b,
          Column(children: [
            FcButton(label: 'Go', onPressed: () => taps++),
            const FcButton(label: 'Off', onPressed: null),
            FcButton(label: 'Busy', loading: true, onPressed: () => taps++),
            for (final k in FcButtonKind.values) FcButton(label: k.name, kind: k, onPressed: () {}),
          ]),
        );
        await tester.tap(find.text('Go'));
        await tester.tap(find.text('Off'));
        await tester.pump();
        expect(taps, 1);
        expect(find.text('Busy'), findsNothing, reason: 'loading replaces the label with a spinner');
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        // Every button keeps a 44 pt touch target.
        for (final e in find.byType(FcButton).evaluate()) {
          expect(tester.getSize(find.byWidget(e.widget)).height, greaterThanOrEqualTo(Space.touch));
        }
      });

      testWidgets('FcIconButton has a 44 pt target and a label', (tester) async {
        await pump(tester, brightness: b, FcIconButton(icon: FcIcons.edit, label: 'Edit', onPressed: () {}));
        expect(tester.getSize(find.byType(FcIconButton)).shortestSide, greaterThanOrEqualTo(Space.touch));
        expect(find.bySemanticsLabel('Edit'), findsOneWidget);
      });

      testWidgets('Tappable rows are buttons; icon buttons read their label once', (tester) async {
        final handle = tester.ensureSemantics();
        await pump(
          tester,
          brightness: b,
          Column(children: [
            FcGroup(children: [FcRow(title: 'Profile', onTap: () {})]),
            FcIconButton(icon: FcIcons.back, label: 'Back', onPressed: () {}),
          ]),
        );
        expect(tester.getSemantics(find.byType(FcRow)), containsSemantics(isButton: true));
        expect(find.bySemanticsLabel('Back'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp(r'Back\s*Back')), findsNothing);
        handle.dispose();
      });

      testWidgets('MetricRing reports progress and fires once on crossing target', (tester) async {
        var hits = 0;
        Widget ring(double v) => MetricRing(value: v, target: 2000, onTargetHit: () => hits++, semanticLabel: '${v.round()} of 2000');
        await pump(tester, brightness: b, ring(1200));
        expect(find.bySemanticsLabel('1200 of 2000'), findsOneWidget);
        await pump(tester, brightness: b, ring(2100));
        await pump(tester, brightness: b, ring(2300));
        expect(hits, 1);
      });

      testWidgets('MacroBar says when a limit is over target, not only by colour', (tester) async {
        await pump(
          tester,
          brightness: b,
          const Column(children: [
            MacroBar(label: 'Protein', value: 96, target: 150, color: Colors.blue),
            MacroBar(label: 'Sodium', value: 2900, target: 2300, color: Colors.orange, unit: 'mg', limit: true),
          ]),
        );
        expect(find.bySemanticsLabel('Protein 96 of 150 g'), findsOneWidget);
        expect(find.bySemanticsLabel('Sodium 2900 of 2300 mg, over target'), findsOneWidget);
        // The bar fills its width (regression: it once collapsed to a dot).
        final bar = tester.getSize(find.byType(FcProgressBar).first);
        expect(bar.width, greaterThan(100));
      });

      testWidgets('MatchBadge shows a word and an icon for every result', (tester) async {
        await pump(tester, brightness: b, Wrap(children: [for (final r in MatchResult.values) MatchBadge(r)]));
        for (final r in MatchResult.values) {
          expect(find.textContaining(r.label), findsWidgets);
        }
        await pump(tester, brightness: b, const MatchBadge(MatchResult.win, live: true));
        expect(find.textContaining('Projected'), findsOneWidget);
      });

      testWidgets('RankBadge paints every tier and division', (tester) async {
        await pump(
          tester,
          brightness: b,
          Wrap(children: [
            for (var t = 0; t < RankGradients.tiers.length; t++)
              for (var d = 1; d <= 3; d++) RankBadge(tier: t, division: d, label: 'T$t D$d', size: 48),
          ]),
        );
        expect(find.byType(RankBadge), findsNWidgets(RankGradients.tiers.length * 3));
        expect(find.bySemanticsLabel('Rank T5 D3'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('QuestCard: every state renders, manual Done calls back', (tester) async {
        var done = 0;
        await pump(
          tester,
          brightness: b,
          Column(children: [
            for (final s in QuestCardState.values) QuestCard(title: 'Quest ${s.name}', xp: 40, state: s, icon: FcIcons.walk, subtitle: 'Do the thing'),
            QuestCard(title: 'Manual', xp: 20, state: QuestCardState.active, icon: FcIcons.quest, onDone: () => done++),
          ]),
        );
        for (final s in QuestCardState.values) {
          expect(find.bySemanticsLabel(RegExp('Quest ${s.name}')), findsOneWidget);
        }
        await tester.tap(find.text('Done'));
        expect(done, 1);
        expect(find.bySemanticsLabel(RegExp('Quest failed.*', dotAll: true)), findsOneWidget);
      });

      testWidgets('EntryRow swipes to delete', (tester) async {
        var deleted = 0;
        await pump(
          tester,
          brightness: b,
          MealSection(
            title: 'Lunch',
            onAdd: () {},
            entries: [MealEntryView(id: 1, name: 'Oats', meta: '60 g', kcal: 230, origin: FoodOrigin.verified, onDelete: () => deleted++)],
          ),
        );
        expect(find.text('Oats'), findsOneWidget);
        await tester.drag(find.text('Oats'), const Offset(-500, 0));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(deleted, 1);
      });

      testWidgets('MealSection shows an empty row when nothing is logged', (tester) async {
        await pump(tester, brightness: b, MealSection(title: 'Dinner', onAdd: () {}, entries: const []));
        expect(find.text('Nothing logged'), findsOneWidget);
      });

      testWidgets('Source and confidence badges are words, not colour only', (tester) async {
        await pump(
          tester,
          brightness: b,
          Wrap(children: [for (final o in FoodOrigin.values) SourceBadge(o), const ConfidenceBadge(0.4), const WarningChip('Grams unknown')]),
        );
        expect(find.text('Verified'), findsOneWidget);
        expect(find.text('AI'), findsOneWidget);
        expect(find.textContaining('40%'), findsOneWidget);
        expect(find.text('Grams unknown'), findsOneWidget);
      });

      testWidgets('FcSegmented and DateStrip report selection', (tester) async {
        String? picked;
        DateTime? day;
        final today = DateTime(2026, 12, 16);
        await pump(
          tester,
          brightness: b,
          Column(children: [
            FcSegmented<String>(values: const ['a', 'b'], selected: 'a', label: (v) => v.toUpperCase(), onChanged: (v) => picked = v),
            DateStrip(days: [for (var i = 0; i < 7; i++) DateTime(2026, 12, 14 + i)], selected: today, today: today, onSelect: (d) => day = d),
          ]),
        );
        await tester.tap(find.text('B'));
        await tester.tap(find.text('15'));
        expect(picked, 'b');
        expect(day, DateTime(2026, 12, 15));
      });

      testWidgets('NutrientChip marks partly unknown values', (tester) async {
        await pump(
          tester,
          brightness: b,
          const Row(children: [
            NutrientChip(label: 'Iron', ratio: 0.6, color: Colors.teal),
            NutrientChip(label: 'Zinc', ratio: 0.3, color: Colors.teal, completeness: 0.5),
          ]),
        );
        expect(find.bySemanticsLabel(RegExp('Zinc.*partly unknown', caseSensitive: false)), findsOneWidget);
      });

      testWidgets('EmptyState, StatTile, CodexCard, Skeleton render', (tester) async {
        await pump(
          tester,
          brightness: b,
          Column(children: [
            EmptyState(art: EmptyArt.plate, title: 'Nothing yet', message: 'Log a meal', action: FcButton(label: 'Add', onPressed: () {})),
            const StatTile(label: 'Streak', value: '12'),
            const CodexCard(label: 'Iron', tier: 2, days: 12, nextAt: 30),
            const Skeleton(height: 40),
          ]),
        );
        expect(find.text('Nothing yet'), findsOneWidget);
        expect(find.text('12'), findsOneWidget);
        expect(find.text('Iron'), findsOneWidget);
      });
    });
  }

  testWidgets('Confetti draws nothing when Reduce Motion is on', (tester) async {
    await pump(tester, reduceMotion: true, const SizedBox(height: 300, child: Confetti()));
    expect(find.descendant(of: find.byType(Confetti), matching: find.byType(CustomPaint)), findsNothing);
  });
}

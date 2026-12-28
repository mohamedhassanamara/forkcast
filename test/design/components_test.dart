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
        expect(tester.getSemantics(find.byType(FcRow)), isSemantics(isButton: true));
        expect(find.bySemanticsLabel('Back'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp(r'Back\s*Back')), findsNothing);
        handle.dispose();
      });

      testWidgets('PlateView says what is on it and survives every fill', (tester) async {
        for (final (n, progress, over) in [(0, 0.0, 0.0), (3, .4, 0.0), (12, 1.0, .3)]) {
          await pump(
            tester,
            brightness: b,
            PlateView(items: [for (var i = 0; i < n; i++) PlateItem(id: i, art: FoodArt.values[i], weight: 100 + i * 10)], progress: progress, overBy: over, semanticLabel: '$n foods'),
          );
          expect(find.bySemanticsLabel('$n foods'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      });

      testWidgets('MacroTrio says the amount, the target and when it is reached', (tester) async {
        await pump(
          tester,
          brightness: b,
          const MacroTrio(items: [
            (label: 'Protein', value: 96, target: 150, color: Colors.blue),
            (label: 'Fat', value: 70, target: 65, color: Colors.purple),
          ]),
        );
        expect(find.bySemanticsLabel('Protein 96 of 150 grams'), findsOneWidget);
        expect(find.bySemanticsLabel('Fat 70 of 65 grams, reached'), findsOneWidget);
      });

      testWidgets('MatchBadge shows a word and an icon for every result', (tester) async {
        await pump(tester, brightness: b, Wrap(children: [for (final r in MatchResult.values) MatchBadge(r)]));
        for (final r in MatchResult.values) {
          expect(find.textContaining(r.label), findsWidgets);
        }
        await pump(tester, brightness: b, const MatchBadge(MatchResult.win, live: true));
        expect(find.textContaining('Projected'), findsOneWidget);
      });

      testWidgets('RankMedal draws every tier and division', (tester) async {
        for (var t = 0; t < RankGradients.tiers.length; t++) {
          for (var d = 1; d <= 3; d++) {
            await pump(tester, brightness: b, RankMedal(tier: t, division: d, label: 'T$t D$d', size: 120));
            expect(find.bySemanticsLabel(RegExp('T$t D$d')), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
        }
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

      testWidgets('MealSection invites a food when nothing is logged', (tester) async {
        var added = 0;
        await pump(tester, brightness: b, MealSection(title: 'Dinner', onAdd: () => added++, entries: const []));
        expect(find.textContaining('kcal'), findsNothing, reason: 'no made-up zero');
        await tester.tap(find.bySemanticsLabel('Add to Dinner'));
        expect(added, 1);
      });

      testWidgets('Source badges are words, not colour only', (tester) async {
        await pump(
          tester,
          brightness: b,
          Wrap(children: [for (final o in FoodOrigin.values) SourceBadge(o), const WarningChip('Grams unknown')]),
        );
        expect(find.text('Verified'), findsOneWidget);
        expect(find.text('AI'), findsOneWidget);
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

      testWidgets('NutrientJar draws every level, lid and unknown state', (tester) async {
        await pump(
          tester,
          brightness: b,
          Wrap(children: [
            for (var lid = 0; lid < 4; lid++)
              for (final (ratio, known) in [(0.0, 1.0), (.5, 1.0), (1.2, 1.0), (.3, .2)]) NutrientJar(color: Colors.teal, ratio: ratio, known: known, tier: lid),
          ]),
        );
        expect(find.byType(NutrientJar), findsNWidgets(16));
        expect(tester.takeException(), isNull);
      });

      testWidgets('EmptyState and Skeleton render', (tester) async {
        await pump(
          tester,
          brightness: b,
          Column(children: [
            EmptyState(art: EmptyArt.plate, title: 'Nothing yet', message: 'Log a meal', action: FcButton(label: 'Add', onPressed: () {})),
            const Skeleton(height: 40),
          ]),
        );
        expect(find.text('Nothing yet'), findsOneWidget);
      });
    });
  }

  testWidgets('Confetti draws nothing when Reduce Motion is on', (tester) async {
    await pump(tester, reduceMotion: true, const SizedBox(height: 300, child: Confetti()));
    expect(find.descendant(of: find.byType(Confetti), matching: find.byType(CustomPaint)), findsNothing);
  });
}

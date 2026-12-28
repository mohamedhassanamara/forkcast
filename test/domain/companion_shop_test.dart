import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/domain/companion/companion.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/quest_generator.dart';
import 'package:forkcast/domain/game/shop.dart';

void main() {
  group('Fig', () {
    test('never repeats a line within a week, in any situation', () {
      for (final s in FigSituation.values) {
        var recent = <String, int>{};
        final said = <String, DateTime>{};
        for (var i = 0; i < 60; i++) {
          final day = DateTime(2026, 11, 1 + i);
          final l = Companion.pick(s, recent: recent, today: day);
          if (l == null) continue;
          if (said[l.id] case final last?) expect(daysBetween(last, day), greaterThanOrEqualTo(7), reason: l.text);
          said[l.id] = day;
          recent = Companion.prune({...recent, l.id: dateKey(day)}, day);
        }
        expect(said.length, greaterThanOrEqualTo(7), reason: s.name);
      }
    });

    test('keeps the same line all day', () {
      final day = DateTime(2026, 12, 10);
      final a = Companion.pick(FigSituation.morningEmpty, recent: const {}, today: day)!;
      final b = Companion.pick(FigSituation.morningEmpty, recent: {a.id: dateKey(day)}, today: day)!;
      expect(b.id, a.id);
    });

    test('one short sentence or two; never guilt, never hunger', () {
      final banned = RegExp(r'\b(hungry|starv|sad|sick|bad|guilt|cheat|fail|too much|too little|overeat|shame|fat|burn off|earned? (it|that))\b', caseSensitive: false);
      final seen = <String>{};
      for (final e in Companion.lines.entries) {
        for (final t in e.value) {
          expect(t.length, lessThanOrEqualTo(60), reason: t);
          expect(banned.hasMatch(t), isFalse, reason: t);
          expect(seen.add(t), isTrue, reason: 'duplicate: $t');
        }
      }
    });
  });

  group('shop', () {
    test('every item maps to real art, ids unique, nothing is food', () {
      expect(Shop.items.map((i) => i.id).toSet().length, Shop.items.length);
      for (final i in Shop.items) {
        switch (i.kind) {
          case ShopKind.theme:
            expect(AppSkin.parse(i.value).name, i.value);
          case ShopKind.outfit:
            expect(FigOutfit.parse(i.value).name, i.value);
          case ShopKind.frame:
            expect(MedalFrame.values.byName(i.value).name, i.value);
        }
        expect(i.price, greaterThan(0));
      }
    });

    test('coins: logging, quests and walks pay; calorie quests and empty days do not', () {
      expect(Shop.forDay(complete: true, mealSlots: 3, questsDone: const [QuestType.walk, QuestType.hitProtein]), 25);
      expect(Shop.forDay(complete: true, mealSlots: 0, questsDone: const []), 0);
      expect(Shop.forDay(complete: false, mealSlots: 1, questsDone: const [QuestType.bandStreak3, QuestType.weekendBand]), 0);
    });
  });
}

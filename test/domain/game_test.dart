import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/game/game_engine.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/dri.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/nutrients/nutrient_targets.dart';

void main() {
  final d0 = DateTime(2026, 11, 2);
  GameDay day(int i, MatchResult r, {bool complete = true, List<int> quests = const [], int walks = 0, DriftState? drift, double? tp, Set<String> codex = const {}}) =>
      GameDay(day: addDays(d0, i), result: r, complete: complete, weighedIn: true, questXp: quests, walkQuestsDone: walks, drift: drift, trendProgress: tp, codexHits: codex);

  test('levels', () {
    expect(Levels.levelFor(0), 1);
    expect(Levels.levelFor(99), 1);
    expect(Levels.levelFor(100), 2);
    expect(Levels.levelFor(300), 3);
    expect(Levels.progress(200), closeTo(0.5, 1e-9));
  });

  test('ranks and divisions', () {
    expect(const Rank(0).label, 'Sprout III');
    expect(const Rank(250).label, 'Sprout I');
    expect(Rank(Rank.maxPoints).label, 'Titan I');
    expect(const Rank(99).label, 'Sprout III');
    expect(const Rank(100).label, 'Sprout II');
    expect(const Rank(225).label, 'Sprout I');
    expect(Rank(Rank.floorOf(3)).label, 'Forager III');
  });

  test('XP: win 100, draw 40, loss 0 and never removes XP', () {
    final s = GameEngine.replay([day(0, MatchResult.win), day(1, MatchResult.draw), day(2, MatchResult.loss, complete: false)], const GameCounts(), const []);
    // 3 weigh-ins (30) + 2 complete days (40) + win + draw.
    expect(s.xp, 30 + 40 + 100 + 40);
    expect(s.weekRecords.values.first.toString(), '1–1–1');
  });

  test('loss never drops rank below the division floor', () {
    final days = [for (var i = 0; i < 5; i++) day(i, MatchResult.win), for (var i = 5; i < 20; i++) day(i, MatchResult.loss)];
    final s = GameEngine.replay(days, const GameCounts(), const []);
    expect(s.rankPoints, 100); // Sprout II floor reached at 125 RP.
  });

  test('streak shields: earned every 7 days (max 2), used on a missed day', () {
    final days = [
      for (var i = 0; i < 14; i++) day(i, MatchResult.win),
      day(14, MatchResult.loss, complete: false),
      day(15, MatchResult.win),
    ];
    final s = GameEngine.replay(days, const GameCounts(), const []);
    expect(s.shieldsUsed, 1);
    expect(s.shields, 1);
    expect(s.loggingStreak, 15);
    expect(s.unlocked.containsKey('streak_7'), isTrue);
    expect(s.unlocked.containsKey('week_of_wins'), isTrue);
  });

  test('rest days protect streaks and are not scored', () {
    final s = GameEngine.replay([day(0, MatchResult.win), day(1, MatchResult.rest, complete: false), day(2, MatchResult.win)], const GameCounts(), const []);
    expect(s.loggingStreak, 2);
    expect(s.weekRecords.values.first.toString(), '2–0–0');
  });

  test('plateau boss spawns, takes damage, and is defeated when the trend moves', () {
    final days = [
      day(0, MatchResult.draw, drift: DriftState.plateau),
      day(1, MatchResult.win, walks: 2, tp: 0.1),
      day(2, MatchResult.win, walks: 1, tp: 0.3),
    ];
    var s = GameEngine.replay(days.take(2).toList(), const GameCounts(), const []);
    expect(s.activeBoss!.hp, 1000 - 120 - 40);
    s = GameEngine.replay([...days, day(3, MatchResult.win, tp: 0.6)], const GameCounts(), const []);
    expect(s.activeBoss, isNull);
    expect(s.bosses.single.defeated, isTrue);
    expect(s.unlocked.containsKey('boss'), isTrue);
  });

  test('codex tiers', () {
    final days = [for (var i = 0; i < 10; i++) day(i, MatchResult.win, codex: {'iron_mg'})];
    final s = GameEngine.replay(days, const GameCounts(), const ['iron_mg']);
    expect(s.codexTier('iron_mg'), CodexTier.silver);
    expect(achievements.length, greaterThanOrEqualTo(25));
  });

  test('nutrient score with completeness and limits', () {
    final dri = DriTable({});
    final targets = {
      'iron_mg': const NutrientTarget(key: 'iron_mg', type: TargetType.minimum, value: 10, ul: 45, ulAppliesToFood: true),
      'magnesium_mg': const NutrientTarget(key: 'magnesium_mg', type: TargetType.minimum, value: 400, ul: 350),
      'sodium_mg': const NutrientTarget(key: 'sodium_mg', type: TargetType.limit, value: 2300),
    };
    expect(dri.keys, isEmpty);
    final full = NutrientScorer.score(NutrientTotals.of([{'iron_mg': 10, 'magnesium_mg': 800, 'sodium_mg': 1000}]), targets);
    expect(full.score, 100);
    expect(full.flags, isEmpty); // magnesium UL is supplemental-only.
    final salty = NutrientScorer.score(NutrientTotals.of([{'iron_mg': 10, 'magnesium_mg': 400, 'sodium_mg': 4000}]), targets);
    expect(salty.score, 95);
    final partial = NutrientTotals.of([{'iron_mg': 5}, {'iron_mg': null, 'magnesium_mg': 200}]);
    expect(partial.completeness('iron_mg'), 0.5);
    final ps = NutrientScorer.score(partial, targets);
    expect(ps.score, closeTo(50, 1e-9));
    expect(ps.completeness, closeTo(0.5, 1e-9));
  });

  test('nutrient targets: fiber scales with kcal; magnesium note explains UL', () {
    final dri = DriTable.fromJson({
      'nutrients': {
        'magnesium_mg': {'kind': 'rda', 'male': [400, 420, 420, 420], 'female': [310, 320, 320, 320], 'ul': [350, 350, 350, 350], 'ul_scope': 'supplemental'},
      },
    });
    final t = NutrientTargets.build(dri: dri, sex: Sex.male, age: 25, kcal: 2500);
    expect(t[NutrientKeys.fiber]!.value, 35);
    expect(t[NutrientKeys.magnesium]!.note, contains('supplements only'));
    expect(t[NutrientKeys.magnesium]!.ulAppliesToFood, isFalse);
  });
}

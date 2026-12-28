import 'dart:math' as math;

import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';

// ---------------------------------------------------------------------------
// Levels
// ---------------------------------------------------------------------------

abstract final class Levels {
  /// Cumulative XP needed to reach [level] (level 1 = 0 XP).
  static int xpForLevel(int level) => 50 * level * (level - 1);

  static int levelFor(int xp) {
    var l = 1;
    while (xpForLevel(l + 1) <= xp) {
      l++;
    }
    return l;
  }

  static double progress(int xp) {
    final l = levelFor(xp);
    final a = xpForLevel(l);
    final b = xpForLevel(l + 1);
    return (xp - a) / (b - a);
  }
}

// ---------------------------------------------------------------------------
// Ranks
// ---------------------------------------------------------------------------

enum RankTier {
  sprout('Sprout'),
  forager('Forager'),
  hunter('Hunter'),
  chef('Chef'),
  alchemist('Alchemist'),
  titan('Titan');

  const RankTier(this.label);
  final String label;
}

class Rank {
  const Rank(this.points);

  /// Division 0 (Sprout III) costs [baseCost] points; each later division
  /// costs [costStep] more, so the top ranks take months, not weeks.
  static const baseCost = 100;
  static const costStep = 25;
  static const divisions = 18;

  /// Points needed to enter division [i].
  static int floorOf(int i) => baseCost * i + costStep * i * (i - 1) ~/ 2;
  static int costOf(int i) => baseCost + costStep * i;
  static final maxPoints = floorOf(divisions) - 1;

  final int points;
  int get divisionIndex {
    var i = 0;
    while (i < divisions - 1 && points >= floorOf(i + 1)) {
      i++;
    }
    return i;
  }

  RankTier get tier => RankTier.values[divisionIndex ~/ 3];

  /// 3 = III (lowest), 1 = I (highest).
  int get division => 3 - divisionIndex % 3;
  String get divisionLabel => const {3: 'III', 2: 'II', 1: 'I'}[division]!;
  String get label => '${tier.label} $divisionLabel';
  int get divisionFloor => floorOf(divisionIndex);
  int get divisionCost => costOf(divisionIndex);
  double get progress => math.min(1, (points - divisionFloor) / divisionCost);
}

// ---------------------------------------------------------------------------
// Codex
// ---------------------------------------------------------------------------

enum CodexTier { none, bronze, silver, gold }

abstract final class Codex {
  static const bronzeDays = 3;
  static const silverDays = 10;
  static const goldDays = 30;

  static CodexTier tierFor(int days) {
    if (days >= goldDays) return CodexTier.gold;
    if (days >= silverDays) return CodexTier.silver;
    if (days >= bronzeDays) return CodexTier.bronze;
    return CodexTier.none;
  }
}

// ---------------------------------------------------------------------------
// Boss
// ---------------------------------------------------------------------------

class BossState {
  const BossState({required this.startedOn, required this.hp, this.defeatedOn});
  static const maxHp = 1000;
  static const walkDamage = 60;
  static const completeDayDamage = 40;
  static const trendMovingDamage = 100;
  static const defeatXp = 500;

  final DateTime startedOn;
  final int hp;
  final DateTime? defeatedOn;
  bool get defeated => defeatedOn != null;
}

// ---------------------------------------------------------------------------
// Replay
// ---------------------------------------------------------------------------

class GameDay {
  const GameDay({
    required this.day,
    required this.result,
    this.complete = false,
    this.closedByUser = false,
    this.weighedIn = false,
    this.questXp = const [],
    this.walkQuestsDone = 0,
    this.codexHits = const {},
    this.drift,
    this.trendProgress,
    this.proteinHit = false,
    this.fiberHit = false,
    this.coins = 0,
  });

  final DateTime day;

  /// Null while the day is still in play.
  final MatchResult? result;
  final bool complete;
  final bool closedByUser;
  final bool weighedIn;

  /// XP of each completed quest that day.
  final List<int> questXp;
  final int walkQuestsDone;

  /// Codex nutrients at ≥ 100% of target that day.
  final Set<String> codexHits;
  final DriftState? drift;

  /// 14-day slope as a fraction of the goal rate (1.0 = on plan).
  final double? trendProgress;
  final bool proteinHit;
  final bool fiberHit;

  /// Coins from `Shop.forDay`.
  final int coins;
}

class GameCounts {
  const GameCounts({
    this.captures = 0,
    this.logEntries = 0,
    this.recipes = 0,
    this.customFoods = 0,
    this.templates = 0,
  });
  final int captures;
  final int logEntries;
  final int recipes;
  final int customFoods;
  final int templates;
}

class XpEvent {
  const XpEvent(this.day, this.amount, this.reason);
  final DateTime day;
  final int amount;
  final String reason;
}

class Record {
  int w = 0;
  int d = 0;
  int l = 0;
  void add(MatchResult r) {
    switch (r) {
      case MatchResult.win:
        w++;
      case MatchResult.draw || MatchResult.underFueled:
        d++;
      case MatchResult.loss:
        l++;
      case MatchResult.rest || MatchResult.pending:
        break;
    }
  }

  @override
  String toString() => '$w–$d–$l';
}

class Achievement {
  const Achievement(this.id, this.title, this.description, this.icon);
  final String id;
  final String title;
  final String description;
  final String icon;
}

const achievements = <Achievement>[
  Achievement('first_log', 'First bite', 'Log your first food.', '🍽️'),
  Achievement('first_capture', 'Snap & paste', 'Import your first AI capture.', '📋'),
  Achievement('first_win', 'First Win', 'Win your first daily match.', '🏆'),
  Achievement('first_recipe', 'Home cook', 'Save your first recipe.', '🥘'),
  Achievement('recipes_10', 'Recipe book', 'Save 10 recipes.', '📖'),
  Achievement('custom_food', 'Pantry builder', 'Create a custom food.', '✏️'),
  Achievement('template', 'Creature of habit', 'Save a meal template.', '🔁'),
  Achievement('streak_7', 'One full week', '7-day logging streak.', '🔥'),
  Achievement('streak_30', 'Habit formed', '30-day logging streak.', '🔥'),
  Achievement('streak_100', 'Centurion', '100-day logging streak.', '💯'),
  Achievement('win_streak_3', 'Hat-trick', '3 Wins in a row.', '🎩'),
  Achievement('week_of_wins', 'Perfect week', '7 Wins in a row.', '🌟'),
  Achievement('comeback', 'Comeback kid', 'Win right after 3 tough days.', '💪'),
  Achievement('iron_gold', 'Iron Gold', 'Iron card reaches Gold.', '🧲'),
  Achievement('codex_5_silver', 'Collector', '5 Codex cards at Silver or better.', '🃏'),
  Achievement('codex_all_gold', 'Alchemist’s Codex', 'Every Codex card at Gold.', '👑'),
  Achievement('boss', 'Plateau breaker', 'Defeat a Plateau Boss.', '🐉'),
  Achievement('walks_10', 'Stroller', 'Complete 10 walk quests.', '🚶'),
  Achievement('walks_100', 'Trailblazer', 'Complete 100 walk quests.', '🥾'),
  Achievement('weighins_30', 'Data driven', '30 weigh-ins.', '⚖️'),
  Achievement('level_10', 'Level 10', 'Reach level 10.', '⬆️'),
  Achievement('rank_chef', 'Chef', 'Reach the Chef tier.', '👨‍🍳'),
  Achievement('protein_week', 'Protein week', 'Hit protein 7 days in a row.', '🥩'),
  Achievement('fiber_10', 'Fiber fan', 'Hit fiber on 10 days.', '🥦'),
  Achievement('season_winner', 'Season winner', '12+ Wins in one 4-week season.', '🏅'),
  Achievement('closer', 'Closer', 'Close 30 days yourself.', '✅'),
];

class GameState {
  GameState();

  int xp = 0;
  int rankPoints = 0;
  int loggingStreak = 0;
  int bestLoggingStreak = 0;
  int winStreak = 0;
  int bestWinStreak = 0;
  int shields = 0;
  int shieldsUsed = 0;
  int walksDone = 0;
  int weighIns = 0;
  int closedDays = 0;
  int fiberDays = 0;

  /// Coins ever earned; what is left depends on the stored purchases.
  int coinsEarned = 0;
  int proteinStreak = 0;
  int bestProteinStreak = 0;
  final Map<String, int> codexDays = {};
  final Map<String, DateTime> unlocked = {};
  final List<XpEvent> xpEvents = [];
  final Map<int, Record> weekRecords = {};
  final Map<int, Record> monthRecords = {};
  final Map<int, Record> seasonRecords = {};
  final List<BossState> bosses = [];
  DateTime? seasonStart;
  DateTime? lastRankUp;

  int get level => Levels.levelFor(xp);
  Rank get rank => Rank(rankPoints);
  BossState? get activeBoss => bosses.isNotEmpty && !bosses.last.defeated ? bosses.last : null;
  CodexTier codexTier(String key) => Codex.tierFor(codexDays[key] ?? 0);
  int seasonIndex(DateTime d) => seasonStart == null ? 0 : daysBetween(seasonStart!, d) ~/ 28;
}

abstract final class GameEngine {
  static const xpWin = 100;
  static const xpDraw = 40;
  static const xpWeighIn = 10;
  static const xpCompleteDay = 20;
  static const xpCodexTier = 30;
  static const maxShields = 2;

  /// Replay all days (sorted ascending) into a game state. Pure.
  static GameState replay(List<GameDay> days, GameCounts counts, Iterable<String> codexKeys) {
    final s = GameState();
    final sorted = [...days]..sort((a, b) => a.day.compareTo(b.day));
    if (sorted.isNotEmpty) s.seasonStart = dayOf(sorted.first.day);
    var lossesInRow = 0;

    void xp(DateTime d, int amount, String reason) {
      if (amount <= 0) return;
      s.xp += amount;
      s.xpEvents.add(XpEvent(d, amount, reason));
    }

    void unlock(String id, DateTime d) => s.unlocked.putIfAbsent(id, () => d);

    for (final g in sorted) {
      final d = dayOf(g.day);
      if (g.weighedIn) {
        s.weighIns++;
        xp(d, xpWeighIn, 'Weigh-in');
      }
      for (final q in g.questXp) {
        xp(d, q, 'Quest');
      }
      s.walksDone += g.walkQuestsDone;
      s.coinsEarned += g.coins;
      if (g.closedByUser) s.closedDays++;
      if (g.fiberHit) s.fiberDays++;
      if (g.proteinHit) {
        s.proteinStreak++;
        s.bestProteinStreak = math.max(s.bestProteinStreak, s.proteinStreak);
      } else if (g.result != null) {
        s.proteinStreak = 0;
      }

      // Codex.
      for (final k in g.codexHits) {
        final before = Codex.tierFor(s.codexDays[k] ?? 0);
        s.codexDays[k] = (s.codexDays[k] ?? 0) + 1;
        final after = Codex.tierFor(s.codexDays[k]!);
        if (after != before) xp(d, xpCodexTier, 'Codex ${after.name}');
      }

      // Boss.
      final boss = s.activeBoss;
      if (boss == null && g.drift == DriftState.plateau) {
        s.bosses.add(BossState(startedOn: d, hp: BossState.maxHp));
      } else if (boss != null) {
        var hp = boss.hp;
        hp -= g.walkQuestsDone * BossState.walkDamage;
        if (g.complete) hp -= BossState.completeDayDamage;
        final tp = g.trendProgress;
        if (tp != null && tp >= 0.25) hp -= BossState.trendMovingDamage;
        final defeated = (tp != null && tp >= 0.5) || hp <= 0;
        s.bosses[s.bosses.length - 1] = BossState(startedOn: boss.startedOn, hp: defeated ? 0 : math.max(1, hp), defeatedOn: defeated ? d : null);
        if (defeated) {
          xp(d, BossState.defeatXp, 'Plateau Boss defeated');
          unlock('boss', d);
        }
      }

      final r = g.result;
      if (r == null) continue; // still in play

      // Records.
      final wk = dateKey(addDays(d, -(d.weekday - 1)));
      s.weekRecords.putIfAbsent(wk, Record.new).add(r);
      s.monthRecords.putIfAbsent(d.year * 100 + d.month, Record.new).add(r);
      s.seasonRecords.putIfAbsent(s.seasonIndex(d), Record.new).add(r);

      // Logging streak with shields; rest days are protected.
      if (r == MatchResult.rest) {
        // Streak unchanged.
      } else if (g.complete) {
        s.loggingStreak++;
        if (s.loggingStreak % 7 == 0 && s.shields < maxShields) s.shields++;
        xp(d, xpCompleteDay, 'Complete day');
      } else if (s.shields > 0) {
        s.shields--;
        s.shieldsUsed++;
      } else {
        s.loggingStreak = 0;
      }
      s.bestLoggingStreak = math.max(s.bestLoggingStreak, s.loggingStreak);

      // Match XP, rank points and win streak.
      final rankBefore = s.rank;
      final questRp = math.min(15, g.questXp.length * 5);
      switch (r) {
        case MatchResult.win:
          xp(d, xpWin, 'Win');
          s.rankPoints += 25 + questRp;
          s.winStreak++;
          if (lossesInRow >= 3) unlock('comeback', d);
          lossesInRow = 0;
          unlock('first_win', d);
        case MatchResult.draw:
          xp(d, xpDraw, 'Draw');
          s.rankPoints += 8 + questRp;
          s.winStreak = 0;
          lossesInRow = 0;
        case MatchResult.loss:
          s.rankPoints = math.max(rankBefore.divisionFloor, s.rankPoints - 10 + questRp);
          s.winStreak = 0;
          lossesInRow++;
        case MatchResult.underFueled:
          s.rankPoints += questRp;
        case MatchResult.rest || MatchResult.pending:
          break;
      }
      s.rankPoints = math.min(s.rankPoints, Rank.maxPoints);
      if (s.rank.divisionIndex > rankBefore.divisionIndex) s.lastRankUp = d;
      s.bestWinStreak = math.max(s.bestWinStreak, s.winStreak);

      // Achievements depending on running state.
      if (s.loggingStreak >= 7) unlock('streak_7', d);
      if (s.loggingStreak >= 30) unlock('streak_30', d);
      if (s.loggingStreak >= 100) unlock('streak_100', d);
      if (s.winStreak >= 3) unlock('win_streak_3', d);
      if (s.winStreak >= 7) unlock('week_of_wins', d);
      if ((s.seasonRecords[s.seasonIndex(d)]?.w ?? 0) >= 12) unlock('season_winner', d);
    }

    final last = sorted.isEmpty ? DateTime(2000) : dayOf(sorted.last.day);
    final keys = codexKeys.toList();
    if (s.codexTier('iron_mg') == CodexTier.gold) unlock('iron_gold', last);
    if (keys.where((k) => s.codexTier(k).index >= CodexTier.silver.index).length >= 5) unlock('codex_5_silver', last);
    if (keys.isNotEmpty && keys.every((k) => s.codexTier(k) == CodexTier.gold)) unlock('codex_all_gold', last);
    if (s.walksDone >= 10) unlock('walks_10', last);
    if (s.walksDone >= 100) unlock('walks_100', last);
    if (s.weighIns >= 30) unlock('weighins_30', last);
    if (s.level >= 10) unlock('level_10', last);
    if (s.rank.tier.index >= RankTier.chef.index) unlock('rank_chef', last);
    if (s.bestProteinStreak >= 7) unlock('protein_week', last);
    if (s.fiberDays >= 10) unlock('fiber_10', last);
    if (s.closedDays >= 30) unlock('closer', last);
    if (counts.logEntries > 0) unlock('first_log', last);
    if (counts.captures > 0) unlock('first_capture', last);
    if (counts.recipes > 0) unlock('first_recipe', last);
    if (counts.recipes >= 10) unlock('recipes_10', last);
    if (counts.customFoods > 0) unlock('custom_food', last);
    if (counts.templates > 0) unlock('template', last);
    return s;
  }
}

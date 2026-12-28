import 'package:forkcast/domain/engine/targets.dart';
import 'package:forkcast/domain/entities/enums.dart';

enum MatchResult {
  win('Win'),
  draw('Draw'),
  loss('Loss'),
  underFueled('Under-fueled'),
  rest('Rest day'),
  pending('In play');

  const MatchResult(this.label);
  final String label;
}

class DayScoreInput {
  const DayScoreInput({
    required this.goalType,
    required this.kcal,
    required this.kcalTarget,
    required this.floorKcal,
    required this.proteinG,
    required this.proteinTargetG,
    required this.nutrientScore,
    required this.mealSlotsLogged,
    required this.complete,
    required this.weighedIn,
    this.steps,
    this.stepGoal,
    this.walkQuestsDone = 0,
    this.walkQuestsTotal = 0,
    this.restDay = false,
    this.winsPaused = false,
  });

  final GoalType goalType;
  final double kcal;
  final double kcalTarget;
  final double floorKcal;
  final double proteinG;
  final double proteinTargetG;

  /// 0..100 from `NutrientScorer`.
  final double nutrientScore;
  final int mealSlotsLogged;
  final bool complete;
  final bool weighedIn;
  final int? steps;
  final int? stepGoal;
  final int walkQuestsDone;
  final int walkQuestsTotal;
  final bool restDay;

  /// Calorie-based wins paused by the under-fueling guardrail.
  final bool winsPaused;
}

class DayScore {
  const DayScore({required this.score, required this.result, required this.components, required this.inBand, required this.note});
  final double score;
  final MatchResult result;
  final Map<String, double> components;
  final bool inBand;
  final String? note;

  Map<String, Object?> toJson() => {
        'score': score,
        'result': result.name,
        'components': components,
        'inBand': inBand,
        'note': note,
      };
}

abstract final class DayScoring {
  static const weights = {
    'calories': 30.0,
    'protein': 20.0,
    'nutrients': 15.0,
    'activity': 15.0,
    'logging': 10.0,
    'weighIn': 10.0,
  };

  static DayScore score(DayScoreInput i) {
    if (i.restDay) {
      return const DayScore(score: 0, result: MatchResult.rest, components: {}, inBand: false, note: 'Rest day — not scored, streak protected.');
    }
    final band = TargetEngine.band(i.kcalTarget, i.goalType);
    final inBand = i.kcal >= band.lo && i.kcal <= band.hi;
    final dev = i.kcalTarget <= 0 ? 1.0 : (i.kcal - i.kcalTarget).abs() / i.kcalTarget;
    final underFloor = i.kcal < i.floorKcal;

    final c = <String, double>{};
    // Calories: full inside the band, linear to 0 at 20% off.
    if (underFloor) {
      c['calories'] = 0;
    } else if (inBand) {
      c['calories'] = weights['calories']!;
    } else {
      final bandPct = i.goalType == GoalType.maintain ? 0.10 : 0.07;
      final f = 1 - ((dev - bandPct) / (0.20 - bandPct)).clamp(0.0, 1.0);
      c['calories'] = weights['calories']! * f;
    }
    final pr = i.proteinTargetG <= 0 ? 1.0 : (i.proteinG / (0.9 * i.proteinTargetG)).clamp(0.0, 1.0);
    c['protein'] = weights['protein']! * pr;
    c['nutrients'] = weights['nutrients']! * (i.nutrientScore / 100).clamp(0.0, 1.0);

    final parts = <double>[];
    if (i.steps != null && i.stepGoal != null && i.stepGoal! > 0) {
      parts.add((i.steps! / i.stepGoal!).clamp(0.0, 1.0));
    }
    if (i.walkQuestsTotal > 0) parts.add(i.walkQuestsDone / i.walkQuestsTotal);
    c['activity'] = weights['activity']! * (parts.isEmpty ? 0.5 : parts.reduce((a, b) => a + b) / parts.length);
    c['logging'] = weights['logging']! * (i.complete ? 1.0 : (i.mealSlotsLogged / 3).clamp(0.0, 1.0) * 0.6);
    c['weighIn'] = i.weighedIn ? weights['weighIn']! : 0;

    final score = c.values.fold<double>(0, (a, b) => a + b);

    MatchResult result;
    String? note;
    if (!i.complete) {
      result = MatchResult.loss;
      note = 'The day wasn’t fully logged.';
    } else if (underFloor) {
      result = MatchResult.underFueled;
      note = 'Intake was under your safety floor (${i.floorKcal.round()} kcal). Fueling enough matters more than any score.';
    } else if (score < 45 || dev > 0.20) {
      result = MatchResult.loss;
    } else if (score >= 70 && inBand && !i.winsPaused) {
      result = MatchResult.win;
    } else {
      result = MatchResult.draw;
      if (i.winsPaused && score >= 70 && inBand) {
        note = 'Wins are paused until intake is back above your floor for a few days.';
      }
    }
    return DayScore(score: score, result: result, components: c, inBand: inBand, note: note);
  }

  /// Live projection during the day.
  static ({MatchResult projected, String text}) project({
    required GoalType goalType,
    required double kcal,
    required double kcalTarget,
    required double proteinG,
    required double proteinTargetG,
  }) {
    final band = TargetEngine.band(kcalTarget, goalType);
    final kcalLeft = (kcalTarget - kcal).round();
    final proteinLeft = (proteinTargetG * 0.9 - proteinG).ceil();
    if (kcal > band.hi) {
      final over = (kcal - band.hi).round();
      if (kcal > kcalTarget * 1.2) {
        return (projected: MatchResult.loss, text: 'Over the band by $over kcal — log the rest honestly; tomorrow is a new match.');
      }
      return (projected: MatchResult.draw, text: '$over kcal over the band — a Draw is still on.');
    }
    if (kcal < kcalTarget / 3) {
      return (projected: MatchResult.pending, text: 'Too early to call: $kcalLeft kcal${proteinLeft > 0 ? ' and $proteinLeft g protein' : ''} to go.');
    }
    final p = proteinLeft > 0 ? ' and $proteinLeft g protein' : '';
    if (kcalLeft <= 0) {
      return (projected: MatchResult.win, text: 'In the band — on pace for a Win${proteinLeft > 0 ? '; $proteinLeft g protein to go' : ''}.');
    }
    return (projected: MatchResult.win, text: 'On pace for a Win: $kcalLeft kcal$p left.');
  }
}

enum WeeklyVerdict { win, draw, loss, unknown }

abstract final class WeeklyVerdicts {
  /// Uses the trend only, never single weigh-ins.
  static WeeklyVerdict verdict({required GoalType goal, required double? trendStart, required double? trendEnd}) {
    if (trendStart == null || trendEnd == null) return WeeklyVerdict.unknown;
    final d = trendEnd - trendStart;
    switch (goal) {
      case GoalType.maintain:
        if (d.abs() < 0.25) return WeeklyVerdict.win;
        if (d.abs() < 0.5) return WeeklyVerdict.draw;
        return WeeklyVerdict.loss;
      case GoalType.lose:
        if (d <= -0.1) return WeeklyVerdict.win;
        if (d < 0.1) return WeeklyVerdict.draw;
        return WeeklyVerdict.loss;
      case GoalType.gain:
        if (d >= 0.05) return WeeklyVerdict.win;
        if (d > -0.1) return WeeklyVerdict.draw;
        return WeeklyVerdict.loss;
    }
  }
}

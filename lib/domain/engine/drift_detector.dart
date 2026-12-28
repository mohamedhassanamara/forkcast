import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';

enum DriftState {
  insufficientData('Gathering data'),
  onTrack('On track'),
  driftingSlow('Slower than planned'),
  driftingFast('Faster than planned'),
  driftingWrongWay('Moving the wrong way'),
  plateau('Plateau'),
  adherenceProblem('Logging gaps');

  const DriftState(this.label);
  final String label;
}

class DriftInputs {
  const DriftInputs({
    required this.goalType,
    required this.goalRateKgWeek,
    required this.weighIns14,
    required this.completeDays14,
    required this.slope14,
    required this.slope28,
    required this.slope10,
    required this.inBandFraction14,
    required this.overFraction14,
    required this.underFraction14,
  });

  final GoalType goalType;

  /// Signed planned rate (negative to lose).
  final double goalRateKgWeek;
  final int weighIns14;
  final int completeDays14;
  final double? slope14;
  final double? slope28;
  final double? slope10;

  /// Of complete days in the last 14: share inside the calorie band.
  final double inBandFraction14;

  /// Of complete days: share above / below the band.
  final double overFraction14;
  final double underFraction14;
}

class DriftResult {
  const DriftResult(this.state, this.reason);
  final DriftState state;
  final String reason;
}

abstract final class DriftDetector {
  static DriftResult detect(DriftInputs i) {
    String f(double? x) => x == null ? '?' : '${x >= 0 ? '+' : ''}${x.toStringAsFixed(2)}';
    if (i.weighIns14 < 7 || i.slope14 == null) {
      return DriftResult(DriftState.insufficientData, i.weighIns14 == 0 ? 'Weigh in a few mornings a week. Seven in two weeks are enough to read your trend.' : '${plural(i.weighIns14, 'weigh-in')} in the last 14 days. Seven are enough to read your trend.');
    }
    if (i.completeDays14 < 5) {
      return DriftResult(DriftState.insufficientData, 'Only ${plural(i.completeDays14, 'complete logging day')} in the last 14. Five are needed.');
    }
    final s14 = i.slope14!;
    final goodLogging = i.completeDays14 >= 10;

    if (i.goalType == GoalType.maintain) {
      if (s14.abs() < 0.15) {
        return DriftResult(DriftState.onTrack, 'Weight steady (${f(s14)} kg/week).');
      }
      if (!goodLogging) {
        return DriftResult(DriftState.adherenceProblem, 'Weight moving ${f(s14)} kg/week with only ${plural(i.completeDays14, 'complete day')} logged. Fuller logging comes first.');
      }
      return DriftResult(DriftState.driftingWrongWay, 'Weight moving ${f(s14)} kg/week while maintaining.');
    }

    final goal = i.goalRateKgWeek;
    final dir = goal.sign;
    final rel = s14 / goal; // 1.0 = exactly on plan
    if ((s14 - goal).abs() <= 0.35 * goal.abs()) {
      return DriftResult(DriftState.onTrack, 'Trend ${f(s14)} kg/week vs plan ${f(goal)}.');
    }

    final cutting = i.goalType == GoalType.lose;
    final wrongIntake = cutting ? i.overFraction14 >= 0.5 : i.underFraction14 >= 0.5;
    if (!goodLogging || wrongIntake) {
      final why = !goodLogging
          ? 'only ${i.completeDays14} of 14 days fully logged'
          : 'intake mostly ${cutting ? 'above' : 'below'} target';
      return DriftResult(DriftState.adherenceProblem, 'Off plan (${f(s14)} kg/week), $why. Those come before any change of target.');
    }

    final adherenceGood = i.completeDays14 / 14 >= 0.8 && i.inBandFraction14 >= 0.8;
    if (i.slope28 != null && i.slope28!.abs() < 0.1 && adherenceGood) {
      return DriftResult(DriftState.plateau, '28-day trend flat (${f(i.slope28)} kg/week) despite good adherence.');
    }

    final s10 = i.slope10 ?? s14;
    if (s14.sign == -dir && s10.sign == -dir && s10.abs() >= 0.05) {
      return DriftResult(DriftState.driftingWrongWay, 'Trend moving ${f(s14)} kg/week, against your goal, for 10+ days.');
    }
    if (rel < 0.65) {
      return DriftResult(DriftState.driftingSlow, 'Trend ${f(s14)} kg/week is under 65% of the plan (${f(goal)}).');
    }
    if (rel > 1.35) {
      return DriftResult(DriftState.driftingFast, 'Trend ${f(s14)} kg/week is faster than the plan (${f(goal)}).');
    }
    return DriftResult(DriftState.onTrack, 'Trend ${f(s14)} kg/week vs plan ${f(goal)}.');
  }
}

// ---------------------------------------------------------------------------
// Advice policy
// ---------------------------------------------------------------------------

enum AdviceType {
  keepGoing,
  logMore,
  weighInMore,
  raiseSteps,
  scheduleWalks,
  lowerCalories,
  raiseCalories,
  dietBreak,
  reviewWeek,
  shortSleep,
  activityDrop,
  underFueled,
  recomp,
  trainingDay,
}

class EngineAdvice {
  const EngineAdvice({
    required this.type,
    required this.title,
    required this.why,
    required this.priority,
    this.stepGoalDelta = 0,
    this.kcalDelta = 0,
    this.walksPerDay = 1,
  });

  final AdviceType type;
  final String title;
  final String why;

  /// Higher is more important.
  final int priority;
  final int stepGoalDelta;
  final int kcalDelta;
  final int walksPerDay;
}

class AdviceContext {
  const AdviceContext({
    required this.goalType,
    required this.drift,
    this.weeksInState = 0,
    this.stepGoalAlreadyRaised = false,
    this.weeksInDeficit = 0,
    this.atFloor = false,
    this.shortSleepLastNight = false,
    this.stepsDropPct,
    this.elevatedRestingHr = false,
    this.underFueledDays7 = 0,
    this.recomp = false,
    this.heavyTrainingToday = false,
  });

  final GoalType goalType;
  final DriftResult drift;

  /// Consecutive weekly check-ins the state has persisted.
  final int weeksInState;
  final bool stepGoalAlreadyRaised;
  final int weeksInDeficit;
  final bool atFloor;
  final bool shortSleepLastNight;

  /// Percent change of 14-day average steps vs the prior 14 days (negative =
  /// drop).
  final double? stepsDropPct;
  final bool elevatedRestingHr;
  final int underFueledDays7;

  /// Weight flat but body-fat % falling.
  final bool recomp;
  final bool heavyTrainingToday;
}

abstract final class AdvicePolicy {
  static int walksFor(DriftState s) => switch (s) {
        DriftState.driftingSlow || DriftState.plateau => 2,
        DriftState.driftingWrongWay => 3,
        _ => 1,
      };

  static List<EngineAdvice> build(AdviceContext c) {
    final out = <EngineAdvice>[];
    final s = c.drift.state;
    final cutting = c.goalType == GoalType.lose;
    final bulking = c.goalType == GoalType.gain;
    final walks = walksFor(s);

    if (c.underFueledDays7 >= 3) {
      out.add(const EngineAdvice(
        type: AdviceType.underFueled,
        title: 'Fuel up a bit more',
        why: 'Intake was under your safety floor on 3+ of the last 7 days. Eating enough protects training, mood and muscle.',
        priority: 100,
      ));
    }

    switch (s) {
      case DriftState.insufficientData:
        out.add(EngineAdvice(type: AdviceType.weighInMore, title: 'Build your baseline', why: c.drift.reason, priority: 50));
      case DriftState.adherenceProblem:
        out.add(EngineAdvice(
          type: AdviceType.logMore,
          title: 'Fix logging before changing targets',
          why: c.drift.reason,
          priority: 80,
        ));
      case DriftState.onTrack:
        out.add(EngineAdvice(type: AdviceType.keepGoing, title: 'Right on plan', why: c.drift.reason, priority: 10));
      case DriftState.driftingSlow || DriftState.plateau:
        if (cutting) {
          if (c.weeksInDeficit >= 8 || (c.elevatedRestingHr && c.weeksInDeficit >= 6)) {
            out.add(EngineAdvice(
              type: AdviceType.dietBreak,
              title: 'Time for a 1–2 week diet break',
              why: '${c.weeksInDeficit} weeks in a deficit${c.elevatedRestingHr ? ' and resting heart rate is up' : ''}. Eating at maintenance briefly helps recovery and adherence.',
              priority: 85,
            ));
          }
          if (!c.stepGoalAlreadyRaised || c.weeksInState < 2) {
            out.add(EngineAdvice(
              type: AdviceType.raiseSteps,
              title: 'Move a bit more first',
              why: '${c.drift.reason} Adding ~1,750 steps a day is the gentlest lever.',
              priority: 75,
              stepGoalDelta: 1750,
              walksPerDay: walks,
            ));
          } else if (!c.atFloor) {
            out.add(EngineAdvice(
              type: AdviceType.lowerCalories,
              title: 'Small calorie adjustment',
              why: '${c.drift.reason} Steps are already up, so the next check-in lowers the target by ~125 kcal.',
              priority: 70,
              kcalDelta: -125,
              walksPerDay: walks,
            ));
          }
        } else if (bulking) {
          out.add(EngineAdvice(
            type: AdviceType.raiseCalories,
            title: 'Add a little more food',
            why: '${c.drift.reason} The next check-in adds ~125 kcal.',
            priority: 70,
            kcalDelta: 125,
          ));
        }
        out.add(EngineAdvice(
          type: AdviceType.scheduleWalks,
          title: 'Walks scheduled today',
          why: 'Short walks after meals add up and help break the stall.',
          priority: 60,
          walksPerDay: walks,
        ));
      case DriftState.driftingFast:
        if (bulking) {
          out.add(EngineAdvice(
            type: AdviceType.lowerCalories,
            title: 'Slow the gain slightly',
            why: '${c.drift.reason} The next check-in trims ~125 kcal to keep gains lean.',
            priority: 65,
            kcalDelta: -125,
          ));
        } else if (cutting) {
          out.add(EngineAdvice(
            type: AdviceType.raiseCalories,
            title: 'Losing faster than planned',
            why: '${c.drift.reason} The next check-in adds ~125 kcal to protect muscle.',
            priority: 65,
            kcalDelta: 125,
          ));
        }
      case DriftState.driftingWrongWay:
        out.add(EngineAdvice(
          type: AdviceType.reviewWeek,
          title: 'Comeback mode',
          why: '${c.drift.reason} Check the weekly review for the biggest calorie sources; walk quests are on.',
          priority: 78,
          walksPerDay: walks,
        ));
        out.add(EngineAdvice(type: AdviceType.scheduleWalks, title: 'Walks scheduled today', why: 'Comeback walks keep the week on track.', priority: 60, walksPerDay: walks));
    }

    if (c.recomp) {
      out.add(const EngineAdvice(
        type: AdviceType.recomp,
        title: 'Recomposition in progress',
        why: 'Weight is flat but body fat is falling. That is progress, not a plateau.',
        priority: 55,
      ));
    }
    if (c.stepsDropPct != null && c.stepsDropPct! <= -25) {
      out.add(EngineAdvice(
        type: AdviceType.activityDrop,
        title: 'Activity dipped',
        why: 'Average steps are down ${c.stepsDropPct!.abs().round()}% over 14 days. That often comes before a stall. Walk quests added.',
        priority: 65,
        walksPerDay: walks < 2 ? 2 : walks,
      ));
    }
    if (c.shortSleepLastNight) {
      out.add(const EngineAdvice(
        type: AdviceType.shortSleep,
        title: 'Short night, go easy',
        why: 'Under 6 h of sleep raises appetite and water retention. Today’s step goal is gentler.',
        priority: 58,
        stepGoalDelta: -1500,
      ));
    }
    if (c.heavyTrainingToday) {
      out.add(const EngineAdvice(
        type: AdviceType.trainingDay,
        title: 'Training day',
        why: 'Put more of today’s carbs around your session and keep protein spread over 3–4 meals.',
        priority: 40,
      ));
    }
    out.sort((a, b) => b.priority.compareTo(a.priority));
    return out;
  }
}

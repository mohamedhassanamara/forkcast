import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';
import 'package:forkcast/domain/engine/walk_planner.dart';

enum QuestType {
  hitProtein,
  logAllMealsBy21,
  walk,
  logWithin30,
  bandStreak3,
  hitFiber,
  weighIn,
  closeDay,
  weekendBand,
}

enum QuestVerification { autoSteps, autoLog, autoNutrient, manual }

enum QuestStatus { active, done, failed, expired }

class QuestSpec {
  const QuestSpec({
    required this.type,
    required this.title,
    required this.description,
    required this.xp,
    required this.verification,
    this.windowStart,
    this.windowEnd,
    this.params = const {},
    this.comeback = false,
  });

  final QuestType type;
  final String title;
  final String description;
  final int xp;
  final QuestVerification verification;
  final DateTime? windowStart;
  final DateTime? windowEnd;
  final Map<String, Object?> params;

  /// Comeback quests carry bonus XP.
  final bool comeback;
}

class QuestContext {
  const QuestContext({
    required this.day,
    required this.drift,
    required this.walks,
    this.weakWeekends = false,
    this.lowFiberDays7 = 0,
    this.lowProteinDays7 = 0,
    this.weighedInToday = false,
    this.healthAvailable = true,
    this.minWalkSteps = 1000,
  });

  final DateTime day;
  final DriftState drift;
  final List<WalkPlan> walks;

  /// Weekend days are the user's weak spot (over band more often).
  final bool weakWeekends;
  final int lowFiberDays7;
  final int lowProteinDays7;
  final bool weighedInToday;
  final bool healthAvailable;
  final int minWalkSteps;
}

abstract final class QuestGenerator {
  static List<QuestSpec> generate(QuestContext c) {
    final day = dayOf(c.day);
    final evening = atMinute(day, 21 * 60);
    final endOfDay = atMinute(day, 23 * 60 + 59);
    final out = <QuestSpec>[];
    final comeback = c.drift == DriftState.driftingSlow ||
        c.drift == DriftState.plateau ||
        c.drift == DriftState.driftingWrongWay ||
        c.drift == DriftState.driftingFast;
    final walkXp = switch (c.drift) {
      DriftState.driftingWrongWay => 50,
      DriftState.driftingSlow || DriftState.plateau => 40,
      _ => 25,
    };

    QuestSpec walk(WalkPlan w) => QuestSpec(
          type: QuestType.walk,
          title: '${w.minutes}-min walk ${_hhmm(w.start)}–${_hhmm(w.end)}',
          description: w.reason,
          xp: walkXp,
          verification: c.healthAvailable ? QuestVerification.autoSteps : QuestVerification.manual,
          windowStart: w.start,
          windowEnd: w.end,
          params: {'min_steps': c.minWalkSteps, 'kind': w.kind.name},
          comeback: comeback,
        );

    switch (c.drift) {
      case DriftState.insufficientData:
        if (!c.weighedInToday) {
          out.add(QuestSpec(type: QuestType.weighIn, title: 'Morning weigh-in', description: 'Seven weigh-ins in 14 days unlock your trend.', xp: 20, verification: QuestVerification.autoLog, windowEnd: endOfDay));
        }
        out.add(QuestSpec(type: QuestType.logAllMealsBy21, title: 'Log every meal by 21:00', description: 'Complete days teach the engine your real energy use.', xp: 30, verification: QuestVerification.autoLog, windowEnd: evening));
        out.addAll(c.walks.take(1).map(walk));
      case DriftState.adherenceProblem:
        out.add(QuestSpec(type: QuestType.logWithin30, title: 'Log each meal within 30 min', description: 'Fresh logs are the most accurate ones.', xp: 40, verification: QuestVerification.autoLog, windowEnd: endOfDay, params: const {'minutes': 30}, comeback: true));
        out.add(QuestSpec(type: QuestType.logAllMealsBy21, title: 'Log every meal by 21:00', description: 'Fix logging first — targets only change on solid data.', xp: 40, verification: QuestVerification.autoLog, windowEnd: evening, comeback: true));
        out.add(QuestSpec(type: QuestType.closeDay, title: 'Close the day', description: 'Tap “Close day” once everything is in.', xp: 20, verification: QuestVerification.autoLog, windowEnd: endOfDay));
        out.addAll(c.walks.take(1).map(walk));
      case DriftState.onTrack:
        out.add(QuestSpec(type: QuestType.hitProtein, title: 'Hit your protein', description: 'At least 90% of your protein target.', xp: 30, verification: QuestVerification.autoNutrient, windowEnd: endOfDay));
        out.add(QuestSpec(type: QuestType.logAllMealsBy21, title: 'Log all meals before 21:00', description: 'Keep the streak honest.', xp: 20, verification: QuestVerification.autoLog, windowEnd: evening));
        out.addAll(c.walks.take(1).map(walk));
      case DriftState.driftingSlow || DriftState.plateau || DriftState.driftingFast:
        out.addAll(c.walks.map(walk));
        out.add(QuestSpec(type: QuestType.logWithin30, title: 'Log each meal within 30 min', description: 'Precision matters most when progress is slow.', xp: 40, verification: QuestVerification.autoLog, windowEnd: endOfDay, params: const {'minutes': 30}, comeback: true));
        out.add(QuestSpec(type: QuestType.bandStreak3, title: 'Calorie band 3 days running', description: 'Stay inside your calorie band today and the two days before.', xp: 60, verification: QuestVerification.autoNutrient, windowEnd: endOfDay, comeback: true));
        if (c.lowFiberDays7 >= 3) {
          out.add(QuestSpec(type: QuestType.hitFiber, title: 'Hit your fiber target', description: 'Fiber keeps you full on fewer calories.', xp: 30, verification: QuestVerification.autoNutrient, windowEnd: endOfDay, comeback: true));
        }
      case DriftState.driftingWrongWay:
        out.addAll(c.walks.map(walk));
        out.add(QuestSpec(type: QuestType.logWithin30, title: 'Log each meal within 30 min', description: 'Comeback rule #1: nothing goes unlogged.', xp: 50, verification: QuestVerification.autoLog, windowEnd: endOfDay, params: const {'minutes': 30}, comeback: true));
        out.add(QuestSpec(type: QuestType.bandStreak3, title: 'Calorie band 3 days running', description: 'Three days in the band turns the trend.', xp: 60, verification: QuestVerification.autoNutrient, windowEnd: endOfDay, comeback: true));
    }

    if (c.weakWeekends && (day.weekday == DateTime.saturday || day.weekday == DateTime.sunday) && comeback) {
      out.add(QuestSpec(type: QuestType.weekendBand, title: 'Weekend in the band', description: 'Weekends are your weak spot — keep today inside the calorie band.', xp: 50, verification: QuestVerification.autoNutrient, windowEnd: endOfDay, comeback: true));
    } else if (c.lowProteinDays7 >= 4 && !out.any((q) => q.type == QuestType.hitProtein)) {
      out.add(QuestSpec(type: QuestType.hitProtein, title: 'Hit your protein', description: 'Protein was short on ${c.lowProteinDays7} of the last 7 days.', xp: 30, verification: QuestVerification.autoNutrient, windowEnd: endOfDay));
    }
    return out;
  }

  static String _hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// Facts about a day used to verify quests.
class QuestFacts {
  const QuestFacts({
    required this.now,
    this.proteinG = 0,
    this.proteinTargetG = 0,
    this.fiberG = 0,
    this.fiberTargetG = 0,
    this.inBand = false,
    this.inBandStreak = 0,
    this.mainSlotsLoggedBy21 = 0,
    this.logDelaysMinutes = const [],
    this.weighedIn = false,
    this.closed = false,
    this.stepSamples = const [],
    this.manualDone = false,
  });

  final DateTime now;
  final double proteinG;
  final double proteinTargetG;
  final double fiberG;
  final double fiberTargetG;
  final bool inBand;

  /// Consecutive in-band days ending today.
  final int inBandStreak;
  final int mainSlotsLoggedBy21;

  /// For each entry: minutes between eaten_at and logging time.
  final List<int> logDelaysMinutes;
  final bool weighedIn;
  final bool closed;
  final List<StepSample> stepSamples;
  final bool manualDone;
}

abstract final class QuestVerifier {
  /// Returns the new status. "Final" checks (band, protein…) only resolve
  /// once the day is closed or the window ended.
  static QuestStatus evaluate(QuestSpec q, QuestFacts f) {
    if (f.manualDone) return QuestStatus.done;
    final ended = q.windowEnd != null && f.now.isAfter(q.windowEnd!);
    final settle = ended || f.closed;
    switch (q.type) {
      case QuestType.walk:
        final plan = WalkPlan(start: q.windowStart!, end: q.windowEnd!, kind: WalkKind.postMeal, reason: '', minutes: 0);
        final need = (q.params['min_steps'] as int?) ?? 1000;
        if (WalkPlanner.verify(plan, f.stepSamples, minSteps: need)) return QuestStatus.done;
        return f.now.isAfter(plan.verifyEnd) ? QuestStatus.expired : QuestStatus.active;
      case QuestType.weighIn:
        if (f.weighedIn) return QuestStatus.done;
        return ended ? QuestStatus.expired : QuestStatus.active;
      case QuestType.hitProtein:
        if (f.proteinTargetG > 0 && f.proteinG >= 0.9 * f.proteinTargetG) return QuestStatus.done;
        return settle ? QuestStatus.failed : QuestStatus.active;
      case QuestType.hitFiber:
        if (f.fiberTargetG > 0 && f.fiberG >= f.fiberTargetG) return QuestStatus.done;
        return settle ? QuestStatus.failed : QuestStatus.active;
      case QuestType.logAllMealsBy21:
        if (f.mainSlotsLoggedBy21 >= 3) return QuestStatus.done;
        return ended ? QuestStatus.failed : QuestStatus.active;
      case QuestType.logWithin30:
        if (!settle) return QuestStatus.active;
        final limit = (q.params['minutes'] as int?) ?? 30;
        return f.logDelaysMinutes.length >= 3 && f.logDelaysMinutes.every((d) => d <= limit) ? QuestStatus.done : QuestStatus.failed;
      case QuestType.bandStreak3:
        if (!settle) return QuestStatus.active;
        return f.inBandStreak >= 3 ? QuestStatus.done : QuestStatus.failed;
      case QuestType.weekendBand:
        if (!settle) return QuestStatus.active;
        return f.inBand ? QuestStatus.done : QuestStatus.failed;
      case QuestType.closeDay:
        if (f.closed) return QuestStatus.done;
        return ended ? QuestStatus.expired : QuestStatus.active;
    }
  }
}

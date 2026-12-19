import 'dart:math' as math;

import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';
import 'package:forkcast/domain/entities/enums.dart';

class StepSample {
  const StepSample(this.start, this.end, this.steps);
  final DateTime start;
  final DateTime end;
  final int steps;
}

class HourlySteps {
  const HourlySteps(this.day, this.hour, this.steps);
  final DateTime day;
  final int hour;
  final int steps;
}

class MealTimeLog {
  const MealTimeLog(this.slot, this.eatenAt, this.kcal);
  final MealSlot slot;
  final DateTime eatenAt;
  final double kcal;
}

enum WalkKind { postMeal, lowActivity, evening }

class WalkPlan {
  const WalkPlan({required this.start, required this.end, required this.kind, required this.reason, required this.minutes});
  final DateTime start;
  final DateTime end;
  final WalkKind kind;
  final String reason;
  final int minutes;

  /// Verification window: the planned window plus 30 minutes.
  DateTime get verifyEnd => end.add(const Duration(minutes: 30));
}

class WalkPlannerInput {
  const WalkPlannerInput({
    required this.today,
    required this.hourly,
    required this.meals,
    required this.wakeMinute,
    required this.sleepMinute,
    required this.quietStart,
    required this.quietEnd,
    required this.drift,
    required this.stepGoal,
    this.stepsSoFarToday = 0,
    this.now,
    this.walksOverride,
  });

  final DateTime today;

  /// Last 28 days of hourly steps (may be empty without Health).
  final List<HourlySteps> hourly;

  /// Meal logs from the last 21 days.
  final List<MealTimeLog> meals;
  final int wakeMinute;
  final int sleepMinute;
  final int quietStart;
  final int quietEnd;
  final DriftState drift;
  final int stepGoal;
  final int stepsSoFarToday;
  final DateTime? now;

  /// Force the number of walks (from [EngineAdvice.walksPerDay]).
  final int? walksOverride;
}

abstract final class WalkPlanner {
  static const lowActivityThreshold = 250;
  static const maxWalks = 3;

  /// Median meal minute-of-day per slot over the last 21 days.
  static Map<MealSlot, int> typicalMealTimes(List<MealTimeLog> meals, DateTime today) {
    final from = addDays(dayOf(today), -21);
    final out = <MealSlot, int>{};
    for (final slot in MealSlot.values) {
      final xs = meals
          .where((m) => m.slot == slot && !m.eatenAt.isBefore(from) && m.eatenAt.isBefore(addDays(dayOf(today), 1)))
          .map((m) => minuteOfDay(m.eatenAt))
          .toList();
      out[slot] = xs.length >= 3 ? median(xs).round() : slot.defaultMinuteOfDay;
    }
    return out;
  }

  /// Slots ordered by typical size (median kcal per day), largest first.
  static List<MealSlot> mealsBySize(List<MealTimeLog> meals) {
    final kcal = <MealSlot, double>{};
    final days = <MealSlot, Set<int>>{};
    for (final m in meals) {
      kcal[m.slot] = (kcal[m.slot] ?? 0) + m.kcal;
      days.putIfAbsent(m.slot, () => {}).add(dateKey(m.eatenAt));
    }
    final slots = [MealSlot.lunch, MealSlot.dinner, MealSlot.breakfast];
    if (kcal.isEmpty) return [MealSlot.dinner, MealSlot.lunch, MealSlot.breakfast];
    double avg(MealSlot s) => (kcal[s] ?? 0) / math.max(1, days[s]?.length ?? 1);
    slots.sort((a, b) => avg(b).compareTo(avg(a)));
    return slots;
  }

  /// Median steps per hour of day over the days with data.
  static Map<int, double> medianHourly(List<HourlySteps> hourly) {
    final byHour = <int, Map<int, int>>{};
    final daysSeen = <int>{};
    for (final h in hourly) {
      final dk = dateKey(h.day);
      daysSeen.add(dk);
      byHour.putIfAbsent(h.hour, () => {})[dk] = (byHour[h.hour]![dk] ?? 0) + h.steps;
    }
    final out = <int, double>{};
    for (var hr = 0; hr < 24; hr++) {
      final vals = [for (final d in daysSeen) byHour[hr]?[d] ?? 0];
      out[hr] = vals.isEmpty ? 0 : median(vals);
    }
    return out;
  }

  /// Waking hours whose median steps are under 250, as contiguous windows
  /// (start hour, length), longest first.
  static List<({int startHour, int hours})> lowActivityWindows(Map<int, double> med, int wakeMinute, int sleepMinute) {
    final wakeH = (wakeMinute / 60).ceil();
    final sleepH = sleepMinute ~/ 60;
    final out = <({int startHour, int hours})>[];
    int? runStart;
    for (var h = wakeH; h <= sleepH; h++) {
      final low = h < sleepH && (med[h] ?? 0) < lowActivityThreshold;
      if (low) {
        runStart ??= h;
      } else if (runStart != null) {
        out.add((startHour: runStart, hours: h - runStart));
        runStart = null;
      }
    }
    out.sort((a, b) => b.hours.compareTo(a.hours));
    return out;
  }

  static List<WalkPlan> plan(WalkPlannerInput i) {
    final day = dayOf(i.today);
    final n = math.min(maxWalks, i.walksOverride ?? AdvicePolicy.walksFor(i.drift));
    final mealTimes = typicalMealTimes(i.meals, i.today);
    final bySize = mealsBySize(i.meals);
    final candidates = <WalkPlan>[];

    // 1. Post-meal walks, 20 min after the largest meals, 15 min long.
    for (final slot in bySize.take(2)) {
      final start = mealTimes[slot]! + 20;
      candidates.add(WalkPlan(
        start: atMinute(day, start),
        end: atMinute(day, start + 15),
        kind: WalkKind.postMeal,
        minutes: 15,
        reason: 'A 15-minute walk after ${slot.label.toLowerCase()} blunts the blood-sugar spike and adds ~1,500 steps.',
      ));
    }

    // 2. Habitual low-activity windows.
    if (i.hourly.isNotEmpty) {
      final med = medianHourly(i.hourly);
      for (final w in lowActivityWindows(med, i.wakeMinute, i.sleepMinute)) {
        final startMin = w.startHour * 60 + (w.hours >= 2 ? 30 : 0);
        candidates.add(WalkPlan(
          start: atMinute(day, startMin),
          end: atMinute(day, startMin + 15),
          kind: WalkKind.lowActivity,
          minutes: 15,
          reason: 'You’re usually still around ${_hhmm(w.startHour * 60)} — a short walk breaks up the sitting.',
        ));
      }
    }

    // 3. Evening walk if the goal gap at 18:00 is > 3,000 steps.
    final med = i.hourly.isEmpty ? <int, double>{} : medianHourly(i.hourly);
    final nowMin = i.now == null || !sameDay(i.now!, day) ? 0 : minuteOfDay(i.now!);
    var expectedBy18 = i.stepsSoFarToday.toDouble();
    for (var h = nowMin ~/ 60; h < 18; h++) {
      expectedBy18 += med[h] ?? 0;
    }
    if (i.stepGoal - expectedBy18 > 3000) {
      candidates.add(WalkPlan(
        start: atMinute(day, 18 * 60 + 30),
        end: atMinute(day, 19 * 60),
        kind: WalkKind.evening,
        minutes: 30,
        reason: 'About ${(i.stepGoal - expectedBy18).round()} steps short of your goal by 18:00 — an evening walk closes the gap.',
      ));
    }

    final chosen = <WalkPlan>[];
    for (final c in candidates) {
      if (chosen.length >= n) break;
      final s = minuteOfDay(c.start);
      final e = s + c.minutes;
      if (s < i.wakeMinute || e > i.sleepMinute - 30) continue;
      if (inWindow(s, i.quietStart, i.quietEnd) || inWindow(e, i.quietStart, i.quietEnd)) continue;
      if (chosen.any((x) => x.start.difference(c.start).inMinutes.abs() < 60)) continue;
      chosen.add(c);
    }
    chosen.sort((a, b) => a.start.compareTo(b.start));
    return chosen;
  }

  /// Steps recorded in the plan's window (+30 min). Short samples count
  /// proportionally to overlap; hourly buckets count fully when they overlap
  /// the window by at least 15 minutes.
  static int stepsInWindow(WalkPlan p, List<StepSample> samples) {
    var total = 0.0;
    for (final s in samples) {
      final a = s.start.isAfter(p.start) ? s.start : p.start;
      final b = s.end.isBefore(p.verifyEnd) ? s.end : p.verifyEnd;
      final overlap = b.difference(a).inSeconds;
      if (overlap <= 0) continue;
      final len = math.max(1, s.end.difference(s.start).inSeconds);
      if (len <= 20 * 60) {
        total += s.steps * overlap / len;
      } else if (overlap >= 15 * 60) {
        total += s.steps;
      }
    }
    return total.round();
  }

  static bool verify(WalkPlan p, List<StepSample> samples, {int minSteps = 1000}) =>
      stepsInWindow(p, samples) >= minSteps;

  static String _hhmm(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

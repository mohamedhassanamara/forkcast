import 'dart:math' as math;

import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/trend.dart';
import 'package:forkcast/domain/entities/enums.dart';

/// Energy in one kg of body-weight change. This is an approximation: the
/// real value varies with the fat/lean/water composition of the change.
const double kcalPerKg = 7700;

enum Confidence { low, medium, high }

/// Mifflin–St Jeor BMR.
double bmrMifflin({
  required Sex sex,
  required double weightKg,
  required double heightCm,
  required int age,
}) =>
    10 * weightKg + 6.25 * heightCm - 5 * age + (sex == Sex.male ? 5 : -161);

class DayIntake {
  const DayIntake({required this.day, required this.kcal, required this.complete});
  final DateTime day;
  final double kcal;

  /// Closed by the user, or ≥ 2 meal slots and ≥ 60% of target.
  final bool complete;
}

/// Day completeness heuristic from 7.2.
bool isDayComplete({
  required bool closedByUser,
  required int mealSlotsLogged,
  required double kcal,
  required double targetKcal,
}) =>
    closedByUser || (mealSlotsLogged >= 2 && kcal >= 0.6 * targetKcal);

class TdeeEstimate {
  const TdeeEstimate({
    required this.day,
    required this.tdee,
    required this.bmr,
    required this.confidence,
    required this.reason,
    required this.completeDays,
    required this.weighIns,
    this.observed,
  });

  final DateTime day;
  final double tdee;
  final double bmr;
  final Confidence confidence;
  final String reason;
  final double? observed;
  final int completeDays;
  final int weighIns;
}

class TdeeParams {
  const TdeeParams({
    this.windowDays = 21,
    this.minUsableDays = 10,
    this.minWeighIns = 5,
    this.kMin = 0.05,
    this.kMax = 0.35,
    this.dailyClamp = 50,
    this.weeklyClamp = 150,
  });

  final int windowDays;
  final int minUsableDays;
  final int minWeighIns;
  final double kMin;
  final double kMax;
  final double dailyClamp;
  final double weeklyClamp;
}

abstract final class TdeeEngine {
  /// Replay the adaptive estimate from [start] to [today] (inclusive) and
  /// return one estimate per day. Pure and deterministic.
  static List<TdeeEstimate> run({
    required DateTime start,
    required DateTime today,
    required Sex sex,
    required double heightCm,
    required DateTime birthDate,
    required ActivityLevel activity,
    required List<DayIntake> intakes,
    required TrendResult trend,
    double fallbackWeightKg = 75,
    double? initialTdee,
    TdeeParams params = const TdeeParams(),
  }) {
    final byDay = {for (final d in intakes) dateKey(d.day): d};
    final out = <TdeeEstimate>[];
    final changes = <double>[];
    var prev = initialTdee;
    for (var d = dayOf(start); !d.isAfter(dayOf(today)); d = addDays(d, 1)) {
      final weight = trend.trendOn(d) ?? (trend.isEmpty ? fallbackWeightKg : trend.points.first.trend);
      final age = _age(birthDate, d);
      final bmr = bmrMifflin(sex: sex, weightKg: weight, heightCm: heightCm, age: age);
      final lo = bmr * 1.1;
      final hi = bmr * 2.6;
      prev ??= bmr * activity.factor;

      // Window (d - window + 1 .. d).
      final from = addDays(d, -params.windowDays + 1);
      final complete = <DayIntake>[];
      for (var w = from; !w.isAfter(d); w = addDays(w, 1)) {
        final i = byDay[dateKey(w)];
        if (i != null && i.complete) complete.add(i);
      }
      final windowPoints = trend.points.where((p) => !p.day.isBefore(from) && !p.day.isAfter(d)).toList();
      final weighIns = windowPoints.length;

      double? observed;
      var delta = 0.0;
      Confidence conf;
      String reason;
      if (complete.length < params.minUsableDays || weighIns < params.minWeighIns) {
        conf = Confidence.low;
        reason = complete.length < params.minUsableDays
            ? 'Only ${complete.length} complete days in the last ${params.windowDays} (need ${params.minUsableDays}); using your profile estimate.'
            : 'Only ${plural(weighIns, 'weigh-in')} in the last ${params.windowDays} days (need ${params.minWeighIns}).';
      } else {
        final xs = [for (final p in windowPoints) daysBetween(from, p.day).toDouble()];
        final ys = [for (final p in windowPoints) p.trend];
        final s = slope(xs, ys) ?? 0; // kg per day
        final meanIntake = mean(complete.map((c) => c.kcal));
        observed = meanIntake - s * kcalPerKg;

        final completeFrac = complete.length / params.windowDays;
        final weighFrac = math.min(1, weighIns / (params.windowDays * 0.6));
        final sd = _sd(complete.map((c) => c.kcal).toList());
        final varFactor = (1 - sd / math.max(meanIntake, 1)).clamp(0.4, 1.0);
        final q = (completeFrac * weighFrac * varFactor).clamp(0.0, 1.0);
        final k = params.kMin + (params.kMax - params.kMin) * q;
        delta = k * (observed - prev);
        delta = delta.clamp(-params.dailyClamp, params.dailyClamp);
        // Weekly clamp over the last 7 updates (including this one).
        final recent = changes.length >= 6 ? changes.sublist(changes.length - 6) : changes;
        final sumRecent = recent.fold<double>(0, (a, b) => a + b);
        if (sumRecent + delta > params.weeklyClamp) delta = params.weeklyClamp - sumRecent;
        if (sumRecent + delta < -params.weeklyClamp) delta = -params.weeklyClamp - sumRecent;
        if (complete.length >= 16 && weighIns >= 10) {
          conf = Confidence.high;
          reason = '${plural(complete.length, 'complete day')} and ${plural(weighIns, 'weigh-in')} in the last ${params.windowDays} days.';
        } else {
          conf = Confidence.medium;
          reason = '${plural(complete.length, 'complete day')} and ${plural(weighIns, 'weigh-in')} in the last ${params.windowDays} days; more data will tighten it.';
        }
      }
      var next = (prev + delta).clamp(lo, hi);
      changes.add(next - prev);
      prev = next;
      next = prev;
      out.add(TdeeEstimate(
        day: d,
        tdee: next,
        bmr: bmr,
        confidence: conf,
        reason: reason,
        observed: observed,
        completeDays: complete.length,
        weighIns: weighIns,
      ));
    }
    return out;
  }

  static int _age(DateTime birth, DateTime on) {
    var a = on.year - birth.year;
    if (on.month < birth.month || (on.month == birth.month && on.day < birth.day)) a--;
    return a;
  }

  static double _sd(List<double> xs) {
    if (xs.length < 2) return 0;
    final m = mean(xs);
    final v = xs.fold<double>(0, (a, x) => a + (x - m) * (x - m)) / (xs.length - 1);
    return math.sqrt(v);
  }
}

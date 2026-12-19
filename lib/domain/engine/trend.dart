import 'dart:math' as math;

import 'package:forkcast/domain/engine/dates.dart';

class WeighIn {
  const WeighIn(this.at, this.kg);
  final DateTime at;
  final double kg;
}

class TrendPoint {
  const TrendPoint({
    required this.day,
    required this.raw,
    required this.trend,
    required this.outlier,
  });

  final DateTime day;

  /// Mean of that day's readings.
  final double raw;
  final double trend;

  /// More than [TrendEngine.outlierKg] from the trend: shown, down-weighted.
  final bool outlier;
}

class WeeklyRate {
  const WeeklyRate({required this.kgPerWeek, required this.pctPerWeek, required this.points});
  final double kgPerWeek;

  /// Percent of body weight per week.
  final double pctPerWeek;
  final int points;
}

class TrendResult {
  const TrendResult(this.points);
  final List<TrendPoint> points;

  bool get isEmpty => points.isEmpty;
  double? get latest => points.isEmpty ? null : points.last.trend;

  /// Trend value on [day]: last point on or before it.
  double? trendOn(DateTime day) {
    final d = dayOf(day);
    double? v;
    for (final p in points) {
      if (p.day.isAfter(d)) break;
      v = p.trend;
    }
    return v;
  }

  /// Weigh-in days in `(today - days, today]`.
  int weighInsInLast(int days, DateTime today) {
    final from = addDays(dayOf(today), -days);
    return points.where((p) => p.day.isAfter(from) && !p.day.isAfter(dayOf(today))).length;
  }

  /// Linear-regression slope of trend values over the last [days] days.
  WeeklyRate? rate(int days, DateTime today) {
    final t = dayOf(today);
    final from = addDays(t, -days);
    final window = points.where((p) => p.day.isAfter(from) && !p.day.isAfter(t)).toList();
    if (window.length < 3) return null;
    final xs = [for (final p in window) daysBetween(from, p.day).toDouble()];
    final ys = [for (final p in window) p.trend];
    final s = slope(xs, ys);
    if (s == null) return null;
    final kgw = s * 7;
    final ref = window.last.trend;
    return WeeklyRate(kgPerWeek: kgw, pctPerWeek: kgw / ref * 100, points: window.length);
  }
}

abstract final class TrendEngine {
  static const double baseAlpha = 0.1;
  static const double outlierKg = 2.5;

  /// Time-aware EMA: alpha_eff = 1 - (1 - alpha)^Δdays. Readings more than
  /// [outlierKg] from the current trend use half the alpha.
  static TrendResult compute(List<WeighIn> weighIns, {double alpha = baseAlpha}) {
    if (weighIns.isEmpty) return const TrendResult([]);
    final byDay = <int, List<double>>{};
    for (final w in weighIns) {
      byDay.putIfAbsent(dateKey(w.at), () => []).add(w.kg);
    }
    final keys = byDay.keys.toList()..sort();
    final out = <TrendPoint>[];
    double? trend;
    DateTime? prevDay;
    for (final k in keys) {
      final day = fromDateKey(k);
      final raw = mean(byDay[k]!);
      if (trend == null) {
        trend = raw;
        out.add(TrendPoint(day: day, raw: raw, trend: raw, outlier: false));
        prevDay = day;
        continue;
      }
      final dt = math.max(1, daysBetween(prevDay!, day));
      final outlier = (raw - trend).abs() > outlierKg;
      final a = outlier ? alpha / 2 : alpha;
      final aEff = 1 - math.pow(1 - a, dt).toDouble();
      trend = trend + aEff * (raw - trend);
      out.add(TrendPoint(day: day, raw: raw, trend: trend, outlier: outlier));
      prevDay = day;
    }
    return TrendResult(out);
  }
}

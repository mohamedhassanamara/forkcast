import 'package:forkcast/domain/engine/dates.dart';

/// What the engine knew on one day.
class PlanPoint {
  const PlanPoint({required this.day, required this.target, required this.tdee, required this.floor, required this.data, this.trendKcal = 0});
  final DateTime day;
  final double target;
  final double tdee;
  final double floor;

  /// "19 complete days and 16 weigh-ins in the last 21 days."
  final String data;

  /// Kcal added or removed because the trend ran off the plan.
  final double trendKcal;
}

/// One change of the calorie target, in words.
class TargetChange {
  const TargetChange({required this.day, required this.from, required this.to, required this.why, required this.data});
  final DateTime day;
  final double from;
  final double to;

  /// One sentence: what caused it.
  final String why;

  /// Which data it came from.
  final String data;
  double get delta => to - from;
}

/// Turns the stored engine history into the changes a person would notice.
abstract final class TargetStory {
  /// Smaller moves are rounding, not news.
  static const noticeable = 10;

  /// Newest first. [points] in any order.
  static List<TargetChange> changes(List<PlanPoint> points) {
    final p = [...points]..sort((a, b) => a.day.compareTo(b.day));
    final out = <TargetChange>[];
    if (p.isEmpty) return out;
    var base = p.first;
    for (final x in p.skip(1)) {
      if ((x.target - base.target).abs() < noticeable) continue;
      out.add(TargetChange(day: x.day, from: base.target, to: x.target, why: _why(base, x), data: x.data));
      base = x;
    }
    return out.reversed.toList();
  }

  static String _why(PlanPoint a, PlanPoint b) {
    final move = b.target - a.target;
    final burn = b.tdee - a.tdee;
    final trend = b.trendKcal - a.trendKcal;
    final weeks = (daysBetween(a.day, b.day) / 7).round();
    final since = weeks <= 1 ? 'a week ago' : '$weeks weeks ago';
    if (b.target <= b.floor + 5 && move < 0) return 'The math pointed lower, but this is the least your body should get, so it stops here.';
    if (move > 0 && b.target <= b.floor + 10) return 'You are at the least your body should get, and that minimum moved up a little.';
    // The trend's own correction explains most of the move.
    if (trend.abs() >= 25 && trend.sign == move.sign && trend.abs() >= burn.abs()) {
      return trend < 0 ? 'Your weight trend moved slower than your plan for a while.' : 'Your weight trend moved faster than your plan, so there is room for more.';
    }
    if (burn.abs() >= 15 && burn.sign == move.sign) {
      return 'Your body now uses about ${burn.abs().round()} kcal a day ${burn > 0 ? 'more' : 'less'} than $since.';
    }
    return 'Your goal or your details changed.';
  }
}

/// What the engine still needs before it can read the trend.
class DataNeeds {
  const DataNeeds({required this.weighIns, required this.completeDays});
  static const needWeighIns = 7;
  static const needDays = 5;

  /// Both in the last 14 days.
  final int weighIns;
  final int completeDays;
  bool get met => weighIns >= needWeighIns && completeDays >= needDays;
}

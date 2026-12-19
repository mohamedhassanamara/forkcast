import 'package:forkcast/domain/engine/dates.dart';

/// A body-mass reading from any source.
class WeightReading {
  const WeightReading({required this.at, required this.kg, this.uuid, this.sourceId});
  final DateTime at;
  final double kg;
  final String? uuid;
  final String? sourceId;
}

abstract final class HealthRules {
  /// Readings within 2 h and ±0.1 kg are the same weigh-in.
  static bool isDuplicateWeight(WeightReading a, WeightReading b) =>
      a.at.difference(b.at).inMinutes.abs() <= 120 && (a.kg - b.kg).abs() <= 0.1 + 1e-9;

  /// Health readings that are new: not written by Forkcast itself, not
  /// already imported (same UUID), and not duplicates of manual entries.
  static List<WeightReading> newWeights({
    required List<WeightReading> fromHealth,
    required List<WeightReading> existing,
    required String ownSourceId,
  }) {
    final known = existing.map((e) => e.uuid).whereType<String>().toSet();
    final out = <WeightReading>[];
    for (final r in fromHealth) {
      if (isOwnSample(r.sourceId, ownSourceId)) continue;
      if (r.uuid != null && known.contains(r.uuid)) continue;
      if (existing.any((e) => isDuplicateWeight(e, r)) || out.any((e) => isDuplicateWeight(e, r))) continue;
      out.add(r);
    }
    return out;
  }

  static bool isOwnSample(String? sourceId, String ownSourceId) =>
      sourceId != null && sourceId.isNotEmpty && sourceId == ownSourceId;

  /// Step-goal base: the user's own 28-day median plus 1,000.
  static int stepGoalBase(List<int> dailySteps28, {int fallback = 7000}) {
    final xs = dailySteps28.where((s) => s > 0).toList();
    if (xs.length < 7) return fallback;
    return ((median(xs) + 1000) / 250).round() * 250;
  }

  /// Percent change of the last-14-day average vs the 14 days before.
  static double? stepsChangePct(Map<int, int> dailyByKey, DateTime today) {
    double avg(int from, int to) {
      final xs = <int>[];
      for (var i = from; i < to; i++) {
        final v = dailyByKey[dateKey(addDays(today, -i))];
        if (v != null) xs.add(v);
      }
      return xs.length < 7 ? double.nan : mean(xs);
    }

    final recent = avg(1, 15);
    final prior = avg(15, 29);
    if (recent.isNaN || prior.isNaN || prior <= 0) return null;
    return (recent - prior) / prior * 100;
  }

  /// Activity-adjusted daily target (optional mode): shift by a capped
  /// fraction of active energy above/below the 28-day average.
  static double activityAdjustment({required double activeKcalToday, required double activeKcalAvg28, double fraction = 0.5, double cap = 250}) {
    final delta = (activeKcalToday - activeKcalAvg28) * fraction;
    return delta.clamp(-cap, cap);
  }

  /// Human explanation of a TDEE change with steps as a covariate.
  static String? explainTdeeChange({required double tdeeDelta, required double? stepsDelta}) {
    if (tdeeDelta.abs() < 50) return null;
    final sign = tdeeDelta > 0 ? '+' : '−';
    final base = 'TDEE estimate $sign${tdeeDelta.abs().round()} kcal';
    if (stepsDelta == null || stepsDelta.abs() < 500) return '$base over 4 weeks.';
    final dir = stepsDelta > 0 ? 'rose' : 'fell';
    final aligned = (tdeeDelta > 0) == (stepsDelta > 0);
    return aligned
        ? '$base; your average steps $dir ${stepsDelta.abs().round()}/day.'
        : '$base even though average steps $dir ${stepsDelta.abs().round()}/day.';
  }

  /// Weight flat but body fat falling → recomposition (progress, not a
  /// plateau).
  static bool isRecomp({required double? weightSlope28, required double? bodyFatStart, required double? bodyFatEnd}) {
    if (weightSlope28 == null || bodyFatStart == null || bodyFatEnd == null) return false;
    return weightSlope28.abs() < 0.15 && bodyFatEnd - bodyFatStart <= -0.5;
  }
}

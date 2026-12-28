import 'dart:math' as math;

import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/tdee.dart';
import 'package:forkcast/domain/entities/enums.dart';

class TargetInputs {
  const TargetInputs({
    required this.sex,
    required this.goalType,
    required this.goalRateKgWeek,
    required this.weightKg,
    required this.tdee,
    required this.bmr,
    this.goalWeightKg,
    this.proteinGPerKg = 1.8,
    this.bodyFatPct,
    this.leanMassKg,
    this.heightCm,
  });

  final Sex sex;
  final GoalType goalType;

  /// Magnitude of the desired rate (always ≥ 0). Direction comes from
  /// [goalType].
  final double goalRateKgWeek;
  final double weightKg;
  final double tdee;
  final double bmr;
  final double? goalWeightKg;
  final double proteinGPerKg;
  final double? bodyFatPct;
  final double? leanMassKg;
  final double? heightCm;
}

class Targets {
  const Targets({
    required this.kcal,
    required this.proteinG,
    required this.fatG,
    required this.carbsG,
    required this.fiberG,
    required this.satFatMaxG,
    required this.addedSugarMaxG,
    required this.floorKcal,
    required this.effectiveRateKgWeek,
    required this.notes,
    required this.proteinBasisKg,
  });

  final double kcal;
  final double proteinG;
  final double fatG;
  final double carbsG;
  final double fiberG;
  final double satFatMaxG;
  final double addedSugarMaxG;
  final double floorKcal;

  /// Signed rate actually planned after safety clamping.
  final double effectiveRateKgWeek;

  /// Explanations for any clamping, shown in the UI.
  final List<String> notes;
  final double proteinBasisKg;

  Targets copyWith({double? kcal}) => TargetEngine.withKcal(this, kcal ?? this.kcal);
}

abstract final class TargetEngine {
  static const double maxLossPctPerWeek = 1;
  static const double maxGainPctPerWeek = 0.5;

  static double floorKcal(Sex sex, double bmr) =>
      math.max(bmr * 1.1, sex == Sex.male ? 1500 : 1200);

  /// Signed rate after caps.
  static ({double rate, String? note}) clampRate(GoalType goal, double rateKgWeek, double weightKg) {
    final r = rateKgWeek.abs();
    switch (goal) {
      case GoalType.maintain:
        return (rate: 0, note: null);
      case GoalType.lose:
        final cap = weightKg * maxLossPctPerWeek / 100;
        if (r > cap) {
          return (rate: -cap, note: 'Loss rate capped at 1% of body weight per week (${cap.toStringAsFixed(2)} kg) to protect muscle and energy.');
        }
        return (rate: -r, note: null);
      case GoalType.gain:
        final cap = weightKg * maxGainPctPerWeek / 100;
        if (r > cap) {
          return (rate: cap, note: 'Gain rate capped at 0.5% of body weight per week (${cap.toStringAsFixed(2)} kg) to limit fat gain.');
        }
        return (rate: r, note: null);
    }
  }

  static bool highBodyFat(Sex sex, double weightKg, double? bodyFatPct, double? heightCm) {
    if (bodyFatPct != null) return bodyFatPct > (sex == Sex.male ? 25 : 32);
    if (heightCm != null && heightCm > 0) {
      final bmi = weightKg / math.pow(heightCm / 100, 2);
      return bmi >= 30;
    }
    return false;
  }

  static Targets compute(TargetInputs i) {
    final notes = <String>[];
    final rate = clampRate(i.goalType, i.goalRateKgWeek, i.weightKg);
    if (rate.note != null) notes.add(rate.note!);
    final floor = floorKcal(i.sex, i.bmr);
    var kcal = i.tdee + rate.rate * kcalPerKg / 7;
    var effective = rate.rate;
    if (kcal < floor) {
      kcal = floor;
      effective = (floor - i.tdee) * 7 / kcalPerKg;
      notes.add('Calories held at your safety floor (${floor.round()} kcal); expected loss is slower (${effective.abs().toStringAsFixed(2)} kg/week).');
    }
    kcal = (kcal / 10).roundToDouble() * 10;
    // Tidy numbers, but never tidied to below the safety floor.
    if (kcal < floor) kcal = (floor / 10).ceilToDouble() * 10;

    // Protein basis.
    var basis = i.weightKg;
    if (highBodyFat(i.sex, i.weightKg, i.bodyFatPct, i.heightCm)) {
      if (i.leanMassKg != null) {
        basis = i.leanMassKg! / (i.sex == Sex.male ? 0.85 : 0.75);
      } else if (i.bodyFatPct != null) {
        basis = i.weightKg * (1 - i.bodyFatPct! / 100) / (i.sex == Sex.male ? 0.85 : 0.75);
      } else if (i.goalWeightKg != null && i.goalWeightKg! < i.weightKg) {
        basis = i.goalWeightKg!;
      }
      basis = math.min(basis, i.weightKg);
      notes.add('Protein is based on ${basis.toStringAsFixed(0)} kg (lean-mass estimate) rather than total weight.');
    }
    final gPerKg = i.proteinGPerKg.clamp(1.6, 2.2);
    return _build(kcal: kcal, proteinG: basis * gPerKg, weightKg: i.weightKg, floor: floor, effective: effective, notes: notes, basis: basis);
  }

  static Targets withKcal(Targets t, double kcal) => _build(
        kcal: kcal,
        proteinG: t.proteinG,
        weightKg: t.proteinBasisKg,
        floor: t.floorKcal,
        effective: t.effectiveRateKgWeek,
        notes: t.notes,
        basis: t.proteinBasisKg,
      );

  static Targets _build({
    required double kcal,
    required double proteinG,
    required double weightKg,
    required double floor,
    required double effective,
    required List<String> notes,
    required double basis,
  }) {
    double r5(double x) => (x / 5).roundToDouble() * 5;
    final protein = r5(proteinG);
    final fatMin = 0.6 * weightKg;
    var fat = math.max(fatMin, 0.25 * kcal / 9);
    var carbs = (kcal - protein * 4 - fat * 9) / 4;
    if (carbs < 0) {
      fat = math.max(fatMin, (kcal - protein * 4) / 9);
      carbs = math.max(0, (kcal - protein * 4 - fat * 9) / 4);
    }
    return Targets(
      kcal: kcal,
      proteinG: protein,
      fatG: r5(fat),
      carbsG: r5(carbs),
      fiberG: (14 * kcal / 1000).roundToDouble(),
      satFatMaxG: (0.10 * kcal / 9).roundToDouble(),
      addedSugarMaxG: (0.10 * kcal / 4).roundToDouble(),
      floorKcal: floor,
      effectiveRateKgWeek: effective,
      notes: notes,
      proteinBasisKg: basis,
    );
  }

  /// Calorie band for scoring: ±7% when cutting or bulking, ±10% maintaining.
  static ({double lo, double hi}) band(double kcal, GoalType goal) {
    final p = goal == GoalType.maintain ? 0.10 : 0.07;
    return (lo: kcal * (1 - p), hi: kcal * (1 + p));
  }

  /// Days until the next weekly check-in ([weekday] 1 = Monday).
  static int daysUntilCheckIn(DateTime today, int weekday) {
    final diff = (weekday - today.weekday) % 7;
    return diff;
  }

  /// Weekly application of calorie targets: the computed target only
  /// replaces the applied one on the check-in day (or when none exists).
  static ({double kcal, bool changed, DateTime? checkInOn}) applyWeekly({
    required double? appliedKcal,
    required DateTime? lastCheckIn,
    required double computedKcal,
    required DateTime today,
    required int checkInWeekday,
  }) {
    final t = dayOf(today);
    if (appliedKcal == null) return (kcal: computedKcal, changed: true, checkInOn: t);
    final isCheckIn = t.weekday == checkInWeekday;
    final alreadyToday = lastCheckIn != null && sameDay(lastCheckIn, t);
    final overdue = lastCheckIn == null || daysBetween(lastCheckIn, t) >= 7;
    if ((isCheckIn && !alreadyToday) || overdue) {
      return (kcal: computedKcal, changed: computedKcal != appliedKcal, checkInOn: t);
    }
    return (kcal: appliedKcal, changed: false, checkInOn: lastCheckIn);
  }
}

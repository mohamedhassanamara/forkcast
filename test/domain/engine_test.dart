import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';
import 'package:forkcast/domain/engine/quest_generator.dart';
import 'package:forkcast/domain/engine/reminder_planner.dart';
import 'package:forkcast/domain/engine/targets.dart';
import 'package:forkcast/domain/engine/tdee.dart';
import 'package:forkcast/domain/engine/trend.dart';
import 'package:forkcast/domain/engine/walk_planner.dart';
import 'package:forkcast/domain/entities/enums.dart';

void main() {
  final d0 = DateTime(2026, 9, 1);

  group('trend', () {
    test('first point equals the reading; EMA moves 10% per day', () {
      final r = TrendEngine.compute([WeighIn(d0, 80), WeighIn(addDays(d0, 1), 81)]);
      expect(r.points.first.trend, 80);
      expect(r.points.last.trend, closeTo(80.1, 1e-9));
    });

    test('irregular gaps use alpha_eff = 1-(1-a)^dt', () {
      final r = TrendEngine.compute([WeighIn(d0, 80), WeighIn(addDays(d0, 5), 79)]);
      final aEff = 1 - math.pow(0.9, 5);
      expect(r.points.last.trend, closeTo(80 - aEff, 1e-9));
    });

    test('outliers are flagged and down-weighted', () {
      final r = TrendEngine.compute([WeighIn(d0, 80), WeighIn(addDays(d0, 1), 84)]);
      expect(r.points.last.outlier, isTrue);
      expect(r.points.last.trend, closeTo(80 + 0.05 * 4, 1e-9));
    });

    test('multiple readings per day are averaged', () {
      final r = TrendEngine.compute([WeighIn(d0, 80), WeighIn(d0.add(const Duration(hours: 10)), 81)]);
      expect(r.points.single.raw, 80.5);
    });

    test('weekly rate from regression of trend', () {
      final ws = [for (var i = 0; i < 40; i++) WeighIn(addDays(d0, i), 90 - 0.1 * i)];
      final r = TrendEngine.compute(ws);
      final rate = r.rate(14, addDays(d0, 39))!;
      expect(rate.kgPerWeek, closeTo(-0.7, 0.1));
      expect(rate.pctPerWeek, lessThan(0));
      expect(r.rate(14, d0), isNull);
    });
  });

  group('TDEE', () {
    test('BMR Mifflin–St Jeor', () {
      expect(bmrMifflin(sex: Sex.male, weightKg: 80, heightCm: 180, age: 30), closeTo(1780, 1e-9));
      expect(bmrMifflin(sex: Sex.female, weightKg: 60, heightCm: 165, age: 30), closeTo(1320.25, 1e-9));
    });

    test('day completeness heuristic', () {
      expect(isDayComplete(closedByUser: true, mealSlotsLogged: 0, kcal: 0, targetKcal: 2000), isTrue);
      expect(isDayComplete(closedByUser: false, mealSlotsLogged: 2, kcal: 1200, targetKcal: 2000), isTrue);
      expect(isDayComplete(closedByUser: false, mealSlotsLogged: 2, kcal: 1100, targetKcal: 2000), isFalse);
      expect(isDayComplete(closedByUser: false, mealSlotsLogged: 1, kcal: 2000, targetKcal: 2000), isFalse);
    });

    test('synthetic 60-day user with true TDEE 2600 converges within ±150 by day 35', () {
      const trueTdee = 2600.0;
      final rnd = math.Random(42);
      var weight = 85.0;
      final intakes = <DayIntake>[];
      final weighIns = <WeighIn>[];
      for (var i = 0; i < 60; i++) {
        final day = addDays(d0, i);
        final eaten = 2100 + (rnd.nextDouble() - 0.5) * 600; // 1800–2400
        final incomplete = i % 5 == 3;
        intakes.add(DayIntake(day: day, kcal: incomplete ? eaten * 0.5 : eaten, complete: !incomplete));
        if (i % 4 != 2) {
          weighIns.add(WeighIn(day.add(const Duration(hours: 7)), weight + (rnd.nextDouble() - 0.5) * 1.2));
        }
        weight += (eaten - trueTdee) / kcalPerKg;
      }
      final trend = TrendEngine.compute(weighIns);
      final est = TdeeEngine.run(
        start: d0,
        today: addDays(d0, 59),
        sex: Sex.male,
        heightCm: 180,
        birthDate: DateTime(1996, 1, 1),
        activity: ActivityLevel.sedentary,
        intakes: intakes,
        trend: trend,
      );
      expect(est.length, 60);
      // Prior is far off (sedentary ≈ 2,200).
      expect((est.first.tdee - trueTdee).abs(), greaterThan(300));
      for (var i = 34; i < 60; i++) {
        expect((est[i].tdee - trueTdee).abs(), lessThanOrEqualTo(150), reason: 'day ${i + 1}: ${est[i].tdee}');
      }
      for (var i = 1; i < est.length; i++) {
        expect((est[i].tdee - est[i - 1].tdee).abs(), lessThanOrEqualTo(50 + 1e-9));
      }
      for (var i = 7; i < est.length; i++) {
        expect((est[i].tdee - est[i - 7].tdee).abs(), lessThanOrEqualTo(150 + 1e-9));
      }
      expect(est.last.confidence, isNot(Confidence.low));
    });

    test('low confidence with too few complete days, with a reason', () {
      final est = TdeeEngine.run(
        start: d0,
        today: addDays(d0, 5),
        sex: Sex.female,
        heightCm: 165,
        birthDate: DateTime(1990, 1, 1),
        activity: ActivityLevel.moderate,
        intakes: const [],
        trend: TrendEngine.compute([WeighIn(d0, 60)]),
      );
      expect(est.last.confidence, Confidence.low);
      expect(est.last.reason, contains('complete days'));
      expect(est.last.tdee, closeTo(est.last.bmr * 1.55, 1e-6));
    });

    test('estimate stays within [BMR×1.1, BMR×2.6]', () {
      final intakes = [for (var i = 0; i < 40; i++) DayIntake(day: addDays(d0, i), kcal: 9000, complete: true)];
      final ws = [for (var i = 0; i < 40; i++) WeighIn(addDays(d0, i), 70 - 0.2 * i)];
      final est = TdeeEngine.run(
        start: d0, today: addDays(d0, 39), sex: Sex.male, heightCm: 175, birthDate: DateTime(1990), activity: ActivityLevel.extreme,
        intakes: intakes, trend: TrendEngine.compute(ws),
      );
      for (final e in est) {
        expect(e.tdee, lessThanOrEqualTo(e.bmr * 2.6 + 1e-6));
        expect(e.tdee, greaterThanOrEqualTo(e.bmr * 1.1 - 1e-6));
      }
    });
  });

  group('targets', () {
    TargetInputs inp({GoalType goal = GoalType.lose, double rate = 0.5, double weight = 80, double tdee = 2600, Sex sex = Sex.male, double bmr = 1780, double? bf}) =>
        TargetInputs(sex: sex, goalType: goal, goalRateKgWeek: rate, weightKg: weight, tdee: tdee, bmr: bmr, bodyFatPct: bf, heightCm: 180);

    test('calorie target = TDEE + rate × 7700 / 7', () {
      final t = TargetEngine.compute(inp());
      expect(t.kcal, 2050);
      expect(t.effectiveRateKgWeek, -0.5);
    });

    test('loss rate capped at 1%/week, gain at 0.5%/week, with notes', () {
      final loss = TargetEngine.compute(inp(rate: 1.5, tdee: 3200));
      expect(loss.effectiveRateKgWeek, closeTo(-0.8, 1e-9));
      expect(loss.notes.first, contains('1%'));
      final gain = TargetEngine.compute(inp(goal: GoalType.gain, rate: 1));
      expect(gain.effectiveRateKgWeek, closeTo(0.4, 1e-9));
    });

    test('floor: never below max(BMR×1.1, 1500 male / 1200 female)', () {
      final m = TargetEngine.compute(inp(tdee: 1900, rate: 0.8));
      expect(m.kcal, greaterThanOrEqualTo(1958));
      expect(m.notes.any((n) => n.contains('floor')), isTrue);
      final f = TargetEngine.compute(inp(sex: Sex.female, bmr: 1000, tdee: 1500, weight: 55, rate: 0.5));
      expect(f.kcal, 1200);
      expect(TargetEngine.floorKcal(Sex.male, 1200), 1500);
    });

    test('macros: protein 1.8 g/kg, fat ≥ 0.6 g/kg and ~25%, carbs remainder, fiber 14/1000', () {
      final t = TargetEngine.compute(inp());
      expect(t.proteinG, 145);
      expect(t.fatG, greaterThanOrEqualTo(48));
      expect(t.carbsG * 4 + t.proteinG * 4 + t.fatG * 9, closeTo(t.kcal, 40));
      expect(t.fiberG, 29);
    });

    test('high body fat uses a lean-mass protein basis', () {
      final t = TargetEngine.compute(inp(weight: 110, bf: 35, tdee: 3000, bmr: 2100));
      expect(t.proteinBasisKg, lessThan(110));
      expect(t.proteinG, lessThan(110 * 1.8));
    });

    test('weekly application only on check-in day', () {
      final mon = DateTime(2026, 12, 14);
      expect(mon.weekday, DateTime.monday);
      final wed = addDays(mon, 2);
      final keep = TargetEngine.applyWeekly(appliedKcal: 2000, lastCheckIn: mon, computedKcal: 2100, today: wed, checkInWeekday: 1);
      expect(keep.kcal, 2000);
      final next = TargetEngine.applyWeekly(appliedKcal: 2000, lastCheckIn: mon, computedKcal: 2100, today: addDays(mon, 7), checkInWeekday: 1);
      expect(next.kcal, 2100);
      expect(TargetEngine.daysUntilCheckIn(wed, 1), 5);
    });
  });

  group('drift detector', () {
    DriftResult run({
      GoalType goal = GoalType.lose,
      double rate = -0.5,
      int w = 12,
      int c = 13,
      double? s14 = -0.5,
      double? s28 = -0.5,
      double? s10 = -0.5,
      double inBand = 0.9,
      double over = 0.05,
    }) =>
        DriftDetector.detect(DriftInputs(
          goalType: goal, goalRateKgWeek: rate, weighIns14: w, completeDays14: c, slope14: s14, slope28: s28, slope10: s10,
          inBandFraction14: inBand, overFraction14: over, underFraction14: 0,
        ));

    test('insufficient data', () => expect(run(w: 5).state, DriftState.insufficientData));
    test('on track', () => expect(run(s14: -0.45).state, DriftState.onTrack));
    test('drifting slow', () => expect(run(s14: -0.2, s28: -0.25).state, DriftState.driftingSlow));
    test('drifting wrong way', () => expect(run(s14: 0.3, s28: 0.2, s10: 0.35).state, DriftState.driftingWrongWay));
    test('plateau', () => expect(run(s14: -0.05, s28: 0.02).state, DriftState.plateau));
    test('adherence problem: poor logging', () => expect(run(s14: 0.1, c: 7).state, DriftState.adherenceProblem));
    test('adherence problem: intake mostly over', () => expect(run(s14: -0.1, over: 0.6, inBand: 0.3).state, DriftState.adherenceProblem));
    test('maintain', () {
      expect(run(goal: GoalType.maintain, rate: 0, s14: 0.1).state, DriftState.onTrack);
      expect(run(goal: GoalType.maintain, rate: 0, s14: 0.4).state, DriftState.driftingWrongWay);
    });
    test('bulking too fast', () => expect(run(goal: GoalType.gain, rate: 0.25, s14: 0.6, s28: 0.5, s10: 0.6).state, DriftState.driftingFast));

    test('advice: NEAT first, then calories, diet break after 8 weeks', () {
      const plateau = DriftResult(DriftState.plateau, 'flat');
      final first = AdvicePolicy.build(const AdviceContext(goalType: GoalType.lose, drift: plateau));
      expect(first.any((a) => a.type == AdviceType.raiseSteps && a.stepGoalDelta >= 1500), isTrue);
      expect(first.any((a) => a.type == AdviceType.lowerCalories), isFalse);
      final later = AdvicePolicy.build(const AdviceContext(goalType: GoalType.lose, drift: plateau, stepGoalAlreadyRaised: true, weeksInState: 2));
      final lower = later.firstWhere((a) => a.type == AdviceType.lowerCalories);
      expect(lower.kcalDelta, inInclusiveRange(-150, -100));
      final atFloor = AdvicePolicy.build(const AdviceContext(goalType: GoalType.lose, drift: plateau, stepGoalAlreadyRaised: true, weeksInState: 2, atFloor: true));
      expect(atFloor.any((a) => a.type == AdviceType.lowerCalories), isFalse);
      final brk = AdvicePolicy.build(const AdviceContext(goalType: GoalType.lose, drift: plateau, weeksInDeficit: 9));
      expect(brk.any((a) => a.type == AdviceType.dietBreak), isTrue);
      final adh = AdvicePolicy.build(const AdviceContext(goalType: GoalType.lose, drift: DriftResult(DriftState.adherenceProblem, 'x')));
      expect(adh.first.type, AdviceType.logMore);
      expect(adh.any((a) => a.kcalDelta != 0), isFalse);
      final bulk = AdvicePolicy.build(const AdviceContext(goalType: GoalType.gain, drift: DriftResult(DriftState.driftingSlow, 'slow')));
      expect(bulk.any((a) => a.type == AdviceType.raiseCalories && a.kcalDelta > 0), isTrue);
    });
  });

  group('day scoring', () {
    DayScore s({double kcal = 2000, double protein = 150, double nutr = 80, bool complete = true, bool weigh = true, int steps = 9000, bool paused = false, bool rest = false}) =>
        DayScoring.score(DayScoreInput(
          goalType: GoalType.lose, kcal: kcal, kcalTarget: 2000, floorKcal: 1600, proteinG: protein, proteinTargetG: 150,
          nutrientScore: nutr, mealSlotsLogged: 3, complete: complete, weighedIn: weigh, steps: steps, stepGoal: 9000, winsPaused: paused, restDay: rest,
        ));

    test('win', () => expect(s().result, MatchResult.win));
    test('band edge ±7% is still a win', () {
      expect(s(kcal: 2140).result, MatchResult.win);
      expect(s(kcal: 1860).result, MatchResult.win);
      expect(s(kcal: 2150).result, MatchResult.draw);
    });
    test('incomplete day is a loss', () => expect(s(complete: false).result, MatchResult.loss));
    test('> 20% off is a loss', () => expect(s(kcal: 2450).result, MatchResult.loss));
    test('score < 45 is a loss', () => expect(s(protein: 0, nutr: 0, weigh: false, steps: 0, kcal: 2300).result, MatchResult.loss));
    test('draw in between', () => expect(s(kcal: 2250).result, MatchResult.draw));
    test('under floor is under-fueled, never a win', () {
      final r = s(kcal: 1500);
      expect(r.result, MatchResult.underFueled);
      expect(r.components['calories'], 0);
    });
    test('paused wins become draws', () => expect(s(paused: true).result, MatchResult.draw));
    test('rest day not scored', () => expect(s(rest: true).result, MatchResult.rest));
    test('projection text', () {
      final p = DayScoring.project(goalType: GoalType.lose, kcal: 1720, kcalTarget: 2000, proteinG: 95, proteinTargetG: 150);
      expect(p.text, contains('280 kcal'));
      expect(p.text, contains('40 g protein'));
    });
    test('weekly verdict uses the trend', () {
      expect(WeeklyVerdicts.verdict(goal: GoalType.lose, trendStart: 80, trendEnd: 79.6), WeeklyVerdict.win);
      expect(WeeklyVerdicts.verdict(goal: GoalType.lose, trendStart: 80, trendEnd: 80.05), WeeklyVerdict.draw);
      expect(WeeklyVerdicts.verdict(goal: GoalType.lose, trendStart: 80, trendEnd: 80.3), WeeklyVerdict.loss);
      expect(WeeklyVerdicts.verdict(goal: GoalType.gain, trendStart: 70, trendEnd: 70.2), WeeklyVerdict.win);
    });
  });

  group('walk planner', () {
    final today = DateTime(2026, 12, 19);
    List<MealTimeLog> meals() => [
          for (var i = 1; i <= 21; i++) ...[
            MealTimeLog(MealSlot.breakfast, atMinute(addDays(today, -i), 7 * 60 + 30), 400),
            MealTimeLog(MealSlot.lunch, atMinute(addDays(today, -i), 12 * 60 + 30 + (i % 3) * 10), 700),
            MealTimeLog(MealSlot.dinner, atMinute(addDays(today, -i), 20 * 60), 900),
          ],
        ];
    List<HourlySteps> hourly() => [
          for (var i = 1; i <= 28; i++)
            for (var h = 7; h < 23; h++) HourlySteps(addDays(today, -i), h, (h >= 14 && h < 17) ? 100 : 800),
        ];
    WalkPlannerInput input(DriftState drift, {int quietStart = 22 * 60, int quietEnd = 7 * 60, int goal = 8000}) => WalkPlannerInput(
          today: today, hourly: hourly(), meals: meals(), wakeMinute: 7 * 60, sleepMinute: 23 * 60,
          quietStart: quietStart, quietEnd: quietEnd, drift: drift, stepGoal: goal,
        );

    test('learns median meal times and falls back to defaults', () {
      final t = WalkPlanner.typicalMealTimes(meals(), today);
      expect(t[MealSlot.breakfast], 450);
      expect(t[MealSlot.lunch], 760);
      expect(t[MealSlot.snack], MealSlot.snack.defaultMinuteOfDay);
    });

    test('finds low-activity windows', () {
      final w = WalkPlanner.lowActivityWindows(WalkPlanner.medianHourly(hourly()), 7 * 60, 23 * 60);
      expect(w.first.startHour, 14);
      expect(w.first.hours, 3);
    });

    test('number of walks by drift state; post-meal first after the largest meal', () {
      final one = WalkPlanner.plan(input(DriftState.onTrack));
      expect(one.length, 1);
      expect(one.single.kind, WalkKind.postMeal);
      expect(one.single.start, atMinute(today, 20 * 60 + 20));
      expect(WalkPlanner.plan(input(DriftState.plateau)).length, 2);
      final three = WalkPlanner.plan(input(DriftState.driftingWrongWay));
      expect(three.length, 3);
      expect(three.map((w) => w.kind), contains(WalkKind.postMeal));
    });

    test('never in quiet hours, max 3', () {
      final quiet = WalkPlanner.plan(input(DriftState.driftingWrongWay, quietStart: 19 * 60, quietEnd: 7 * 60));
      for (final w in quiet) {
        expect(minuteOfDay(w.start) < 19 * 60, isTrue);
      }
      expect(WalkPlanner.plan(WalkPlannerInput(
        today: today, hourly: hourly(), meals: meals(), wakeMinute: 420, sleepMinute: 1380, quietStart: 1320, quietEnd: 420,
        drift: DriftState.driftingWrongWay, stepGoal: 20000, walksOverride: 9,
      )).length, lessThanOrEqualTo(3));
    });

    test('evening walk when the 18:00 gap is > 3,000', () {
      final plans = WalkPlanner.plan(WalkPlannerInput(
        today: today, hourly: const [], meals: const [], wakeMinute: 420, sleepMinute: 1380, quietStart: 1320, quietEnd: 420,
        drift: DriftState.driftingWrongWay, stepGoal: 12000,
      ));
      expect(plans.any((p) => p.kind == WalkKind.evening), isTrue);
    });

    test('verification from step samples', () {
      final p = WalkPlan(start: atMinute(today, 13 * 60), end: atMinute(today, 13 * 60 + 15), kind: WalkKind.postMeal, reason: '', minutes: 15);
      final samples = [
        StepSample(atMinute(today, 13 * 60 + 2), atMinute(today, 13 * 60 + 12), 1100),
        StepSample(atMinute(today, 10 * 60), atMinute(today, 10 * 60 + 10), 5000),
      ];
      expect(WalkPlanner.stepsInWindow(p, samples), 1100);
      expect(WalkPlanner.verify(p, samples), isTrue);
      final hourlyBucket = [StepSample(atMinute(today, 13 * 60), atMinute(today, 14 * 60), 1500)];
      expect(WalkPlanner.verify(p, hourlyBucket), isTrue);
      expect(WalkPlanner.verify(p, [StepSample(atMinute(today, 13 * 60), atMinute(today, 13 * 60 + 10), 400)]), isFalse);
    });
  });

  group('reminder planner', () {
    final day = DateTime(2026, 12, 19);
    ReminderPlannerInput input({DateTime? now, Map<ReminderType, int> ignores = const {}, Set<MealSlot> logged = const {}, bool weighed = false, int walks = 3}) => ReminderPlannerInput(
          day: day, now: now ?? atMinute(day, 6 * 60), wakeMinute: 7 * 60, sleepMinute: 23 * 60, quietStart: 22 * 60 + 30, quietEnd: 6 * 60 + 30,
          typicalMealTimes: const {MealSlot.breakfast: 480, MealSlot.lunch: 780, MealSlot.dinner: 1170},
          loggedSlots: logged, weighedIn: weighed, dayClosed: false, isCheckInDay: true, consecutiveIgnores: ignores,
          walks: [
            for (var i = 0; i < walks; i++)
              (questId: 'q$i', plan: WalkPlan(start: atMinute(day, 600 + i * 120), end: atMinute(day, 615 + i * 120), kind: WalkKind.postMeal, reason: 'r', minutes: 15)),
          ],
        );

    test('daily cap of 6', () {
      final p = ReminderPlanner.plan(input());
      expect(p.notifications.length, 6);
      expect(p.notifications.map((n) => n.id).toSet().length, 6);
    });

    test('meal reminder 45 min after typical time; skipped when logged', () {
      final p = ReminderPlanner.plan(input(walks: 0, logged: {MealSlot.breakfast}));
      final meals = p.notifications.where((n) => n.type == ReminderType.meal).toList();
      expect(meals.map((m) => minuteOfDay(m.at)), [825, 1215]);
      expect(meals.first.payload, 'log?slot=lunch');
    });

    test('weigh-in skipped if already weighed; close day at 21:30', () {
      final p = ReminderPlanner.plan(input(weighed: true, walks: 0));
      expect(p.notifications.any((n) => n.type == ReminderType.weighIn), isFalse);
      expect(minuteOfDay(p.notifications.firstWhere((n) => n.type == ReminderType.closeDay).at), 21 * 60 + 30);
    });

    test('only future times; stable ids are idempotent', () {
      final a = ReminderPlanner.plan(input(now: atMinute(day, 14 * 60)));
      final b = ReminderPlanner.plan(input(now: atMinute(day, 14 * 60)));
      expect(a.notifications, b.notifications);
      expect(a.notifications.every((n) => n.at.isAfter(atMinute(day, 14 * 60))), isTrue);
    });

    test('ignored ≥ 5 times → reduced frequency with explanation', () {
      final p = ReminderPlanner.plan(input(ignores: {ReminderType.meal: 6}));
      expect(p.adaptations[ReminderType.meal], contains('every other day'));
      final other = ReminderPlanner.plan(ReminderPlannerInput(
        day: addDays(day, 1), now: atMinute(addDays(day, 1), 0), wakeMinute: 420, sleepMinute: 1380, quietStart: 1350, quietEnd: 390,
        typicalMealTimes: const {}, loggedSlots: const {}, weighedIn: false, dayClosed: false, walks: const [], isCheckInDay: false,
        consecutiveIgnores: const {ReminderType.meal: 6},
      ));
      final today = p.notifications.any((n) => n.type == ReminderType.meal);
      final tomorrow = other.notifications.any((n) => n.type == ReminderType.meal);
      expect(today != tomorrow, isTrue);
    });

    test('quiet hours respected', () {
      final p = ReminderPlanner.plan(ReminderPlannerInput(
        day: day, now: atMinute(day, 0), wakeMinute: 420, sleepMinute: 1380, quietStart: 12 * 60, quietEnd: 14 * 60,
        typicalMealTimes: const {MealSlot.lunch: 12 * 60}, loggedSlots: const {}, weighedIn: false, dayClosed: false, walks: const [], isCheckInDay: false,
      ));
      expect(p.notifications.where((n) => n.type == ReminderType.meal && minuteOfDay(n.at) < 14 * 60 && minuteOfDay(n.at) >= 12 * 60), isEmpty);
    });
  });

  group('quest generator', () {
    final day = DateTime(2026, 12, 19); // Saturday
    final walk = WalkPlan(start: atMinute(day, 800), end: atMinute(day, 815), kind: WalkKind.postMeal, reason: 'r', minutes: 15);
    List<QuestSpec> gen(DriftState s, {bool weekend = false}) =>
        QuestGenerator.generate(QuestContext(day: day, drift: s, walks: [walk, walk], weakWeekends: weekend, lowFiberDays7: 4));

    test('on track: light quests', () {
      final q = gen(DriftState.onTrack);
      expect(q.map((x) => x.type), containsAll([QuestType.hitProtein, QuestType.logAllMealsBy21, QuestType.walk]));
      expect(q.any((x) => x.comeback), isFalse);
    });
    test('plateau: comeback quests with timed walks', () {
      final q = gen(DriftState.plateau);
      expect(q.where((x) => x.type == QuestType.walk).length, 2);
      expect(q.map((x) => x.type), containsAll([QuestType.logWithin30, QuestType.bandStreak3, QuestType.hitFiber]));
      expect(q.where((x) => x.type == QuestType.walk).first.xp, greaterThan(25));
    });
    test('wrong way + weekend weak spot', () {
      final q = gen(DriftState.driftingWrongWay, weekend: true);
      expect(q.map((x) => x.type), contains(QuestType.weekendBand));
    });
    test('adherence problem: logging quests', () {
      final q = gen(DriftState.adherenceProblem);
      expect(q.map((x) => x.type), containsAll([QuestType.logWithin30, QuestType.logAllMealsBy21, QuestType.closeDay]));
    });
    test('insufficient data: weigh-in quest', () {
      expect(gen(DriftState.insufficientData).first.type, QuestType.weighIn);
    });
    test('verification', () {
      final q = gen(DriftState.onTrack);
      final protein = q.firstWhere((x) => x.type == QuestType.hitProtein);
      expect(QuestVerifier.evaluate(protein, QuestFacts(now: atMinute(day, 600), proteinG: 140, proteinTargetG: 150)), QuestStatus.done);
      expect(QuestVerifier.evaluate(protein, QuestFacts(now: atMinute(day, 600), proteinG: 50, proteinTargetG: 150)), QuestStatus.active);
      expect(QuestVerifier.evaluate(protein, QuestFacts(now: atMinute(day, 600), proteinG: 50, proteinTargetG: 150, closed: true)), QuestStatus.failed);
      final w = q.firstWhere((x) => x.type == QuestType.walk);
      expect(QuestVerifier.evaluate(w, QuestFacts(now: atMinute(day, 900), stepSamples: [StepSample(atMinute(day, 802), atMinute(day, 812), 1200)])), QuestStatus.done);
      expect(QuestVerifier.evaluate(w, QuestFacts(now: atMinute(day, 900))), QuestStatus.expired);
      expect(QuestVerifier.evaluate(w, QuestFacts(now: atMinute(day, 900), manualDone: true)), QuestStatus.done);
    });
  });
}

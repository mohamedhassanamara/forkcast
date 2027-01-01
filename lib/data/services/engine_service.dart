import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/data/repos/supplement_repository.dart';
import 'package:forkcast/data/repos/water_repository.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';
import 'package:forkcast/domain/engine/gap_fixer.dart';
import 'package:forkcast/domain/engine/hydration.dart';
import 'package:forkcast/domain/engine/quest_generator.dart';
import 'package:forkcast/domain/engine/targets.dart';
import 'package:forkcast/domain/engine/tdee.dart';
import 'package:forkcast/domain/engine/trend.dart';
import 'package:forkcast/domain/engine/walk_planner.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/game/game_engine.dart';
import 'package:forkcast/domain/game/shop.dart';
import 'package:forkcast/domain/health/health_rules.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/dri.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/nutrients/nutrient_targets.dart';
import 'package:uuid/uuid.dart';

/// One engine input that came from Apple Health, for the Insights screen.
class HealthInput {
  const HealthInput(this.label, this.value, this.source);
  final String label;
  final String value;
  final String source;
}

class QuestView {
  const QuestView(this.row, this.spec);
  final QuestRow row;
  final QuestSpec spec;
  QuestStatus get status => QuestStatus.values.byName(row.status);
}

class Dashboard {
  const Dashboard({
    required this.profile,
    required this.today,
    required this.now,
    required this.targets,
    required this.nutrientTargets,
    required this.summary,
    required this.nutrientScore,
    required this.projection,
    required this.status,
    required this.quests,
    required this.advice,
    required this.gaps,
    required this.trend,
    required this.tdee,
    required this.tdeeHistory,
    required this.drift,
    required this.stepGoal,
    required this.stepsToday,
    required this.workoutsToday,
    required this.weighedInToday,
    required this.nextCheckInDays,
    required this.winsPaused,
    required this.underFuelNote,
    required this.healthInputs,
    required this.game,
    required this.snapshots,
    required this.tdeeExplanation,
    required this.activityAdjustment,
    this.weighIns14 = 0,
    this.completeDays14 = 0,
    this.purchases = const [],
    this.results = const {},
    this.usual,
    this.latestWeighIn,
    required this.water,
    this.supplements = const [],
  });

  /// The newest reading, exactly as the scale gave it.
  final WeightEntry? latestWeighIn;
  final WaterDay water;

  /// What the user takes, by name.
  final List<Supplement> supplements;

  /// What the trend is read from: the last 14 days.
  final int weighIns14;
  final int completeDays14;

  /// Match result per day (yyyymmdd) of every scored day.
  final Map<int, MatchResult> results;

  /// What the user usually has around now, when it is not logged yet.
  final ({MealSlot slot, UsualMeal meal})? usual;

  final UserProfile profile;
  final DateTime today;
  final DateTime now;
  final Targets targets;
  final Map<String, NutrientTarget> nutrientTargets;
  final DaySummary summary;
  final NutrientScore nutrientScore;
  final ({MatchResult projected, String text}) projection;
  final DayStatus? status;
  final List<QuestView> quests;
  final List<EngineAdvice> advice;
  final List<NutrientGap> gaps;
  final TrendResult trend;
  final TdeeEstimate tdee;
  final List<TdeeEstimate> tdeeHistory;
  final DriftResult drift;
  final int stepGoal;
  final int? stepsToday;
  final List<Workout> workoutsToday;
  final bool weighedInToday;
  final int nextCheckInDays;
  final bool winsPaused;
  final String? underFuelNote;
  final List<HealthInput> healthInputs;
  final GameState game;
  final List<EngineSnapshot> snapshots;
  final String? tdeeExplanation;

  /// Optional activity-adjusted shift applied to today's target.
  final double activityAdjustment;

  final List<Purchase> purchases;

  int get coins => math.max(0, game.coinsEarned - purchases.fold(0, (a, p) => a + p.price));
  bool owns(String itemId) => purchases.any((p) => p.itemId == itemId);

  bool get dayClosed => status?.markedComplete ?? false;
  bool get restDay => status?.restDay ?? false;
  double get kcalTarget => targets.kcal + activityAdjustment;
}

class WeeklyReview {
  const WeeklyReview({
    required this.from,
    required this.to,
    required this.verdict,
    required this.trendStart,
    required this.trendEnd,
    required this.avgIntake,
    required this.avgTarget,
    required this.tdeeStart,
    required this.tdeeEnd,
    required this.topSources,
    required this.lowNutrients,
    required this.record,
    required this.nextTarget,
    required this.nextStepGoal,
    required this.weekdayAvg,
    required this.weekendAvg,
    required this.avgSleepMin,
    required this.notes,
  });

  final DateTime from;
  final DateTime to;
  final WeeklyVerdict verdict;
  final double? trendStart;
  final double? trendEnd;
  final double avgIntake;
  final double avgTarget;
  final double? tdeeStart;
  final double? tdeeEnd;
  final List<({String name, double kcal, int? foodId})> topSources;

  /// Nutrient key → number of days under 70% of target.
  final List<(String, int)> lowNutrients;
  final Record record;
  final double nextTarget;
  final int nextStepGoal;
  final double? weekdayAvg;
  final double? weekendAvg;
  final double? avgSleepMin;
  final List<String> notes;
}

class EngineService {
  EngineService({required this.db, required this.foods, required this.logs, required this.dri});

  final AppDatabase db;
  final FoodRepository foods;
  final LogRepository logs;
  final DriTable dri;
  static const _uuid = Uuid();

  /// [timeZone] tells the hemisphere, for the season behind the water target.
  Future<Dashboard?> refresh({DateTime? now, String timeZone = ''}) async {
    final t = now ?? DateTime.now();
    final today = dayOf(t);
    final p = await ProfileRepository(db).get();
    if (p == null) return null;

    // ---- Inputs ----------------------------------------------------------
    final weightRows = await (db.select(db.weightEntries)..orderBy([(w) => OrderingTerm(expression: w.at)])).get();
    final trend = TrendEngine.compute([for (final w in weightRows) WeighIn(w.at, w.kg)]);
    var start = dayOf(p.createdAt);
    final firstLog = await (db.select(db.logEntries)..orderBy([(e) => OrderingTerm(expression: e.date)])..limit(1)).getSingleOrNull();
    if (firstLog != null && fromDateKey(firstLog.date).isBefore(start)) start = fromDateKey(firstLog.date);
    if (weightRows.isNotEmpty && dayOf(weightRows.first.at).isBefore(start)) start = dayOf(weightRows.first.at);
    final earliest = addDays(today, -180);
    if (start.isBefore(earliest)) start = earliest;

    final summaries = await logs.summaries(start, today);
    final statusRows = await db.select(db.dayStatuses).get();
    final statuses = {for (final s in statusRows) s.date: s};
    final snapRows = await (db.select(db.engineSnapshots)..orderBy([(s) => OrderingTerm(expression: s.date)])).get();
    final snaps = {for (final s in snapRows) s.date: s};
    final prevSnap = snapRows.lastWhereOrNull((s) => s.date < dateKey(today));

    final sex = p.sexEnum;
    final age = p.ageOnDay(today);
    final weightNow = trend.latest ?? p.startWeightKg;
    final bmrNow = bmrMifflin(sex: sex, weightKg: weightNow, heightCm: p.heightCm, age: age);
    final floor = TargetEngine.floorKcal(sex, bmrNow);
    final provisional = TargetEngine.compute(TargetInputs(
      sex: sex,
      goalType: p.goal,
      goalRateKgWeek: p.goalRateKgWeek,
      weightKg: p.startWeightKg,
      tdee: bmrMifflin(sex: sex, weightKg: p.startWeightKg, heightCm: p.heightCm, age: age) * p.activity.factor,
      bmr: bmrNow,
    )).kcal;
    double targetOn(int key) => snaps[key]?.targetKcal ?? prevSnap?.targetKcal ?? provisional;

    // Daily intakes and completeness (today counts only once closed).
    final intakes = <DayIntake>[];
    for (var d = start; !d.isAfter(today); d = addDays(d, 1)) {
      final k = dateKey(d);
      final s = summaries[k];
      final st = statuses[k];
      if (st?.restDay ?? false) continue;
      final closed = st?.markedComplete ?? false;
      if (d == today && !closed) continue;
      final kcal = s?.kcal ?? 0;
      intakes.add(DayIntake(
        day: d,
        kcal: kcal,
        complete: isDayComplete(closedByUser: closed, mealSlotsLogged: s?.slotCount ?? 0, kcal: kcal, targetKcal: targetOn(k)),
      ));
    }
    final intakeByKey = {for (final i in intakes) dateKey(i.day): i};

    // ---- TDEE --------------------------------------------------------------
    final tdeeHistory = TdeeEngine.run(
      start: start,
      today: today,
      sex: sex,
      heightCm: p.heightCm,
      birthDate: p.birthDate,
      activity: p.activity,
      intakes: intakes,
      trend: trend,
      fallbackWeightKg: p.startWeightKg,
    );
    final tdee = tdeeHistory.last;

    // ---- Health covariates ---------------------------------------------------
    final healthRows = await (db.select(db.healthDaily)..where((h) => h.date.isBiggerOrEqualValue(dateKey(addDays(today, -60))))).get();
    Map<int, double> metric(HealthMetric m) => {for (final r in healthRows.where((r) => r.metric == m.key)) r.date: r.value};
    final sleep = metric(HealthMetric.sleepMin);
    final rhr = metric(HealthMetric.restingHr);
    final bodyFat = metric(HealthMetric.bodyFatPct);
    final lean = metric(HealthMetric.leanMassKg);
    final active = metric(HealthMetric.activeKcal);
    final hourly = await (db.select(db.stepsHourly)..where((h) => h.date.isBiggerOrEqualValue(dateKey(addDays(today, -56))))).get();
    final dailySteps = <int, int>{};
    for (final h in hourly) {
      dailySteps[h.date] = (dailySteps[h.date] ?? 0) + h.steps;
    }
    final last28 = [for (var i = 1; i <= 28; i++) dailySteps[dateKey(addDays(today, -i))] ?? 0];
    final stepsChange = HealthRules.stepsChangePct(dailySteps, today);
    final shortSleep = (sleep[dateKey(today)] ?? 999) < 360;
    double? avgOf(Map<int, double> m, int fromDay, int toDay) {
      final xs = [for (var i = fromDay; i < toDay; i++) m[dateKey(addDays(today, -i))]].whereType<double>().toList();
      return xs.isEmpty ? null : mean(xs);
    }

    final rhr7 = avgOf(rhr, 0, 7);
    final rhr28 = avgOf(rhr, 7, 35);
    final elevatedRhr = rhr7 != null && rhr28 != null && rhr7 - rhr28 >= 5;
    final bfValues = bodyFat.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    final latestBf = bfValues.isEmpty ? null : bfValues.last.value;
    // Lean mass from before the newest weigh-in describes an older body: the
    // body fat % carries over to the new weight, kilos don't.
    final newestLean = lean.isEmpty ? null : (lean.entries.toList()..sort((a, b) => a.key.compareTo(b.key))).last;
    final leanIsOld = newestLean != null && weightRows.isNotEmpty && newestLean.key < dateKey(weightRows.last.at);
    final latestLean = leanIsOld && latestBf != null ? null : newestLean?.value;
    final bf28 = bfValues.where((e) => e.key >= dateKey(addDays(today, -28))).toList();
    final recomp = HealthRules.isRecomp(
      weightSlope28: trend.rate(28, today)?.kgPerWeek,
      bodyFatStart: bf28.isEmpty ? null : bf28.first.value,
      bodyFatEnd: bf28.isEmpty ? null : bf28.last.value,
    );
    final workoutsToday = await (db.select(db.workouts)
          ..where((w) => w.start.isBiggerOrEqualValue(today) & w.start.isSmallerThanValue(addDays(today, 1))))
        .get();
    final heavyTraining = workoutsToday.any((w) => w.end.difference(w.start).inMinutes >= 45 || (w.kcal ?? 0) >= 300);

    // ---- Targets ----------------------------------------------------------
    final computed = TargetEngine.compute(TargetInputs(
      sex: sex,
      goalType: p.goal,
      goalRateKgWeek: p.goalRateKgWeek,
      weightKg: weightNow,
      tdee: tdee.tdee,
      bmr: tdee.bmr,
      goalWeightKg: p.goalWeightKg,
      proteinGPerKg: p.proteinGPerKg,
      bodyFatPct: latestBf,
      leanMassKg: latestLean,
      heightCm: p.heightCm,
    ));

    // ---- Drift -------------------------------------------------------------
    var complete14 = 0;
    var inBand = 0;
    var over = 0;
    var under = 0;
    for (var i = 1; i <= 14; i++) {
      final k = dateKey(addDays(today, -i));
      final it = intakeByKey[k];
      if (it == null || !it.complete) continue;
      complete14++;
      final b = TargetEngine.band(targetOn(k), p.goal);
      if (it.kcal < b.lo) {
        under++;
      } else if (it.kcal > b.hi) {
        over++;
      } else {
        inBand++;
      }
    }
    final drift = DriftDetector.detect(DriftInputs(
      goalType: p.goal,
      goalRateKgWeek: p.signedGoalRate,
      weighIns14: trend.weighInsInLast(14, today),
      completeDays14: complete14,
      slope14: trend.rate(14, today)?.kgPerWeek,
      slope28: trend.rate(28, today)?.kgPerWeek,
      slope10: trend.rate(10, today)?.kgPerWeek,
      inBandFraction14: complete14 == 0 ? 0 : inBand / complete14,
      overFraction14: complete14 == 0 ? 0 : over / complete14,
      underFraction14: complete14 == 0 ? 0 : under / complete14,
    ));

    // Weekly persistence counters from previous check-ins.
    final checkIns = snapRows.where((s) => s.checkInDate == s.date).toList();
    var weeksInState = 0;
    for (final s in checkIns.reversed) {
      if (s.driftState != drift.state.name) break;
      weeksInState++;
    }
    var weeksInDeficit = 0;
    for (final s in checkIns.reversed) {
      if (s.targetKcal >= s.tdeeEstimate - 100) break;
      weeksInDeficit++;
    }
    final prevExtras = prevSnap == null ? <String, dynamic>{} : jsonDecode(prevSnap.extrasJson) as Map<String, dynamic>;
    var stepBoost = (prevExtras['step_boost'] as num?)?.toInt() ?? 0;
    var kcalAdjust = (prevExtras['kcal_adjust'] as num?)?.toDouble() ?? 0;

    var underFueled7 = 0;
    for (var i = 1; i <= 7; i++) {
      final it = intakeByKey[dateKey(addDays(today, -i))];
      if (it != null && it.complete && it.kcal < floor) underFueled7++;
    }

    final advice = AdvicePolicy.build(AdviceContext(
      goalType: p.goal,
      drift: drift,
      weeksInState: weeksInState,
      stepGoalAlreadyRaised: stepBoost > 0,
      weeksInDeficit: p.goal == GoalType.lose ? weeksInDeficit : 0,
      atFloor: computed.kcal + kcalAdjust <= computed.floorKcal + 1,
      shortSleepLastNight: shortSleep,
      stepsDropPct: stepsChange,
      elevatedRestingHr: elevatedRhr,
      underFueledDays7: underFueled7,
      recomp: recomp,
      heavyTrainingToday: heavyTraining,
    ));

    // ---- Weekly application ------------------------------------------------
    final weekly = TargetEngine.applyWeekly(
      appliedKcal: prevSnap?.targetKcal,
      lastCheckIn: prevSnap?.checkInDate == null ? null : fromDateKey(prevSnap!.checkInDate!),
      computedKcal: computed.kcal,
      today: today,
      checkInWeekday: p.checkInWeekday,
    );
    final isCheckInToday = weekly.checkInOn != null && sameDay(weekly.checkInOn!, today) && snaps[dateKey(today)]?.checkInDate != dateKey(today);
    final existingToday = snaps[dateKey(today)];
    final todayExtras = existingToday == null ? null : jsonDecode(existingToday.extrasJson) as Map<String, dynamic>;
    if (todayExtras != null) {
      // Already computed today: keep today's decisions stable.
      stepBoost = (todayExtras['step_boost'] as num?)?.toInt() ?? stepBoost;
      kcalAdjust = (todayExtras['kcal_adjust'] as num?)?.toDouble() ?? kcalAdjust;
    } else if (isCheckInToday || prevSnap == null) {
      for (final a in advice) {
        if (a.type == AdviceType.raiseSteps) stepBoost = math.max(stepBoost, a.stepGoalDelta);
        if (a.type == AdviceType.lowerCalories || a.type == AdviceType.raiseCalories) {
          kcalAdjust = (kcalAdjust + a.kcalDelta).clamp(-300, 300);
          break;
        }
      }
      if (drift.state == DriftState.onTrack && weeksInState >= 3) kcalAdjust = kcalAdjust * 0.5;
    }
    final appliedBase = existingToday?.targetKcal ?? (weekly.changed || prevSnap == null ? computed.kcal + kcalAdjust : weekly.kcal);
    final appliedKcal = math.max(computed.floorKcal, appliedBase).roundToDouble();
    final targets = TargetEngine.withKcal(computed, appliedKcal);
    final checkInDate = existingToday?.checkInDate ?? (weekly.changed || isCheckInToday || prevSnap == null ? dateKey(today) : prevSnap.checkInDate);

    var stepGoal = HealthRules.stepGoalBase(last28) + stepBoost;
    if (shortSleep) stepGoal = math.max(3000, stepGoal - 1500);
    final activityAdj = p.activityAdjustedTarget && active.isNotEmpty
        ? HealthRules.activityAdjustment(activeKcalToday: active[dateKey(today)] ?? 0, activeKcalAvg28: avgOf(active, 1, 29) ?? 0)
        : 0.0;

    final goalRate = p.signedGoalRate;
    final slope14 = trend.rate(14, today)?.kgPerWeek;
    final trendProgress = goalRate == 0 || slope14 == null ? null : slope14 / goalRate;
    final tdee28 = tdeeHistory.length > 28 ? tdeeHistory[tdeeHistory.length - 29].tdee : tdeeHistory.first.tdee;
    final steps28Avg = mean([for (var i = 1; i <= 28; i++) dailySteps[dateKey(addDays(today, -i))] ?? 0]);
    final steps56Avg = mean([for (var i = 29; i <= 56; i++) dailySteps[dateKey(addDays(today, -i))] ?? 0]);
    final tdeeExplanation = HealthRules.explainTdeeChange(
      tdeeDelta: tdee.tdee - tdee28,
      stepsDelta: dailySteps.isEmpty ? null : steps28Avg - steps56Avg,
    );

    await db.into(db.engineSnapshots).insertOnConflictUpdate(EngineSnapshotsCompanion.insert(
          date: Value(dateKey(today)),
          trendKg: Value(trend.latest),
          tdeeEstimate: tdee.tdee,
          tdeeConfidence: tdee.confidence.name,
          tdeeReason: tdee.reason,
          bmr: tdee.bmr,
          targetKcal: targets.kcal,
          proteinG: targets.proteinG,
          fatG: targets.fatG,
          carbsG: targets.carbsG,
          fiberG: targets.fiberG,
          floorKcal: targets.floorKcal,
          driftState: drift.state.name,
          driftReason: drift.reason,
          stepGoal: stepGoal,
          checkInDate: Value(checkInDate),
          extrasJson: Value(jsonEncode({
            'step_boost': stepBoost,
            'kcal_adjust': kcalAdjust,
            'trend_progress': trendProgress,
            'notes': targets.notes,
          })),
        ));

    // ---- Score days -----------------------------------------------------------
    final weighDays = {for (final w in weightRows) dateKey(w.at)};
    final questRows = await (db.select(db.quests)..where((q) => q.date.isBiggerOrEqualValue(dateKey(start)))).get();
    final questsByDay = <int, List<QuestRow>>{};
    for (final q in questRows) {
      questsByDay.putIfAbsent(q.date, () => []).add(q);
    }
    final dayResults = <int, DayScore>{};
    final dayFacts = <int, Map<String, Object?>>{};
    // The first match is the day after joining, or the day of the first own
    // meal if that comes later: a day before it was never played.
    final firstOwn = await (db.select(db.logEntries)
          ..where((e) => e.external.equals(false))
          ..orderBy([(e) => OrderingTerm(expression: e.date)])
          ..limit(1))
        .getSingleOrNull();
    final joined = dayOf(p.createdAt);
    final firstMeal = firstOwn == null ? today : fromDateKey(firstOwn.date);
    final begins = firstMeal.isAfter(joined) ? firstMeal : joined;
    var pausedUntilOk = false;
    final recentUnder = <bool>[];
    for (var d = start; !d.isAfter(today); d = addDays(d, 1)) {
      final k = dateKey(d);
      final s = summaries[k];
      final st = statuses[k];
      final closed = st?.markedComplete ?? false;
      if (d == today && !closed) continue;
      // Before the first match only days the user really logged count; weigh-ins imported from Health reach back months
      // and must not turn into a wall of losses.
      final ownLogs = s?.entries.any((e) => !e.external) ?? false;
      final played = closed || (st?.restDay ?? false) || (d == joined ? (intakeByKey[k]?.complete ?? false) : ownLogs);
      if (!d.isAfter(begins) && !played) {
        if (st?.matchResult != null) {
          await (db.update(db.dayStatuses)..where((x) => x.date.equals(k)))
              .write(const DayStatusesCompanion(matchResult: Value(null), score: Value(null), scoreJson: Value(null)));
        }
        continue;
      }
      final dayTarget = targetOn(k);
      final dayTargets = NutrientTargets.build(dri: dri, sex: sex, age: p.ageOnDay(d), kcal: dayTarget);
      final totals = s?.totals ?? NutrientTotals.empty;
      final ns = NutrientScorer.score(totals, dayTargets);
      final it = intakeByKey[k];
      final quests = questsByDay[k] ?? const [];
      final walks = quests.where((q) => q.type == QuestType.walk.name).toList();
      final snapD = snaps[k];
      final dayProtein = snapD?.proteinG ?? targets.proteinG;
      final dayFloor = snapD?.floorKcal ?? floor;
      final score = DayScoring.score(DayScoreInput(
        goalType: p.goal,
        kcal: s?.kcal ?? 0,
        kcalTarget: dayTarget,
        floorKcal: dayFloor,
        proteinG: s?.protein ?? 0,
        proteinTargetG: dayProtein,
        nutrientScore: ns.score,
        mealSlotsLogged: s?.slotCount ?? 0,
        complete: it?.complete ?? false,
        weighedIn: weighDays.contains(k),
        steps: dailySteps[k],
        stepGoal: snapD?.stepGoal ?? stepGoal,
        walkQuestsDone: walks.where((q) => q.status == QuestStatus.done.name).length,
        walkQuestsTotal: walks.length,
        restDay: st?.restDay ?? false,
        winsPaused: pausedUntilOk,
      ));
      dayResults[k] = score;
      // Guardrail: ≥ 3 of the last 7 complete days under the floor pauses
      // calorie-based wins until intake is back at or above the floor.
      if (it != null && it.complete) {
        final underDay = it.kcal < dayFloor;
        recentUnder.add(underDay);
        if (recentUnder.length > 7) recentUnder.removeAt(0);
        if (recentUnder.where((x) => x).length >= 3) pausedUntilOk = true;
        if (!underDay && pausedUntilOk && recentUnder.reversed.take(2).every((x) => !x)) pausedUntilOk = false;
      }
      final codexHits = [
        for (final n in NutrientCatalog.codex)
          if ((dayTargets[n.key]?.value ?? 0) > 0 && totals.get(n.key) >= dayTargets[n.key]!.value) n.key,
      ];
      dayFacts[k] = {
        ...score.toJson(),
        'codex': codexHits,
        'protein_hit': (s?.protein ?? 0) >= 0.9 * dayProtein,
        'fiber_hit': totals.get(NutrientKeys.fiber) >= (dayTargets[NutrientKeys.fiber]?.value ?? 999),
        'nutrient_score': ns.score,
        'completeness': ns.completeness,
        'kcal': s?.kcal ?? 0,
        'target': dayTarget,
        'slots': s?.slotCount ?? 0,
      };
      await db.into(db.dayStatuses).insert(
            DayStatusesCompanion.insert(
              date: Value(k),
              matchResult: Value(score.result.name),
              score: Value(score.score),
              scoreJson: Value(jsonEncode(dayFacts[k])),
              completenessScore: Value(ns.completeness),
            ),
            onConflict: DoUpdate((old) => DayStatusesCompanion(
                  matchResult: Value(score.result.name),
                  score: Value(score.score),
                  scoreJson: Value(jsonEncode(dayFacts[k])),
                  completenessScore: Value(ns.completeness),
                )),
          );
    }

    // ---- Today -----------------------------------------------------------------
    final summary = summaries[dateKey(today)] ?? await logs.summary(today);
    final nutrientTargets = NutrientTargets.build(dri: dri, sex: sex, age: age, kcal: targets.kcal);
    final nutrientScore = NutrientScorer.score(summary.totals, nutrientTargets);
    final projection = DayScoring.project(
      goalType: p.goal,
      kcal: summary.kcal,
      kcalTarget: targets.kcal + activityAdj,
      proteinG: summary.protein,
      proteinTargetG: targets.proteinG,
    );

    // Quests for today.
    final stepsToday = dailySteps[dateKey(today)];
    final mealLogs = await logs.between(addDays(today, -21), today);
    final healthAvailable = p.healthEnabled && hourly.isNotEmpty;
    var todaysQuests = await (db.select(db.quests)..where((q) => q.date.equals(dateKey(today)))).get();
    if (todaysQuests.isEmpty) {
      final walksN = advice.fold<int>(AdvicePolicy.walksFor(drift.state), (a, x) => math.max(a, x.walksPerDay));
      final plans = WalkPlanner.plan(WalkPlannerInput(
        today: today,
        now: t,
        hourly: [for (final h in hourly) if (h.date >= dateKey(addDays(today, -28)) && h.date < dateKey(today)) HourlySteps(fromDateKey(h.date), h.hour, h.steps)],
        meals: [for (final e in mealLogs) if (!e.external) MealTimeLog(e.mealSlot, e.eatenAt, e.kcal)],
        wakeMinute: p.wakeMinute,
        sleepMinute: p.sleepMinute,
        quietStart: p.quietStart,
        quietEnd: p.quietEnd,
        drift: drift.state,
        stepGoal: stepGoal,
        stepsSoFarToday: stepsToday ?? 0,
        walksOverride: walksN,
      ));
      final weekendBad = _weakWeekends(summaries, targetOn, p.goal, today);
      var lowFiber = 0;
      var lowProtein = 0;
      for (var i = 1; i <= 7; i++) {
        final f = dayFacts[dateKey(addDays(today, -i))];
        if (f == null) continue;
        if (f['fiber_hit'] != true) lowFiber++;
        if (f['protein_hit'] != true) lowProtein++;
      }
      final specs = QuestGenerator.generate(QuestContext(
        day: today,
        drift: drift.state,
        walks: plans,
        weakWeekends: weekendBad,
        lowFiberDays7: lowFiber,
        lowProteinDays7: lowProtein,
        weighedInToday: weighDays.contains(dateKey(today)),
        healthAvailable: healthAvailable,
        minWalkSteps: p.minWalkSteps,
      ));
      await db.batch((b) => b.insertAll(db.quests, [
            for (final s in specs)
              QuestsCompanion.insert(
                id: _uuid.v4(),
                date: dateKey(today),
                type: s.type.name,
                title: s.title,
                description: s.description,
                paramsJson: Value(jsonEncode(s.params)),
                windowStart: Value(s.windowStart),
                windowEnd: Value(s.windowEnd),
                status: QuestStatus.active.name,
                xp: s.xp,
                verification: s.verification.name,
                comeback: Value(s.comeback),
              ),
          ]));
      todaysQuests = await (db.select(db.quests)..where((q) => q.date.equals(dateKey(today)))).get();
    }

    // Verify active quests (today and any left over from earlier days).
    final intervals = await (db.select(db.stepIntervals)..where((s) => s.start.isBiggerOrEqualValue(addDays(today, -2)))).get();
    final samples = [for (final s in intervals) StepSample(s.start, s.end, s.steps)];
    // Never judge quests dated after the day being refreshed (e.g. a replay of
    // past days while today's quests already exist).
    final activeQuests = await (db.select(db.quests)
          ..where((q) => q.status.equals(QuestStatus.active.name) & q.date.isSmallerOrEqualValue(dateKey(today))))
        .get();
    for (final q in activeQuests) {
      final d = fromDateKey(q.date);
      final sum = summaries[q.date] ?? await logs.summary(d);
      final st = await (db.select(db.dayStatuses)..where((x) => x.date.equals(q.date))).getSingleOrNull();
      final bandT = TargetEngine.band(targetOn(q.date), p.goal);
      var streak = 0;
      for (var i = 0; i < 7; i++) {
        final k = dateKey(addDays(d, -i));
        final kc = summaries[k]?.kcal ?? 0;
        final b = TargetEngine.band(targetOn(k), p.goal);
        if (kc >= b.lo && kc <= b.hi) {
          streak++;
        } else {
          break;
        }
      }
      final cutoff = atMinute(d, 21 * 60);
      final slotsBy21 = sum.entries.where((e) => !e.eatenAt.isAfter(cutoff) && !e.loggedAt.isAfter(cutoff) && e.mealSlot != MealSlot.snack).map((e) => e.mealSlot).toSet().length;
      final spec = _spec(q);
      final status = QuestVerifier.evaluate(
        spec,
        QuestFacts(
          now: sameDay(d, today) ? t : atMinute(addDays(d, 1), 0),
          proteinG: sum.protein,
          proteinTargetG: snaps[q.date]?.proteinG ?? targets.proteinG,
          fiberG: sum.totals.get(NutrientKeys.fiber),
          fiberTargetG: snaps[q.date]?.fiberG ?? targets.fiberG,
          inBand: sum.kcal >= bandT.lo && sum.kcal <= bandT.hi,
          inBandStreak: streak,
          mainSlotsLoggedBy21: slotsBy21,
          logDelaysMinutes: [for (final e in sum.entries) if (!e.external) e.loggedAt.difference(e.eatenAt).inMinutes],
          weighedIn: weighDays.contains(q.date),
          closed: st?.markedComplete ?? false,
          stepSamples: samples,
          manualDone: q.manualDone,
        ),
      );
      if (status != QuestStatus.active) {
        await (db.update(db.quests)..where((x) => x.id.equals(q.id))).write(QuestsCompanion(
              status: Value(status.name),
              completedAt: Value(status == QuestStatus.done ? t : null),
            ));
      }
    }
    todaysQuests = await (db.select(db.quests)..where((q) => q.date.equals(dateKey(today)))).get();

    // Gap fixer (evenings, or weak 7-day averages).
    final weekRatio = <String, double>{};
    for (final n in NutrientCatalog.codex) {
      final target = nutrientTargets[n.key]?.value ?? 0;
      if (target <= 0) continue;
      final xs = [
        for (var i = 1; i <= 7; i++)
          if (summaries[dateKey(addDays(today, -i))] != null) summaries[dateKey(addDays(today, -i))]!.totals.get(n.key) / target,
      ];
      if (xs.length >= 4) weekRatio[n.key] = mean(xs);
    }
    final evening = t.hour >= 17;
    final gaps = GapFixer.find(
      intake: summary.totals.totals,
      targets: {for (final e in nutrientTargets.entries) e.key: e.value.value},
      foods: await gapFoods(today),
      threshold: evening ? 0.6 : 0.0,
      weekAverageRatio: weekRatio,
    );

    // ---- Game ------------------------------------------------------------------
    final game = await _replayGame(statuses: await db.select(db.dayStatuses).get(), snaps: snaps, weighDays: weighDays, today: today);

    final healthInputs = <HealthInput>[
      if (dailySteps.isNotEmpty) HealthInput('Steps', '28-day median ${median(last28).round()}', Phone.health),
      if (weightRows.any((w) => w.source == 'health')) HealthInput('Body mass', '${weightRows.where((w) => w.source == 'health').length} readings', Phone.health),
      if (latestBf != null) HealthInput('Body fat', '${latestBf.toStringAsFixed(1)}%${latestLean != null ? ' · lean ${latestLean.toStringAsFixed(1)} kg' : ''}', Phone.health),
      if (sleep.isNotEmpty) HealthInput('Sleep', '7-day avg ${((avgOf(sleep, 0, 7) ?? 0) / 60).toStringAsFixed(1)} h', Phone.health),
      if (rhr7 != null) HealthInput('Resting HR', '7-day avg ${rhr7.round()} bpm${elevatedRhr ? ' (elevated)' : ''}', Phone.health),
      if (active.isNotEmpty) HealthInput('Active energy', '28-day avg ${(avgOf(active, 1, 29) ?? 0).round()} kcal', Phone.health),
      if (stepsChange != null) HealthInput('Activity trend', '${stepsChange >= 0 ? '+' : ''}${stepsChange.round()}% steps vs prior 2 weeks', Phone.health),
    ];

    final drinks = await WaterRepository(db).forDay(today);
    final season = Hydration.seasonOn(today, southern: Hydration.isSouthern(timeZone));
    final recommendedWater = Hydration.targetMl(weightKg: weightNow, season: season);
    final water = WaterDay(
      recommendedMl: recommendedWater,
      targetMl: p.waterTargetMl ?? recommendedWater,
      glassMl: p.waterGlassMl,
      season: season,
      loggedMl: drinks.fold(0, (a, w) => a + w.ml),
      externalMl: (metric(HealthMetric.waterMl)[dateKey(today)] ?? 0).round(),
      lastAt: drinks.lastOrNull?.at,
      count: drinks.length,
    );

    final st = await (db.select(db.dayStatuses)..where((x) => x.date.equals(dateKey(today)))).getSingleOrNull();
    return Dashboard(
      latestWeighIn: weightRows.lastOrNull,
      water: water,
      supplements: await SupplementRepository(db).all(),
      profile: p,
      today: today,
      now: t,
      targets: targets,
      nutrientTargets: nutrientTargets,
      summary: summary,
      nutrientScore: nutrientScore,
      projection: projection,
      status: st,
      quests: [for (final q in todaysQuests) QuestView(q, _spec(q))],
      advice: advice,
      gaps: gaps,
      trend: trend,
      tdee: tdee,
      tdeeHistory: tdeeHistory,
      drift: drift,
      stepGoal: stepGoal,
      stepsToday: stepsToday,
      workoutsToday: workoutsToday,
      weighedInToday: weighDays.contains(dateKey(today)),
      nextCheckInDays: TargetEngine.daysUntilCheckIn(addDays(today, 1), p.checkInWeekday) + 1,
      winsPaused: pausedUntilOk,
      underFuelNote: underFueled7 >= 3
? 'You were under your minimum of ${Fmt.number(floor)} kcal on $underFueled7 of the last 7 days. Wins wait until you’re back above it.'
          : null,
      healthInputs: healthInputs,
      game: game,
      snapshots: await (db.select(db.engineSnapshots)..orderBy([(s) => OrderingTerm(expression: s.date)])).get(),
      tdeeExplanation: tdeeExplanation,
      activityAdjustment: activityAdj,
      weighIns14: trend.weighInsInLast(14, today),
      completeDays14: complete14,
      purchases: await db.select(db.purchases).get(),
      results: {
        for (final s in await db.select(db.dayStatuses).get())
          if (s.matchResult != null && (s.date != dateKey(today) || s.markedComplete)) s.date: MatchResult.values.byName(s.matchResult!),
      },
      usual: await _usual(t, summary),
    );
  }

  Future<({MealSlot slot, UsualMeal meal})?> _usual(DateTime now, DaySummary summary) async {
    final slot = MealSlot.fromTime(now);
    if (slot == MealSlot.snack || summary.slots.contains(slot)) return null;
    final meal = await logs.usualMeal(slot, dayOf(now));
    return meal == null ? null : (slot: slot, meal: meal);
  }

  /// Verified foods to suggest from, the ones the user already eats marked.
  Future<List<GapFood>> gapFoods(DateTime today) async {
    final familiar = (await foods.foodUseCounts(today: today)).keys.toSet();
    final verified = await foods.verifiedFoods();
    final groups = await _foodGroups();
    return [for (final f in verified) GapFood(id: f.id, name: f.name, per100: f.per100, group: groups[f.id], familiar: familiar.contains(f.id))];
  }

  Future<Map<int, String?>> _foodGroups() async {
    final rows = await (db.selectOnly(db.foods)..addColumns([db.foods.id, db.foods.foodGroup])).get();
    return {for (final r in rows) r.read(db.foods.id)!: r.read(db.foods.foodGroup)};
  }

  bool _weakWeekends(Map<int, DaySummary> summaries, double Function(int) targetOn, GoalType goal, DateTime today) {
    var weOver = 0;
    var weN = 0;
    var wdOver = 0;
    var wdN = 0;
    for (var i = 1; i <= 28; i++) {
      final d = addDays(today, -i);
      final s = summaries[dateKey(d)];
      if (s == null) continue;
      final b = TargetEngine.band(targetOn(dateKey(d)), goal);
      final off = goal == GoalType.gain ? s.kcal < b.lo : s.kcal > b.hi;
      if (d.weekday >= DateTime.saturday) {
        weN++;
        if (off) weOver++;
      } else {
        wdN++;
        if (off) wdOver++;
      }
    }
    if (weN < 2 || wdN < 4) return false;
    return weOver / weN >= 0.5 && weOver / weN > wdOver / wdN + 0.2;
  }

  static QuestSpec _spec(QuestRow q) => QuestSpec(
        type: QuestType.values.byName(q.type),
        title: q.title,
        description: q.description,
        xp: q.xp,
        verification: QuestVerification.values.byName(q.verification),
        windowStart: q.windowStart,
        windowEnd: q.windowEnd,
        params: jsonDecode(q.paramsJson) as Map<String, dynamic>,
        comeback: q.comeback,
      );

  Future<GameState> _replayGame({
    required List<DayStatus> statuses,
    required Map<int, EngineSnapshot> snaps,
    required Set<int> weighDays,
    required DateTime today,
  }) async {
    final quests = await (db.select(db.quests)..where((q) => q.status.equals(QuestStatus.done.name))).get();
    final questsByDay = <int, List<QuestRow>>{};
    for (final q in quests) {
      questsByDay.putIfAbsent(q.date, () => []).add(q);
    }
    final days = <GameDay>[];
    final keys = {...statuses.map((s) => s.date), ...weighDays, ...questsByDay.keys}.toList()..sort();
    final statusBy = {for (final s in statuses) s.date: s};
    for (final k in keys) {
      final st = statusBy[k];
      final facts = st?.scoreJson == null ? const <String, dynamic>{} : jsonDecode(st!.scoreJson!) as Map<String, dynamic>;
      final snap = snaps[k];
      final extras = snap == null ? const <String, dynamic>{} : jsonDecode(snap.extrasJson) as Map<String, dynamic>;
      final q = questsByDay[k] ?? const [];
      final isToday = k == dateKey(today);
      final result = st?.matchResult == null || (isToday && !(st?.markedComplete ?? false)) ? null : MatchResult.values.byName(st!.matchResult!);
      days.add(GameDay(
        day: fromDateKey(k),
        result: result,
        complete: (facts['result'] != null && facts['result'] != MatchResult.loss.name) || (st?.markedComplete ?? false),
        closedByUser: st?.markedComplete ?? false,
        weighedIn: weighDays.contains(k),
        questXp: [for (final x in q) x.xp],
        walkQuestsDone: q.where((x) => x.type == QuestType.walk.name).length,
        codexHits: ((facts['codex'] as List<dynamic>?) ?? const []).cast<String>().toSet(),
        drift: snap == null ? null : DriftState.values.byName(snap.driftState),
        trendProgress: (extras['trend_progress'] as num?)?.toDouble(),
        proteinHit: facts['protein_hit'] == true,
        fiberHit: facts['fiber_hit'] == true,
        coins: Shop.forDay(
          complete: result != null && ((facts['result'] != MatchResult.loss.name) || (st?.markedComplete ?? false)),
          mealSlots: (facts['slots'] as num?)?.toInt() ?? 0,
          questsDone: [for (final x in q) QuestType.values.byName(x.type)],
        ),
      ));
    }
    final counts = GameCounts(
      captures: await _count(db.captureBatches, db.captureBatches.id, where: db.captureBatches.result.equals('saved')),
      logEntries: await logs.countAll(),
      recipes: await _count(db.recipes, db.recipes.id),
      customFoods: await _count(db.foods, db.foods.id, where: db.foods.source.equals('custom')),
      templates: await _count(db.mealTemplates, db.mealTemplates.id),
    );
    final s = GameEngine.replay(days, counts, NutrientCatalog.codex.map((n) => n.key));

    await db.transaction(() async {
      await db.delete(db.xpEvents).go();
      await db.batch((b) => b.insertAll(db.xpEvents, [
            for (final e in s.xpEvents) XpEventsCompanion.insert(date: dateKey(e.day), amount: e.amount, reason: e.reason),
          ]));
      final prevRank = await (db.select(db.rankStates)..where((r) => r.id.equals(1))).getSingleOrNull();
      await db.into(db.rankStates).insertOnConflictUpdate(RankStatesCompanion.insert(
            points: s.rankPoints,
            xp: s.xp,
            level: s.level,
            bossJson: Value(s.bosses.isEmpty
                ? null
                : jsonEncode({
                    'hp': s.bosses.last.hp,
                    'started': s.bosses.last.startedOn.toIso8601String(),
                    'defeated': s.bosses.last.defeatedOn?.toIso8601String(),
                  })),
            codexJson: Value(jsonEncode(s.codexDays)),
            recordsJson: Value(jsonEncode({
              for (final e in s.weekRecords.entries) 'w${e.key}': [e.value.w, e.value.d, e.value.l],
            })),
            lastSeenDivision: Value(prevRank?.lastSeenDivision ?? s.rank.divisionIndex),
            updatedAt: DateTime.now(),
          ));
      await db.into(db.streakStates).insertOnConflictUpdate(StreakStatesCompanion.insert(
            loggingStreak: s.loggingStreak,
            bestLoggingStreak: s.bestLoggingStreak,
            winStreak: s.winStreak,
            bestWinStreak: s.bestWinStreak,
            shields: s.shields,
            shieldsUsed: s.shieldsUsed,
          ));
      for (final e in s.unlocked.entries) {
        await db.into(db.achievements).insert(
              AchievementsCompanion.insert(id: e.key, unlockedAt: e.value),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
    return s;
  }

  Future<int> _count(TableInfo<Table, Object?> table, Expression<int> idCol, {Expression<bool>? where}) async {
    final c = idCol.count();
    final q = db.selectOnly(table)..addColumns([c]);
    if (where != null) q.where(where);
    return (await q.getSingle()).read(c) ?? 0;
  }

  /// Weekly review for the 7 days ending on [end] (inclusive).
  Future<WeeklyReview> weeklyReview(Dashboard dash, {DateTime? end}) async {
    final to = dayOf(end ?? addDays(dash.today, -1));
    final from = addDays(to, -6);
    final summaries = await logs.summaries(from, to);
    final statuses = await (db.select(db.dayStatuses)..where((s) => s.date.isBetweenValues(dateKey(from), dateKey(to)))).get();
    final snaps = {for (final s in dash.snapshots) s.date: s};
    final record = Record();
    for (final s in statuses) {
      if (s.matchResult != null) record.add(MatchResult.values.byName(s.matchResult!));
    }
    final trendStart = dash.trend.trendOn(addDays(from, -1));
    final trendEnd = dash.trend.trendOn(to);
    final kcals = [for (final s in summaries.values) s.kcal];
    final targetsList = [for (var d = from; !d.isAfter(to); d = addDays(d, 1)) snaps[dateKey(d)]?.targetKcal ?? dash.targets.kcal];
    final low = <String, int>{};
    for (final s in summaries.values) {
      for (final n in NutrientCatalog.codex) {
        final t = dash.nutrientTargets[n.key]?.value ?? 0;
        if (t > 0 && s.totals.get(n.key) / t < 0.7) low[n.key] = (low[n.key] ?? 0) + 1;
      }
    }
    final lowList = low.entries.map((e) => (e.key, e.value)).toList()..sort((a, b) => b.$2.compareTo(a.$2));
    final weekday = [for (final s in summaries.values) if (s.day.weekday < 6) s.kcal];
    final weekend = [for (final s in summaries.values) if (s.day.weekday >= 6) s.kcal];
    final sleepRows = await (db.select(db.healthDaily)
          ..where((h) => h.metric.equals(HealthMetric.sleepMin.key) & h.date.isBetweenValues(dateKey(from), dateKey(to))))
        .get();
    final notes = <String>[];
    final avgSleep = sleepRows.isEmpty ? null : mean(sleepRows.map((r) => r.value));
    if (avgSleep != null && avgSleep < 390) {
      notes.add('Average sleep was ${(avgSleep / 60).toStringAsFixed(1)} h. Short sleep raises appetite and water retention, which can mask fat loss.');
    }
    if (weekday.isNotEmpty && weekend.isNotEmpty && mean(weekend) - mean(weekday) > 300) {
      notes.add('Weekends averaged ${(mean(weekend) - mean(weekday)).round()} kcal more than weekdays.');
    }
    final adviceDiet = dash.advice.where((a) => a.type == AdviceType.dietBreak);
    if (adviceDiet.isNotEmpty) notes.add(adviceDiet.first.why);
    final rhrRows = dash.healthInputs.where((h) => h.label == 'Resting HR' && h.value.contains('elevated'));
    if (rhrRows.isNotEmpty) notes.add('Resting heart rate is elevated, a sign to rest more. Consider a diet break sooner.');
    return WeeklyReview(
      from: from,
      to: to,
      verdict: WeeklyVerdicts.verdict(goal: dash.profile.goal, trendStart: trendStart, trendEnd: trendEnd),
      trendStart: trendStart,
      trendEnd: trendEnd,
      avgIntake: kcals.isEmpty ? 0 : mean(kcals),
      avgTarget: mean(targetsList),
      tdeeStart: snaps[dateKey(from)]?.tdeeEstimate,
      tdeeEnd: snaps[dateKey(to)]?.tdeeEstimate ?? dash.tdee.tdee,
      topSources: await logs.topSources(from, to),
      lowNutrients: lowList.take(5).toList(),
      record: record,
      nextTarget: dash.targets.kcal,
      nextStepGoal: dash.stepGoal,
      weekdayAvg: weekday.isEmpty ? null : mean(weekday),
      weekendAvg: weekend.isEmpty ? null : mean(weekend),
      avgSleepMin: avgSleep,
      notes: notes,
    );
  }
}

extension<T> on List<T> {
  T? lastWhereOrNull(bool Function(T) f) {
    for (var i = length - 1; i >= 0; i--) {
      if (f(this[i])) return this[i];
    }
    return null;
  }
}

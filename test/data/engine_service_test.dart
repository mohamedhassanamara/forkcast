import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/seed/demo_seeder.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/data/services/notification_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';
import 'package:forkcast/domain/engine/reminder_planner.dart';
import 'package:forkcast/domain/engine/tdee.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FoodRepository foods;
  late EngineService engine;
  final now = DateTime(2026, 12, 10, 19, 30);

  setUpAll(() async {
    (db, foods) = await seededDb();
    await saveProfile(db, weight: 92.4, health: true, createdAt: DateTime(2026, 10));
    engine = EngineService(db: db, foods: foods, logs: LogRepository(db), dri: driTable());
    final sw = Stopwatch()..start();
    await DemoSeeder(db: db, foods: foods, engine: engine).run(now: now);
    // ignore: avoid_print
    print('Demo seed took ${sw.elapsedMilliseconds} ms');
  });
  tearDownAll(() => db.close());

  test('demo history: 60 days of logs, weigh-ins, steps and closed days', () async {
    expect(await LogRepository(db).countAll(), greaterThan(60 * 8));
    expect((await db.select(db.weightEntries).get()).length, greaterThan(45));
    final statuses = await db.select(db.dayStatuses).get();
    expect(statuses.where((s) => s.markedComplete).length, greaterThan(45));
    expect(statuses.where((s) => s.restDay).length, 1);
    expect((await db.select(db.engineSnapshots).get()).length, greaterThan(55));
  });

  test('engine learns TDEE near the simulated truth and spots the plateau', () async {
    final dash = (await engine.refresh(now: now))!;
    expect(dash.tdee.confidence, isNot(Confidence.low));
    // During the simulated plateau expenditure has adapted to intake, so the
    // truth is the recent average intake.
    final recent = await LogRepository(db).summaries(now.subtract(const Duration(days: 21)), now.subtract(const Duration(days: 1)));
    final avg = recent.values.map((s) => s.kcal).reduce((a, b) => a + b) / recent.length;
    expect(dash.tdee.tdee, closeTo(avg, 200));
    expect(dash.drift.state, anyOf(DriftState.plateau, DriftState.driftingSlow));
    expect(dash.trend.latest, lessThan(92.4));
    expect(dash.advice, isNotEmpty);
    expect(dash.game.bosses, isNotEmpty, reason: 'plateau spawns a Plateau Boss');
    expect(dash.targets.kcal, greaterThanOrEqualTo(dash.targets.floorKcal));
  });

  test('days are scored and the game replays', () async {
    final dash = (await engine.refresh(now: now))!;
    final results = (await db.select(db.dayStatuses).get()).map((s) => s.matchResult).whereType<String>().toSet();
    expect(results, contains(MatchResult.win.name));
    expect(dash.game.xp, greaterThan(1000));
    expect(dash.game.unlocked, isNotEmpty);
    expect(dash.game.bestLoggingStreak, greaterThan(5));
    expect(await db.select(db.xpEvents).get(), isNotEmpty);
    expect(dash.quests, isNotEmpty);
    final done = (await db.select(db.quests).get()).where((q) => q.status == 'done');
    expect(done, isNotEmpty);
  });

  test('refresh is idempotent', () async {
    final a = (await engine.refresh(now: now))!;
    final b = (await engine.refresh(now: now))!;
    expect(b.targets.kcal, a.targets.kcal);
    expect(b.game.xp, a.game.xp);
    expect(b.quests.length, a.quests.length);
  });

  test('weekly review summarises the last 7 days', () async {
    final dash = (await engine.refresh(now: now))!;
    final r = await engine.weeklyReview(dash);
    expect(r.avgIntake, greaterThan(1500));
    expect(r.topSources, isNotEmpty);
    expect(r.nextTarget, greaterThan(1200));
  });

  test('notification sync is idempotent and replaces stale ids', () async {
    final dash = (await engine.refresh(now: DateTime(2026, 12, 10, 9)))!;
    final scheduler = FakeNotificationScheduler();
    final svc = NotificationService(db, scheduler);
    final first = await svc.sync(dash, now: DateTime(2026, 12, 10, 9));
    expect(first, isNotEmpty);
    expect(first.every((n) => n.at.isAfter(DateTime(2026, 12, 10, 9))), isTrue);
    final calls = scheduler.scheduleCalls;
    expect(scheduler.scheduled.length, first.length);
    await svc.sync(dash, now: DateTime(2026, 12, 10, 9));
    expect(scheduler.scheduleCalls, calls, reason: 'second sync must not reschedule');
    expect(scheduler.scheduled.length, first.length);
    // Later in the day, past reminders drop out and nothing duplicates.
    final later = await svc.sync(dash, now: DateTime(2026, 12, 10, 15));
    expect(scheduler.scheduled.keys.toSet(), later.map((n) => n.id).toSet());
  });

  test('a meal already logged for tomorrow is not reminded about', () async {
    final now = DateTime(2026, 12, 10, 21);
    Future<int> breakfasts() async {
      final dash = (await engine.refresh(now: now))!;
      final plan = await NotificationService(db, FakeNotificationScheduler()).plan(dash, now: now);
      return plan.where((n) => n.type == ReminderType.meal && n.at.day == 11 && n.at.hour < 11).length;
    }

    expect(await breakfasts(), 1);
    await LogRepository(db).add(LogDraft(
      name: 'Oats',
      slot: MealSlot.breakfast,
      eatenAt: DateTime(2026, 12, 11, 8),
      grams: 60,
      nutrients: const {NutrientKeys.energy: 230},
    ));
    expect(await breakfasts(), 0);
  });

  test('a refresh for an earlier day never settles later quests', () async {
    final todayKey = dateKey(dayOf(now));
    await engine.refresh(now: now);
    final before = await (db.select(db.quests)..where((q) => q.date.equals(todayKey))).get();
    expect(before, isNotEmpty);
    // Replay yesterday morning (what the demo seeder does while the app is open).
    await engine.refresh(now: DateTime(2026, 12, 9, 7, 5));
    final after = await (db.select(db.quests)..where((q) => q.date.equals(todayKey))).get();
    expect({for (final q in after) q.id: q.status}, {for (final q in before) q.id: q.status});
    await engine.refresh(now: now);
  });
}

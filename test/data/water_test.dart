import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/data/repos/water_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/data/services/health_sync_service.dart';
import 'package:forkcast/data/services/notification_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/hydration.dart';
import 'package:forkcast/domain/engine/reminder_planner.dart';

import '../helpers.dart';

void main() {
  group('target', () {
    test('grows with weight and with the season', () {
      int t(double kg, Season s) => Hydration.targetMl(weightKg: kg, season: s);
      expect(t(80, Season.winter), 2400);
      expect(t(80, Season.spring), 2600);
      expect(t(80, Season.summer), 2800);
      expect(t(60, Season.winter), lessThan(t(80, Season.winter)));
      expect(t(40, Season.winter), Hydration.minMl);
      expect(t(180, Season.summer), Hydration.maxMl);
    });

    test('seasons flip south of the equator', () {
      for (var m = 1; m <= 12; m++) {
        final north = Hydration.seasonOn(DateTime(2026, m, 15));
        final south = Hydration.seasonOn(DateTime(2026, m, 15), southern: true);
        expect((north.index - south.index).abs(), 2, reason: 'month $m');
      }
      expect(Hydration.seasonOn(DateTime(2026, 12, 29)), Season.winter);
      expect(Hydration.isSouthern('Australia/Sydney'), isTrue);
      expect(Hydration.isSouthern('Europe/Paris'), isFalse);
      expect(Hydration.isSouthern(''), isFalse);
    });
  });

  group('tracking', () {
    late AppDatabase db;
    late EngineService engine;
    late HealthSyncService sync;
    late FakeHealthGateway health;
    late WaterRepository water;
    final day = DateTime(2026, 12, 10);
    final now = atMinute(day, 12 * 60);

    setUp(() async {
      final (d, foods) = await seededDb();
      db = d;
      await saveProfile(db, health: true, weight: 80, createdAt: DateTime(2026, 12, 9));
      health = FakeHealthGateway();
      sync = HealthSyncService(db, health);
      water = WaterRepository(db, onWritten: sync.enqueueWater, onSamplesRemoved: sync.enqueueDeleteSamples);
      engine = EngineService(db: db, foods: foods, logs: LogRepository(db), dri: driTable());
    });
    tearDown(() => db.close());

    test('glasses add up for today only, with water from other apps', () async {
      await water.add(atMinute(addDays(day, -1), 1430), 250);
      await water.add(atMinute(day, 480), 250);
      await water.add(atMinute(day, 600), 330);
      health.daily[HealthMetric.waterMl] = {dateKey(day): 500};
      await sync.syncIn(now: now);
      final w = (await engine.refresh(now: now))!.water;
      expect((w.loggedMl, w.externalMl, w.drunkMl, w.count), (580, 500, 1080, 2));
      expect(w.lastAt, atMinute(day, 600));
      expect(w.targetMl, 2400);
      expect(w.glassesNeeded, 10);
      expect((await engine.refresh(now: now, timeZone: 'Australia/Sydney'))!.water.targetMl, 2800);
    });

    test('an own target replaces the recommendation', () async {
      await ProfileRepository(db).update(const UserProfilesCompanion(waterTargetMl: Value(2000)));
      final w = (await engine.refresh(now: now))!.water;
      expect((w.targetMl, w.recommendedMl), (2000, 2400));
    });

    test('each glass goes to Apple Health once; taking it back removes it', () async {
      await water.add(atMinute(day, 480), 250);
      await sync.flush();
      await sync.flush();
      expect(health.countOwn('water'), 1);
      await water.removeLast(day);
      await sync.flush();
      expect(health.countOwn('water'), 0);
      expect(await water.forDay(day), isEmpty);
      await water.removeLast(day); // nothing left: no error
    });

    test('a glass taken back before the sync never reaches Apple Health', () async {
      await water.add(atMinute(day, 480), 250);
      await water.removeLast(day);
      await sync.flush();
      expect(health.countOwn('water'), 0);
      expect(await sync.pendingCount(), 0);
    });

    test('drinking moves the reminders, reaching the target ends them', () async {
      final fake = FakeNotificationScheduler();
      final svc = NotificationService(db, fake);
      List<int> today() => [
            for (final n in fake.scheduled.values)
              if (n.type == ReminderType.water && sameDay(n.at, day)) minuteOfDay(n.at),
          ]..sort();
      await water.add(atMinute(day, 11 * 60), 250);
      await svc.sync((await engine.refresh(now: now))!, now: now);
      expect(today().first, 13 * 60);
      await water.add(now, 250);
      await svc.sync((await engine.refresh(now: now))!, now: now);
      expect(today().first, 14 * 60);
      await water.add(now, 2500);
      await svc.sync((await engine.refresh(now: now))!, now: now);
      expect(today(), isEmpty);
      expect(fake.scheduled.values.any((n) => n.type == ReminderType.water), isTrue, reason: 'tomorrow starts again');
    });

    test('a scale reading from Health is shown as it is, next to the slow trend', () async {
      for (var i = 10; i > 0; i--) {
        health.addExternalWeight(atMinute(addDays(day, -i), 420), 80);
      }
      health.addExternalWeight(atMinute(day, 430), 79.2);
      await sync.syncIn(now: now);
      final d = (await engine.refresh(now: now))!;
      expect(d.weighedInToday, isTrue);
      expect(d.latestWeighIn!.kg, 79.2);
      expect(d.latestWeighIn!.source, 'health');
      expect(d.trend.latest, closeTo(79.92, .001));
    });
  });

  group('reminders', () {
    final day = DateTime(2026, 12, 10);
    List<PlannedNotification> plan({DateTime? last, int now = 0, int every = 120, int quietStart = 22 * 60 + 30, Map<ReminderType, bool> enabled = const {}, Map<ReminderType, int> ignores = const {}}) =>
        ReminderPlanner.plan(ReminderPlannerInput(
          day: day, now: atMinute(day, now), wakeMinute: 7 * 60, sleepMinute: 23 * 60, quietStart: quietStart, quietEnd: 7 * 60, //
          typicalMealTimes: const {}, loggedSlots: const {}, weighedIn: false, dayClosed: false, walks: const [], isCheckInDay: true,
          enabled: enabled, consecutiveIgnores: ignores, water: (lastDrink: last, everyMinutes: every),
        )).notifications;
    List<int> water(List<PlannedNotification> p) => [for (final n in p) if (n.type == ReminderType.water) minuteOfDay(n.at)];

    test('every two hours from waking, none in the hour before bed', () {
      expect(water(plan()), [for (var h = 9; h <= 21; h += 2) h * 60]);
    });
    test('counted from the last glass; past ones are gone', () {
      final p = plan(last: atMinute(day, 10 * 60 + 15), now: 13 * 60);
      expect(water(p).first, 14 * 60 + 15);
      expect(p.firstWhere((n) => n.type == ReminderType.water).body, contains('4 hours'));
    });
    test('a glass before waking time counts from waking', () => expect(water(plan(last: atMinute(day, 60))).first, 9 * 60));
    test('quiet hours and the switch are respected', () {
      expect(water(plan(quietStart: 18 * 60)).last, 17 * 60);
      expect(water(plan(enabled: {ReminderType.water: false})), isEmpty);
    });
    test('water never pushes out the other reminders, nor fades', () {
      List<PlannedNotification> others(List<PlannedNotification> p) => [for (final n in p) if (n.type != ReminderType.water) n];
      final all = plan(every: 90);
      expect(others(all), others(plan(enabled: {ReminderType.water: false})));
      expect(all.map((n) => n.id).toSet(), hasLength(all.length));
      expect(water(plan(ignores: {ReminderType.water: 9})), water(plan()));
    });
  });
}

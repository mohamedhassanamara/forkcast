import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/quest_generator.dart';
import 'package:forkcast/domain/engine/reminder_planner.dart';
import 'package:forkcast/domain/engine/walk_planner.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// What the scheduler needs; faked in tests.
abstract class NotificationScheduler {
  Future<void> init(void Function(String payload) onOpen);
  Future<bool> requestPermission();
  Future<List<({int id, String? title, String? body, String? payload})>> pending();
  Future<void> schedule(PlannedNotification n);
  Future<void> cancel(int id);
}

class LocalNotificationScheduler implements NotificationScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  final _initialized = Completer<void>();

  /// Scheduling waits for [init] (time zone + plugin), which the app shell
  /// starts on launch; the first dashboard can otherwise race it.
  Future<void> get _whenReady => _initialized.future;

  static const logCategory = 'forkcast_log';
  static const walkCategory = 'forkcast_walk';
  static const waterCategory = 'forkcast_water';
  static const _drankAction = 'water_add';

  /// "Drank a glass" on the notification itself logs one.
  static String? _payload(NotificationResponse? r) => r?.actionId == _drankAction ? 'water?add=1' : r?.payload;

  @override
  Future<void> init(void Function(String payload) onOpen) async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } on Object {
      tz.setLocalLocation(tz.UTC);
    }
    final darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      notificationCategories: [
        DarwinNotificationCategory(logCategory, actions: [
          DarwinNotificationAction.plain('log_now', 'Log now', options: {DarwinNotificationActionOption.foreground}),
        ]),
        DarwinNotificationCategory(walkCategory, actions: [
          DarwinNotificationAction.plain('open_quest', 'Open quest', options: {DarwinNotificationActionOption.foreground}),
        ]),
        DarwinNotificationCategory(waterCategory, actions: [
          DarwinNotificationAction.plain(_drankAction, 'Drank a glass', options: {DarwinNotificationActionOption.foreground}),
        ]),
      ],
    );
    await _plugin.initialize(
      settings: InitializationSettings(iOS: darwin, android: const AndroidInitializationSettings('ic_notification')),
      onDidReceiveNotificationResponse: (r) {
        final p = _payload(r);
        if (p != null) onOpen(p);
      },
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      final p = _payload(launch!.notificationResponse);
      if (p != null) scheduleMicrotask(() => onOpen(p));
    }
    _ready = true;
    _initialized.complete();
  }

  @override
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<List<({int id, String? title, String? body, String? payload})>> pending() async {
    await _whenReady;
    return [
      for (final p in await _plugin.pendingNotificationRequests()) (id: p.id, title: p.title, body: p.body, payload: p.payload),
    ];
  }

  @override
  Future<void> schedule(PlannedNotification n) async {
    await _whenReady;
    // One channel per kind, so each can be turned off in Android Settings too.
    final (channel, action) = switch (n.type) {
      ReminderType.meal => ('Meals', const AndroidNotificationAction('log_now', 'Log now', showsUserInterface: true)),
      ReminderType.walk => ('Walks', const AndroidNotificationAction('open_quest', 'Open quest', showsUserInterface: true)),
      ReminderType.water => ('Water', const AndroidNotificationAction(_drankAction, 'Drank a glass', showsUserInterface: true)),
      ReminderType.weighIn => ('Weigh-in', null),
      ReminderType.closeDay => ('Close the day', null),
      ReminderType.checkIn => ('Weekly review', null),
    };
    final category = switch (n.type) {
      ReminderType.meal => logCategory,
      ReminderType.walk => walkCategory,
      ReminderType.water => waterCategory,
      _ => null,
    };
    await _plugin.zonedSchedule(
      id: n.id,
      scheduledDate: tz.TZDateTime.from(n.at, tz.local),
      notificationDetails: NotificationDetails(
        iOS: DarwinNotificationDetails(categoryIdentifier: category, presentBadge: false, threadIdentifier: n.type.name),
        android: AndroidNotificationDetails(
          n.type.name,
          channel,
          styleInformation: BigTextStyleInformation(n.body),
          actions: [?action],
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: n.title,
      body: n.body,
      payload: n.payload,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await _whenReady;
    await _plugin.cancel(id: id);
  }
}

class FakeNotificationScheduler implements NotificationScheduler {
  final Map<int, PlannedNotification> scheduled = {};
  int scheduleCalls = 0;
  @override
  Future<void> init(void Function(String payload) onOpen) async {}
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<List<({int id, String? title, String? body, String? payload})>> pending() async => [
        for (final n in scheduled.values) (id: n.id, title: n.title, body: n.body, payload: n.payload),
      ];
  @override
  Future<void> schedule(PlannedNotification n) async {
    scheduleCalls++;
    scheduled[n.id] = n;
  }

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
}

/// Plans reminders for today and tomorrow and syncs them idempotently.
class NotificationService {
  NotificationService(this.db, this.scheduler);
  final AppDatabase db;
  final NotificationScheduler scheduler;

  /// Last plan, for the debug "Scheduled notifications" list.
  List<PlannedNotification> lastPlan = const [];
  Map<ReminderType, String> adaptations = const {};
  final _opens = StreamController<String>.broadcast();
  Stream<String> get opens => _opens.stream;

  Future<void> init() => scheduler.init((payload) async {
        await recordOpen(payload);
        _opens.add(payload);
      });

  ReminderType? _typeFor(String payload) {
    if (payload.startsWith('log')) return ReminderType.meal;
    if (payload.startsWith('quest')) return ReminderType.walk;
    if (payload.startsWith('weight')) return ReminderType.weighIn;
    if (payload.startsWith('today')) return ReminderType.closeDay;
    if (payload.startsWith('review')) return ReminderType.checkIn;
    if (payload.startsWith('water')) return ReminderType.water;
    return null;
  }

  Future<void> recordOpen(String payload) async {
    final t = _typeFor(payload);
    if (t == null) return;
    await db.into(db.reminderStats).insertOnConflictUpdate(
          ReminderStatsCompanion.insert(type: t.name, consecutiveIgnores: const Value(0), lastOpenedAt: Value(DateTime.now())),
        );
  }

  /// Count fired-but-unopened reminders as ignored (adaptive frequency).
  Future<void> _updateIgnores(DateTime now) async {
    final stats = {for (final s in await db.select(db.reminderStats).get()) s.type: s};
    for (final n in lastPlan) {
      if (n.at.isAfter(now)) continue;
      final s = stats[n.type.name];
      if (s?.lastFiredAt != null && !n.at.isAfter(s!.lastFiredAt!)) continue; // already counted
      final opened = s?.lastOpenedAt != null && s!.lastOpenedAt!.isAfter(n.at);
      await db.into(db.reminderStats).insertOnConflictUpdate(ReminderStatsCompanion.insert(
            type: n.type.name,
            consecutiveIgnores: Value(opened ? 0 : (s?.consecutiveIgnores ?? 0) + 1),
            lastFiredAt: Value(n.at),
            lastOpenedAt: Value(s?.lastOpenedAt),
          ));
    }
  }

  Future<List<PlannedNotification>> plan(Dashboard dash, {DateTime? now}) async {
    final t = now ?? DateTime.now();
    final p = dash.profile;
    final stats = {for (final s in await db.select(db.reminderStats).get()) ReminderType.values.byName(s.type): s.consecutiveIgnores};
    final meals = await LogRepository(db).between(addDays(dash.today, -21), dash.today);
    final typical = WalkPlanner.typicalMealTimes(
      [for (final e in meals) if (!e.external) MealTimeLog(e.mealSlot, e.eatenAt, e.kcal)],
      dash.today,
    );
    final walks = [
      for (final q in dash.quests)
        if (q.spec.type == QuestType.walk && q.status == QuestStatus.active && q.spec.windowStart != null)
          (questId: q.row.id, plan: WalkPlan(start: q.spec.windowStart!, end: q.spec.windowEnd!, kind: WalkKind.postMeal, reason: q.spec.description, minutes: q.spec.windowEnd!.difference(q.spec.windowStart!).inMinutes)),
    ];
    // Meals can be logged ahead; tomorrow's reminders must know about them.
    final tomorrow = {for (final e in await LogRepository(db).between(addDays(dash.today, 1), addDays(dash.today, 1))) e.mealSlot};
    final out = <PlannedNotification>[];
    final ad = <ReminderType, String>{};
    for (final offset in [0, 1]) {
      final day = addDays(dash.today, offset);
      final r = ReminderPlanner.plan(ReminderPlannerInput(
        day: day,
        now: t,
        wakeMinute: p.wakeMinute,
        sleepMinute: p.sleepMinute,
        quietStart: p.quietStart,
        quietEnd: p.quietEnd,
        typicalMealTimes: typical,
        loggedSlots: offset == 0 ? dash.summary.slots : tomorrow,
        weighedIn: offset == 0 && dash.weighedInToday,
        dayClosed: offset == 0 && dash.dayClosed,
        walks: offset == 0 ? walks : const [],
        isCheckInDay: day.weekday == p.checkInWeekday,
        enabled: p.reminderToggles,
        consecutiveIgnores: stats,
        water: offset == 0 && dash.water.reached ? null : (lastDrink: offset == 0 ? dash.water.lastAt : null, everyMinutes: p.waterReminderMinutes),
      ));
      out.addAll(r.notifications);
      ad.addAll(r.adaptations);
    }
    adaptations = ad;
    return out;
  }

  /// Idempotent: cancels stale ids and (re)schedules only what changed.
  Future<List<PlannedNotification>> sync(Dashboard dash, {DateTime? now}) async {
    final t = now ?? DateTime.now();
    await _updateIgnores(t);
    final planned = await plan(dash, now: t);
    final pending = {for (final p in await scheduler.pending()) p.id: p};
    final wanted = {for (final n in planned) n.id: n};
    for (final id in pending.keys) {
      if (!wanted.containsKey(id)) await scheduler.cancel(id);
    }
    final previous = {for (final n in lastPlan) n.id: n};
    for (final n in planned) {
      final existing = pending[n.id];
      final same = existing != null && existing.title == n.title && existing.body == n.body && existing.payload == n.payload && previous[n.id]?.at == n.at;
      if (same) continue;
      await scheduler.schedule(n);
    }
    lastPlan = planned;
    return planned;
  }

  Future<void> cancelAll() async {
    for (final p in await scheduler.pending()) {
      await scheduler.cancel(p.id);
    }
    lastPlan = const [];
  }

  MealSlot? slotFromPayload(String payload) {
    final m = RegExp(r'slot=(\w+)').firstMatch(payload);
    return MealSlot.tryParse(m?[1]);
  }
}

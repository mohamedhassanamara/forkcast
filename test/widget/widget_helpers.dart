import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/app.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/services/notification_service.dart';
import 'package:forkcast/features/tour/tour_prefs.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// Noon on a fixed day so every widget test sees the same "today".
final testNow = DateTime(2026, 12, 16, 12);

class TestApp {
  TestApp(this.db, this.notifications);
  final AppDatabase db;
  final FakeNotificationScheduler notifications;
}

/// Seeds the verified food DB (optionally a profile) and pumps the full app.
Future<TestApp> pumpForkcast(
  WidgetTester tester, {
  bool withProfile = true,
  HealthGateway health = const NoHealthGateway(),
  List<Override> overrides = const [],
  TourPrefsStore? tourPrefs,
  DateTime? now,
}) async {
  tester.view.physicalSize = const Size(1179, 2556);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final db = (await tester.runAsync(() async {
    final (db, _) = await seededDb();
    if (withProfile) await saveProfile(db, createdAt: testNow.subtract(const Duration(days: 3)));
    return db;
  }))!;
  addTearDown(() async {
    // Unmount so stream queries cancel, then close while pumping: drift's lock
    // is released from inside the fake-async zone.
    await tester.pumpWidget(const SizedBox());
    var closed = false;
    unawaited(db.close().then((_) => closed = true));
    for (var i = 0; i < 50 && !closed; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 50));
    }
  });
  final notifications = FakeNotificationScheduler();

  await tester.pumpWidget(ProviderScope(
    overrides: [
      dbProvider.overrideWithValue(db),
      driProvider.overrideWithValue(driTable()),
      clockProvider.overrideWithValue(() => now ?? testNow),
      healthGatewayProvider.overrideWithValue(health),
      notificationSchedulerProvider.overrideWithValue(notifications),
      tourPrefsStoreProvider.overrideWithValue(tourPrefs ?? MemoryTourPrefsStore()),
      ...overrides,
    ],
    child: const ForkcastApp(),
  ));
  await settle(tester);
  return TestApp(db, notifications);
}

/// Lets real DB futures complete, then settles animations.
Future<void> settle(WidgetTester tester, {int rounds = 6}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  // Bounded: some widgets (slider focus, cursors) keep scheduling frames, so
  // pumpAndSettle could spin until its timeout.
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapAndSettle(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(f);
  await settle(tester);
}

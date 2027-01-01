import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:forkcast/core/design/art/food_art.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/health/real_health_gateway.dart';
import 'package:forkcast/data/repos/body_repository.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/data/repos/shop_repository.dart';
import 'package:forkcast/data/repos/supplement_repository.dart';
import 'package:forkcast/data/repos/water_repository.dart';
import 'package:forkcast/data/services/backup_service.dart';
import 'package:forkcast/data/services/capture_service.dart';
import 'package:forkcast/data/services/day_service.dart';
import 'package:forkcast/data/services/dish_recognizer.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/data/services/health_sync_service.dart';
import 'package:forkcast/data/services/label_reader.dart';
import 'package:forkcast/data/services/notification_service.dart';
import 'package:forkcast/data/services/system_bridge.dart';
import 'package:forkcast/domain/nutrients/dri.dart';

// ---- Environment (overridden in main / tests) ---------------------------------

final dbProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('dbProvider must be overridden'));
final driProvider = Provider<DriTable>((ref) => throw UnimplementedError('driProvider must be overridden'));
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
final healthGatewayProvider = Provider<HealthGateway>((ref) => RealHealthGateway());
final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) => LocalNotificationScheduler());

final photoSourceProvider = Provider<PhotoSource>((ref) => DevicePhotoSource());
final labelReaderProvider = Provider<LabelReader>((ref) => DeviceLabelReader());
final dishRecognizerProvider = Provider<DishRecognizer>((ref) {
  final r = LiteRtDishRecognizer();
  ref.onDispose(r.close);
  return r;
});

/// Whether developer tools are shown (debug builds only, set in main).
final developerModeProvider = Provider<bool>((ref) => false);

// ---- Repositories & services --------------------------------------------------

final healthSyncProvider = Provider((ref) => HealthSyncService(ref.watch(dbProvider), ref.watch(healthGatewayProvider)));
final foodRepoProvider = Provider((ref) => FoodRepository(ref.watch(dbProvider), clock: ref.watch(clockProvider)));
final logRepoProvider = Provider((ref) {
  final health = ref.watch(healthSyncProvider);
  final foods = ref.watch(foodRepoProvider);
  return LogRepository(ref.watch(dbProvider), onChanged: (id, op) {
    foods.invalidateUse();
    return health.enqueueLog(id, op);
  });
});
final profileRepoProvider = Provider((ref) => ProfileRepository(ref.watch(dbProvider)));
final shopRepoProvider = Provider((ref) => ShopRepository(ref.watch(dbProvider)));

final bodyRepoProvider = Provider((ref) {
  final sync = ref.watch(healthSyncProvider);
  return BodyRepository(ref.watch(dbProvider), onWeightWritten: sync.enqueueWeight, onSamplesRemoved: sync.enqueueDeleteSamples);
});
final waterRepoProvider = Provider((ref) {
  final sync = ref.watch(healthSyncProvider);
  return WaterRepository(ref.watch(dbProvider), onWritten: sync.enqueueWater, onSamplesRemoved: sync.enqueueDeleteSamples);
});
final supplementRepoProvider = Provider((ref) {
  final sync = ref.watch(healthSyncProvider);
  return SupplementRepository(ref.watch(dbProvider), onTaken: sync.enqueueSupplement, onSamplesRemoved: sync.enqueueDeleteSamples);
});
final dayServiceProvider = Provider((ref) => DayService(ref.watch(dbProvider)));
final backupServiceProvider = Provider((ref) => BackupService(ref.watch(dbProvider)));
final captureServiceProvider = Provider(
  (ref) => CaptureService(db: ref.watch(dbProvider), foods: ref.watch(foodRepoProvider), logs: ref.watch(logRepoProvider)),
);
final engineServiceProvider = Provider(
  (ref) => EngineService(db: ref.watch(dbProvider), foods: ref.watch(foodRepoProvider), logs: ref.watch(logRepoProvider), dri: ref.watch(driProvider)),
);
final notificationServiceProvider = Provider((ref) => NotificationService(ref.watch(dbProvider), ref.watch(notificationSchedulerProvider)));

// ---- Reactive state ------------------------------------------------------------

/// Bumped after every write; everything derived re-computes.
class DataVersion extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final dataVersionProvider = NotifierProvider<DataVersion, int>(DataVersion.new);

/// Food icons picked by hand. Kept while it reloads, so icons never flash back.
final foodIconsProvider = FutureProvider<FoodIcons>((ref) async {
  ref.watch(dataVersionProvider);
  return FoodIcons({
    for (final MapEntry(key: id, value: icon) in (await ref.watch(foodRepoProvider).pickedIcons()).entries) id: ?FoodLook.parse(icon),
  });
});

extension FoodIconsRef on WidgetRef {
  FoodIcons get foodIcons => watch(foodIconsProvider).value ?? const FoodIcons({});
}

final profileProvider = StreamProvider<UserProfile?>((ref) => ref.watch(profileRepoProvider).watch());

/// The whole engine output for "now". Notifications re-sync after each run.
/// Widgets and share sheet; the real one is set in main.
final systemBridgeProvider = Provider<SystemBridge>((ref) => const SystemBridge());

/// The phone's time zone name, or empty when it is unknown.
final timeZoneProvider = FutureProvider<String>((ref) async {
  try {
    return (await FlutterTimezone.getLocalTimezone()).identifier;
  } on Object {
    return '';
  }
});

final dashboardProvider = FutureProvider<Dashboard?>((ref) async {
  ref.watch(dataVersionProvider);
  await ref.watch(profileProvider.future);
  final dash = await ref.read(engineServiceProvider).refresh(now: ref.read(clockProvider)(), timeZone: await ref.read(timeZoneProvider.future));
  unawaited(ref.read(systemBridgeProvider).publish(dash).catchError((Object _) {}));
  if (dash != null) unawaited(ref.read(notificationServiceProvider).sync(dash).catchError((Object _) => const <Never>[]));
  return dash;
});

final weeklyReviewProvider = FutureProvider<WeeklyReview?>((ref) async {
  final dash = await ref.watch(dashboardProvider.future);
  if (dash == null) return null;
  return ref.read(engineServiceProvider).weeklyReview(dash);
});

/// App-level actions shared by screens.
class AppActions {
  AppActions(this.ref);
  final Ref ref;

  /// Call after any write: recompute and push pending Health writes.
  void changed() {
    ref.read(dataVersionProvider.notifier).bump();
    unawaited(_flush());
  }

  Future<void> _flush() async {
    try {
      final r = await ref.read(healthSyncProvider).flush();
      if (r.written > 0 || r.deleted > 0) ref.read(dataVersionProvider.notifier).bump();
    } on Object {
      // Outbox keeps the work; status is shown in Settings → Health.
    }
  }

  /// One glass, now. Reminders restart from here.
  Future<void> drink() async {
    final p = await ref.read(profileRepoProvider).get();
    if (p == null) return;
    await ref.read(waterRepoProvider).add(ref.read(clockProvider)(), p.waterGlassMl);
    changed();
  }

  /// App came to the foreground / pull-to-refresh.
  Future<void> foreground({int? fullDays}) async {
    try {
      await ref.read(healthSyncProvider).syncAll(fullDays: fullDays);
    } on Object {
      // Recorded per data type in health_sync_states.
    }
    ref.read(dataVersionProvider.notifier).bump();
  }
}

final appActionsProvider = Provider(AppActions.new);

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/appearance.dart';
import 'package:forkcast/app/bootstrap.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/seed/demo_seeder.dart';
import 'package:forkcast/data/services/notification_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/reminder_planner.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/dri.dart';
import 'package:material_ui/material_ui.dart';

/// Apple Health stand-in for the tour: an in-memory store. Nothing reaches
/// HealthKit.
class SandboxHealthGateway extends FakeHealthGateway {
  SandboxHealthGateway() : super(available: true);
}

/// Notifications in the tour go nowhere.
class NoopNotificationScheduler implements NotificationScheduler {
  const NoopNotificationScheduler();
  @override
  Future<void> init(void Function(String payload) onOpen) async {}
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<List<({int id, String? title, String? body, String? payload})>> pending() async => const [];
  @override
  Future<void> schedule(PlannedNotification n) async {}
  @override
  Future<void> cancel(int id) async {}
}

/// Appearance inside the tour: starts from the real choice, never saved.
class _SandboxAppearance extends AppearanceNotifier {
  _SandboxAppearance(this._initial);
  final ThemeMode _initial;
  @override
  ThemeMode build() => _initial;
  @override
  Future<void> set(ThemeMode mode) async => state = mode;
}

/// Opens the sandbox database. In-memory by default; tests swap it.
typedef TourDatabaseFactory = AppDatabase Function();

final tourDatabaseFactoryProvider = Provider<TourDatabaseFactory>((ref) => () => AppDatabase(NativeDatabase.memory()));

/// A throwaway copy of the app for the guided tour: its own in-memory
/// database seeded with demo history, a fake Health store and a no-op
/// notification scheduler, behind its own provider container. Nothing here
/// shares state with the real container, so disposing it leaves the real
/// app exactly as it was.
class TourSandbox {
  TourSandbox({required this.db, required DriTable dri, required DateTime Function() clock, required ThemeMode themeMode})
      : health = SandboxHealthGateway(),
        clock = clock {
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      driProvider.overrideWithValue(dri),
      clockProvider.overrideWithValue(clock),
      healthGatewayProvider.overrideWithValue(health),
      notificationSchedulerProvider.overrideWithValue(const NoopNotificationScheduler()),
      developerModeProvider.overrideWithValue(false),
      appearanceProvider.overrideWith(() => _SandboxAppearance(themeMode)),
    ]);
  }

  final AppDatabase db;
  final SandboxHealthGateway health;
  final DateTime Function() clock;
  late final ProviderContainer container;
  bool _disposed = false;

  /// Verified foods, a demo profile and 60 days of history (a real plateau,
  /// so the Plateau Boss is active).
  Future<void> seed({void Function(double progress)? onProgress}) async {
    final foods = container.read(foodRepoProvider);
    await ensureFoodDb(db, repo: foods);
    final now = clock();
    await container.read(profileRepoProvider).save(UserProfilesCompanion.insert(
          displayName: const Value('Alex'),
          sex: Sex.male.name,
          birthDate: DateTime(1991, 5, 10),
          heightCm: 180,
          activityLevel: ActivityLevel.moderate.name,
          goalType: GoalType.lose.name,
          goalRateKgWeek: 0.5,
          goalWeightKg: const Value(84),
          startWeightKg: 92.4,
          createdAt: addDays(dayOf(now), -DemoSeeder.days),
        ));
    await DemoSeeder(db: db, foods: foods, engine: container.read(engineServiceProvider)).run(now: now, onProgress: onProgress);
  }

  /// Id of the demo's chili recipe (the recipe tour opens it).
  Future<int?> demoRecipeId() async {
    final rows = await FoodRepository(db).listRecipes();
    for (final r in rows) {
      if (r.recipe.name == 'Weeknight veggie chili') return r.recipe.id;
    }
    return rows.isEmpty ? null : rows.first.recipe.id;
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    container.dispose();
    await db.close();
  }
}

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/domain/engine/reminder_planner.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/dri.dart';

extension UserProfileX on UserProfile {
  Sex get sexEnum => Sex.values.byName(sex);
  ActivityLevel get activity => ActivityLevel.values.byName(activityLevel);
  GoalType get goal => GoalType.values.byName(goalType);
  int ageOnDay(DateTime d) => ageOn(birthDate, d);

  Map<ReminderType, bool> get reminderToggles {
    final m = jsonDecode(reminderTogglesJson) as Map<String, dynamic>;
    return {
      for (final t in ReminderType.values) t: (m[t.name] as bool?) ?? true,
    };
  }

  /// Signed planned rate (negative to lose).
  double get signedGoalRate => switch (goal) {
        GoalType.lose => -goalRateKgWeek.abs(),
        GoalType.gain => goalRateKgWeek.abs(),
        GoalType.maintain => 0,
      };
}

class ProfileRepository {
  ProfileRepository(this.db);
  final AppDatabase db;

  Future<UserProfile?> get() => (db.select(db.userProfiles)..where((p) => p.id.equals(1))).getSingleOrNull();

  Stream<UserProfile?> watch() => (db.select(db.userProfiles)..where((p) => p.id.equals(1))).watchSingleOrNull();

  Future<void> save(UserProfilesCompanion c) =>
      db.into(db.userProfiles).insertOnConflictUpdate(c.copyWith(id: const Value(1)));

  Future<void> update(UserProfilesCompanion c) => (db.update(db.userProfiles)..where((p) => p.id.equals(1))).write(c);

  Future<void> setReminderToggle(ReminderType t, bool on) async {
    final p = await get();
    if (p == null) return;
    final m = jsonDecode(p.reminderTogglesJson) as Map<String, dynamic>;
    m[t.name] = on;
    await update(UserProfilesCompanion(reminderTogglesJson: Value(jsonEncode(m))));
  }
}

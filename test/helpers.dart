import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/dri.dart';

AppDatabase memoryDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

String foodsJson() => File('assets/db/foods.json').readAsStringSync();

DriTable driTable() => DriTable.fromJson(jsonDecode(File('assets/db/dri.json').readAsStringSync()) as Map<String, dynamic>);

/// In-memory DB with the verified food DB seeded.
Future<(AppDatabase, FoodRepository)> seededDb() async {
  final db = memoryDb();
  final foods = FoodRepository(db);
  await foods.seedFromJson(foodsJson());
  return (db, foods);
}

Future<void> saveProfile(
  AppDatabase db, {
  GoalType goal = GoalType.lose,
  double rate = 0.5,
  double weight = 92,
  bool health = false,
  DateTime? createdAt,
}) =>
    ProfileRepository(db).save(UserProfilesCompanion.insert(
      displayName: const Value('Sam'),
      sex: Sex.male.name,
      birthDate: DateTime(1991, 5, 10),
      heightCm: 180,
      activityLevel: ActivityLevel.moderate.name,
      goalType: goal.name,
      goalRateKgWeek: rate,
      goalWeightKg: const Value(82),
      startWeightKg: weight,
      healthEnabled: Value(health),
      createdAt: createdAt ?? DateTime(2026, 9),
    ));

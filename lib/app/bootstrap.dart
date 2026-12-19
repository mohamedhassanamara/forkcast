import 'package:flutter/services.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/food_repository.dart';

/// Seed the verified food DB on first launch (and after "delete all data").
Future<void> ensureFoodDb(AppDatabase db, {FoodRepository? repo}) async {
  final foods = repo ?? FoodRepository(db);
  if (await foods.countVerified() > 0) return;
  await foods.seedFromJson(await rootBundle.loadString('assets/db/foods.json'));
}

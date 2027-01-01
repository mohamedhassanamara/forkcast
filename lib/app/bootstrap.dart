import 'package:flutter/services.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/food_repository.dart';

/// Foods in `assets/db/foods.json` (a test keeps this in step).
const bundledFoods = 807;

/// Seeds the verified foods on first launch and after "delete all data", and
/// adds the new ones after an update.
Future<void> ensureFoodDb(AppDatabase db, {FoodRepository? repo}) async {
  final foods = repo ?? FoodRepository(db);
  if (await foods.countVerified() >= bundledFoods) return;
  await foods.seedFromJson(await rootBundle.loadString('assets/db/foods.json'));
}

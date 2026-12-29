import 'dart:io';

import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/walk_planner.dart';
import 'package:forkcast/domain/health/health_rules.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:health/health.dart';

/// Catalog key → (HealthKit type, factor from catalog unit to the plugin's
/// unit). The plugin writes micronutrients in grams.
const Map<String, (HealthDataType, double)> nutritionTypes = {
  NutrientKeys.energy: (HealthDataType.DIETARY_ENERGY_CONSUMED, 1),
  NutrientKeys.protein: (HealthDataType.DIETARY_PROTEIN_CONSUMED, 1),
  NutrientKeys.carbs: (HealthDataType.DIETARY_CARBS_CONSUMED, 1),
  NutrientKeys.fat: (HealthDataType.DIETARY_FATS_CONSUMED, 1),
  NutrientKeys.fiber: (HealthDataType.DIETARY_FIBER, 1),
  NutrientKeys.sugars: (HealthDataType.DIETARY_SUGAR, 1),
  NutrientKeys.satFat: (HealthDataType.DIETARY_FAT_SATURATED, 1),
  NutrientKeys.monoFat: (HealthDataType.DIETARY_FAT_MONOUNSATURATED, 1),
  NutrientKeys.polyFat: (HealthDataType.DIETARY_FAT_POLYUNSATURATED, 1),
  NutrientKeys.cholesterol: (HealthDataType.DIETARY_CHOLESTEROL, 1e-3),
  NutrientKeys.caffeine: (HealthDataType.DIETARY_CAFFEINE, 1e-3),
  NutrientKeys.sodium: (HealthDataType.DIETARY_SODIUM, 1e-3),
  NutrientKeys.potassium: (HealthDataType.DIETARY_POTASSIUM, 1e-3),
  NutrientKeys.calcium: (HealthDataType.DIETARY_CALCIUM, 1e-3),
  NutrientKeys.iron: (HealthDataType.DIETARY_IRON, 1e-3),
  NutrientKeys.magnesium: (HealthDataType.DIETARY_MAGNESIUM, 1e-3),
  NutrientKeys.zinc: (HealthDataType.DIETARY_ZINC, 1e-3),
  NutrientKeys.phosphorus: (HealthDataType.DIETARY_PHOSPHORUS, 1e-3),
  NutrientKeys.selenium: (HealthDataType.DIETARY_SELENIUM, 1e-6),
  NutrientKeys.copper: (HealthDataType.DIETARY_COPPER, 1e-3),
  NutrientKeys.manganese: (HealthDataType.DIETARY_MANGANESE, 1e-3),
  NutrientKeys.iodine: (HealthDataType.DIETARY_IODINE, 1e-6),
  NutrientKeys.vitaminA: (HealthDataType.DIETARY_VITAMIN_A, 1e-6),
  NutrientKeys.vitaminC: (HealthDataType.DIETARY_VITAMIN_C, 1e-3),
  NutrientKeys.vitaminD: (HealthDataType.DIETARY_VITAMIN_D, 1e-6),
  NutrientKeys.vitaminE: (HealthDataType.DIETARY_VITAMIN_E, 1e-3),
  NutrientKeys.vitaminK: (HealthDataType.DIETARY_VITAMIN_K, 1e-6),
  NutrientKeys.thiamin: (HealthDataType.DIETARY_THIAMIN, 1e-3),
  NutrientKeys.riboflavin: (HealthDataType.DIETARY_RIBOFLAVIN, 1e-3),
  NutrientKeys.niacin: (HealthDataType.DIETARY_NIACIN, 1e-3),
  NutrientKeys.pantothenic: (HealthDataType.DIETARY_PANTOTHENIC_ACID, 1e-3),
  NutrientKeys.b6: (HealthDataType.DIETARY_VITAMIN_B6, 1e-3),
  NutrientKeys.folate: (HealthDataType.DIETARY_FOLATE, 1e-6),
  NutrientKeys.b12: (HealthDataType.DIETARY_VITAMIN_B12, 1e-6),
};

const _readTypes = [
  HealthDataType.WEIGHT,
  HealthDataType.BODY_FAT_PERCENTAGE,
  HealthDataType.LEAN_BODY_MASS,
  HealthDataType.STEPS,
  HealthDataType.DISTANCE_WALKING_RUNNING,
  HealthDataType.ACTIVE_ENERGY_BURNED,
  HealthDataType.BASAL_ENERGY_BURNED,
  HealthDataType.WORKOUT,
  HealthDataType.SLEEP_ASLEEP,
  HealthDataType.RESTING_HEART_RATE,
  HealthDataType.HEART_RATE_VARIABILITY_SDNN,
  HealthDataType.NUTRITION,
  HealthDataType.WATER,
];

class RealHealthGateway implements HealthGateway {
  RealHealthGateway({this.bundleId = 'com.hassan.forkcast'});

  final String bundleId;
  final Health _health = Health();
  bool _configured = false;

  @override
  String get ownSourceId => bundleId;

  Future<void> _ensure() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  List<HealthDataType> get _writeTypes => [
        ...nutritionTypes.values.map((e) => e.$1),
        HealthDataType.WEIGHT,
        HealthDataType.BODY_FAT_PERCENTAGE,
        HealthDataType.WATER,
      ];

  @override
  Future<bool> isAvailable() async => Platform.isIOS;

  @override
  Future<bool> requestPermissions() async {
    await _ensure();
    final types = <HealthDataType>{..._readTypes, ..._writeTypes}.toList();
    final perms = [
      for (final t in types)
        if (_writeTypes.contains(t)) HealthDataAccess.READ_WRITE else HealthDataAccess.READ,
    ];
    try {
      return await _health.requestAuthorization(types, permissions: perms);
    } on Object {
      return false;
    }
  }

  @override
  Future<Map<String, bool?>> permissionStatus() async {
    await _ensure();
    final out = <String, bool?>{};
    Future<void> check(String label, HealthDataType t, HealthDataAccess a) async {
      try {
        out[label] = await _health.hasPermissions([t], permissions: [a]);
      } on Object {
        out[label] = null;
      }
    }

    await check('Nutrition (write)', HealthDataType.DIETARY_ENERGY_CONSUMED, HealthDataAccess.READ_WRITE);
    await check('Body mass', HealthDataType.WEIGHT, HealthDataAccess.READ_WRITE);
    await check('Body fat %', HealthDataType.BODY_FAT_PERCENTAGE, HealthDataAccess.READ_WRITE);
    await check('Steps', HealthDataType.STEPS, HealthDataAccess.READ);
    await check('Active energy', HealthDataType.ACTIVE_ENERGY_BURNED, HealthDataAccess.READ);
    await check('Workouts', HealthDataType.WORKOUT, HealthDataAccess.READ);
    await check('Sleep', HealthDataType.SLEEP_ASLEEP, HealthDataAccess.READ);
    await check('Resting heart rate', HealthDataType.RESTING_HEART_RATE, HealthDataAccess.READ);
    await check('HRV', HealthDataType.HEART_RATE_VARIABILITY_SDNN, HealthDataAccess.READ);
    return out;
  }

  @override
  Future<List<String>> writeNutrition({required DateTime at, required String name, required NutrientMap nutrients}) async {
    await _ensure();
    final ids = <String>[];
    for (final e in nutritionTypes.entries) {
      final v = nutrients[e.key];
      if (v == null || v <= 0) continue;
      final (type, factor) = e.value;
      final id = await _health.writeHealthDataUUID(value: v * factor, type: type, startTime: at, endTime: at, recordingMethod: RecordingMethod.manual);
      if (id != null) ids.add('${type.name}:$id');
    }
    // Pure water / zero-calorie drinks also count as water intake.
    final water = nutrients[NutrientKeys.water];
    if (water != null && water > 0 && (nutrients[NutrientKeys.energy] ?? 0) < 5) {
      final id = await _health.writeHealthDataUUID(value: water / 1000, type: HealthDataType.WATER, startTime: at, endTime: at, recordingMethod: RecordingMethod.manual);
      if (id != null) ids.add('${HealthDataType.WATER.name}:$id');
    }
    return ids;
  }

  @override
  Future<bool> deleteSamples(List<String> uuids) async {
    await _ensure();
    var ok = true;
    for (final tagged in uuids) {
      final i = tagged.indexOf(':');
      if (i < 0) continue;
      final type = HealthDataType.values.byName(tagged.substring(0, i));
      ok = await _health.deleteByUUID(uuid: tagged.substring(i + 1), type: type) && ok;
    }
    return ok;
  }

  @override
  Future<String?> writeWeight(DateTime at, double kg) async {
    await _ensure();
    final id = await _health.writeHealthDataUUID(value: kg, type: HealthDataType.WEIGHT, startTime: at, recordingMethod: RecordingMethod.manual);
    return id == null ? null : '${HealthDataType.WEIGHT.name}:$id';
  }

  @override
  Future<String?> writeBodyFat(DateTime at, double pct) async {
    await _ensure();
    final id = await _health.writeHealthDataUUID(value: pct / 100, type: HealthDataType.BODY_FAT_PERCENTAGE, startTime: at, recordingMethod: RecordingMethod.manual);
    return id == null ? null : '${HealthDataType.BODY_FAT_PERCENTAGE.name}:$id';
  }

  @override
  Future<String?> writeWater(DateTime at, int ml) async {
    await _ensure();
    final id = await _health.writeHealthDataUUID(value: ml / 1000, type: HealthDataType.WATER, startTime: at, endTime: at, recordingMethod: RecordingMethod.manual);
    return id == null ? null : '${HealthDataType.WATER.name}:$id';
  }

  Future<List<HealthDataPoint>> _read(HealthDataType t, DateTime from, DateTime to) async {
    await _ensure();
    try {
      return await _health.getHealthDataFromTypes(types: [t], startTime: from, endTime: to);
    } on Object {
      return const [];
    }
  }

  double _num(HealthDataPoint p) => p.value is NumericHealthValue ? (p.value as NumericHealthValue).numericValue.toDouble() : 0;

  @override
  Future<List<WeightReading>> readWeights(DateTime from, DateTime to) async => [
        for (final p in await _read(HealthDataType.WEIGHT, from, to))
          WeightReading(at: p.dateFrom, kg: _num(p), uuid: '${HealthDataType.WEIGHT.name}:${p.uuid}', sourceId: p.sourceId),
      ];

  Future<List<HealthDataPoint>> _interval(HealthDataType t, DateTime from, DateTime to, int seconds) async {
    await _ensure();
    try {
      return await _health.getHealthIntervalDataFromTypes(startDate: from, endDate: to, types: [t], interval: seconds);
    } on Object {
      return const [];
    }
  }

  @override
  Future<List<HourlySteps>> readHourlySteps(DateTime from, DateTime to) async => [
        for (final p in await _interval(HealthDataType.STEPS, from, to, 3600))
          HourlySteps(dayOf(p.dateFrom), p.dateFrom.hour, _num(p).round()),
      ];

  @override
  Future<List<StepSample>> readStepSamples(DateTime from, DateTime to) async => [
        for (final p in await _interval(HealthDataType.STEPS, from, to, 900)) StepSample(p.dateFrom, p.dateTo, _num(p).round()),
      ];

  @override
  Future<Map<int, double>> readDaily(HealthMetric metric, DateTime from, DateTime to) async {
    final out = <int, double>{};
    final counts = <int, int>{};
    void sum(int k, double v) => out[k] = (out[k] ?? 0) + v;
    void avg(int k, double v) {
      out[k] = (out[k] ?? 0) + v;
      counts[k] = (counts[k] ?? 0) + 1;
    }

    switch (metric) {
      case HealthMetric.activeKcal:
        for (final p in await _interval(HealthDataType.ACTIVE_ENERGY_BURNED, from, to, 86400)) {
          sum(dateKey(p.dateFrom), _num(p));
        }
      case HealthMetric.basalKcal:
        for (final p in await _interval(HealthDataType.BASAL_ENERGY_BURNED, from, to, 86400)) {
          sum(dateKey(p.dateFrom), _num(p));
        }
      case HealthMetric.distanceM:
        for (final p in await _interval(HealthDataType.DISTANCE_WALKING_RUNNING, from, to, 86400)) {
          sum(dateKey(p.dateFrom), _num(p));
        }
      case HealthMetric.sleepMin:
        for (final p in await _read(HealthDataType.SLEEP_ASLEEP, from, to)) {
          // Attribute sleep to the day you wake up.
          sum(dateKey(p.dateTo), p.dateTo.difference(p.dateFrom).inMinutes.toDouble());
        }
      case HealthMetric.restingHr:
        for (final p in await _read(HealthDataType.RESTING_HEART_RATE, from, to)) {
          avg(dateKey(p.dateFrom), _num(p));
        }
      case HealthMetric.hrv:
        for (final p in await _read(HealthDataType.HEART_RATE_VARIABILITY_SDNN, from, to)) {
          avg(dateKey(p.dateFrom), _num(p));
        }
      case HealthMetric.bodyFatPct:
        for (final p in await _read(HealthDataType.BODY_FAT_PERCENTAGE, from, to)) {
          final v = _num(p);
          out[dateKey(p.dateFrom)] = v <= 1 ? v * 100 : v;
        }
      case HealthMetric.leanMassKg:
        for (final p in await _read(HealthDataType.LEAN_BODY_MASS, from, to)) {
          out[dateKey(p.dateFrom)] = _num(p);
        }
      case HealthMetric.waterMl:
        for (final p in await _read(HealthDataType.WATER, from, to)) {
          if (HealthRules.isOwnSample(p.sourceId, bundleId)) continue;
          sum(dateKey(p.dateFrom), _num(p) * 1000);
        }
    }
    for (final e in counts.entries) {
      out[e.key] = out[e.key]! / e.value;
    }
    return out;
  }

  @override
  Future<List<HealthWorkout>> readWorkouts(DateTime from, DateTime to) async => [
        for (final p in await _read(HealthDataType.WORKOUT, from, to))
          if (p.value is WorkoutHealthValue)
            HealthWorkout(
              uuid: p.uuid,
              start: p.dateFrom,
              end: p.dateTo,
              type: (p.value as WorkoutHealthValue).workoutActivityType.name,
              kcal: (p.value as WorkoutHealthValue).totalEnergyBurned?.toDouble(),
              sourceName: p.sourceName,
            ),
      ];

  @override
  Future<List<ExternalMeal>> readExternalMeals(DateTime from, DateTime to) async => [
        for (final p in await _read(HealthDataType.NUTRITION, from, to))
          if (p.value is NutritionHealthValue && !HealthRules.isOwnSample(p.sourceId, bundleId))
            ExternalMeal(
              uuid: p.uuid,
              at: p.dateFrom,
              sourceId: p.sourceId,
              name: (p.value as NutritionHealthValue).name ?? 'Logged in ${p.sourceName}',
              nutrients: {
                NutrientKeys.energy: (p.value as NutritionHealthValue).calories,
                NutrientKeys.protein: (p.value as NutritionHealthValue).protein,
                NutrientKeys.carbs: (p.value as NutritionHealthValue).carbs,
                NutrientKeys.fat: (p.value as NutritionHealthValue).fat,
              },
            ),
      ];
}

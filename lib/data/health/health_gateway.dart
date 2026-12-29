import 'package:forkcast/domain/engine/walk_planner.dart';
import 'package:forkcast/domain/health/health_rules.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';

/// Daily metrics read from Health.
enum HealthMetric {
  sleepMin('sleep_min', 'Sleep'),
  activeKcal('active_kcal', 'Active energy'),
  basalKcal('basal_kcal', 'Resting energy'),
  restingHr('rhr', 'Resting heart rate'),
  hrv('hrv', 'Heart rate variability'),
  bodyFatPct('body_fat_pct', 'Body fat %'),
  leanMassKg('lean_mass_kg', 'Lean body mass'),
  distanceM('distance_m', 'Walking + running distance'),
  waterMl('water_ml', 'Water');

  const HealthMetric(this.key, this.label);
  final String key;
  final String label;
}

class HealthWorkout {
  const HealthWorkout({required this.uuid, required this.start, required this.end, required this.type, this.kcal, this.sourceName});
  final String uuid;
  final DateTime start;
  final DateTime end;
  final String type;
  final double? kcal;
  final String? sourceName;

  bool get isStrength => type.contains('STRENGTH') || type.contains('FUNCTIONAL') || type.contains('CROSS_TRAINING');
}

class ExternalMeal {
  const ExternalMeal({required this.uuid, required this.at, required this.name, required this.nutrients, this.sourceId});
  final String uuid;
  final DateTime at;
  final String name;
  final NutrientMap nutrients;
  final String? sourceId;
}

/// Everything Forkcast needs from HealthKit, behind an interface so the
/// sync logic is unit-testable and the app works without Health.
abstract class HealthGateway {
  /// The bundle id of samples Forkcast writes (used to skip own samples).
  String get ownSourceId;

  Future<bool> isAvailable();
  Future<bool> requestPermissions();

  /// Per data-type label → granted (null = unknown; iOS hides read status).
  Future<Map<String, bool?>> permissionStatus();

  /// Write one dietary sample per known nutrient. Returns sample UUIDs.
  Future<List<String>> writeNutrition({required DateTime at, required String name, required NutrientMap nutrients});
  Future<bool> deleteSamples(List<String> uuids);
  Future<String?> writeWeight(DateTime at, double kg);
  Future<String?> writeBodyFat(DateTime at, double pct);
  Future<String?> writeWater(DateTime at, int ml);

  Future<List<WeightReading>> readWeights(DateTime from, DateTime to);
  Future<List<HourlySteps>> readHourlySteps(DateTime from, DateTime to);
  Future<List<StepSample>> readStepSamples(DateTime from, DateTime to);

  /// Daily totals/averages keyed by yyyymmdd.
  Future<Map<int, double>> readDaily(HealthMetric metric, DateTime from, DateTime to);
  Future<List<HealthWorkout>> readWorkouts(DateTime from, DateTime to);
  Future<List<ExternalMeal>> readExternalMeals(DateTime from, DateTime to);
}

/// Used when Health is off or unavailable: every read is empty.
class NoHealthGateway implements HealthGateway {
  const NoHealthGateway();
  @override
  String get ownSourceId => 'com.hassan.forkcast';
  @override
  Future<bool> isAvailable() async => false;
  @override
  Future<bool> requestPermissions() async => false;
  @override
  Future<Map<String, bool?>> permissionStatus() async => {};
  @override
  Future<List<String>> writeNutrition({required DateTime at, required String name, required NutrientMap nutrients}) async => [];
  @override
  Future<bool> deleteSamples(List<String> uuids) async => false;
  @override
  Future<String?> writeWeight(DateTime at, double kg) async => null;
  @override
  Future<String?> writeBodyFat(DateTime at, double pct) async => null;
  @override
  Future<String?> writeWater(DateTime at, int ml) async => null;
  @override
  Future<List<WeightReading>> readWeights(DateTime from, DateTime to) async => [];
  @override
  Future<List<HourlySteps>> readHourlySteps(DateTime from, DateTime to) async => [];
  @override
  Future<List<StepSample>> readStepSamples(DateTime from, DateTime to) async => [];
  @override
  Future<Map<int, double>> readDaily(HealthMetric metric, DateTime from, DateTime to) async => {};
  @override
  Future<List<HealthWorkout>> readWorkouts(DateTime from, DateTime to) async => [];
  @override
  Future<List<ExternalMeal>> readExternalMeals(DateTime from, DateTime to) async => [];
}

/// In-memory Health store for tests (behaves like HealthKit: UUIDs, sources).
class FakeHealthGateway implements HealthGateway {
  FakeHealthGateway({this.available = true});
  bool available;
  bool failWrites = false;
  int _n = 0;

  /// uuid → (type, at, value, sourceId)
  final Map<String, ({String type, DateTime at, double value, String sourceId})> samples = {};
  final List<HourlySteps> hourly = [];
  final List<StepSample> stepSamples = [];
  final Map<HealthMetric, Map<int, double>> daily = {};
  final List<HealthWorkout> workouts = [];
  final List<ExternalMeal> meals = [];

  @override
  String get ownSourceId => 'com.hassan.forkcast';

  String _uuid() => 'fake-${_n++}';

  void addExternalWeight(DateTime at, double kg, {String source = 'com.withings.scale'}) =>
      samples[_uuid()] = (type: 'weight', at: at, value: kg, sourceId: source);

  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<bool> requestPermissions() async => available;
  @override
  Future<Map<String, bool?>> permissionStatus() async => {'Body mass': true, 'Steps': true, 'Nutrition': true};

  @override
  Future<List<String>> writeNutrition({required DateTime at, required String name, required NutrientMap nutrients}) async {
    if (failWrites) throw StateError('Health write failed');
    return [
      for (final e in nutrients.entries)
        if (e.value != null) (() {
          final id = _uuid();
          samples[id] = (type: 'diet:${e.key}', at: at, value: e.value!, sourceId: ownSourceId);
          return id;
        })(),
    ];
  }

  @override
  Future<bool> deleteSamples(List<String> uuids) async {
    if (failWrites) throw StateError('Health delete failed');
    uuids.forEach(samples.remove);
    return true;
  }

  @override
  Future<String?> writeWeight(DateTime at, double kg) async {
    if (failWrites) throw StateError('Health write failed');
    final id = _uuid();
    samples[id] = (type: 'weight', at: at, value: kg, sourceId: ownSourceId);
    return id;
  }

  @override
  Future<String?> writeBodyFat(DateTime at, double pct) async {
    final id = _uuid();
    samples[id] = (type: 'body_fat', at: at, value: pct, sourceId: ownSourceId);
    return id;
  }

  @override
  Future<String?> writeWater(DateTime at, int ml) async {
    if (failWrites) throw StateError('Health write failed');
    final id = _uuid();
    samples[id] = (type: 'water', at: at, value: ml.toDouble(), sourceId: ownSourceId);
    return id;
  }

  @override
  Future<List<WeightReading>> readWeights(DateTime from, DateTime to) async => [
        for (final e in samples.entries)
          if (e.value.type == 'weight' && !e.value.at.isBefore(from) && !e.value.at.isAfter(to))
            WeightReading(at: e.value.at, kg: e.value.value, uuid: e.key, sourceId: e.value.sourceId),
      ];

  @override
  Future<List<HourlySteps>> readHourlySteps(DateTime from, DateTime to) async =>
      hourly.where((h) => !h.day.isBefore(DateTime(from.year, from.month, from.day)) && !h.day.isAfter(to)).toList();

  @override
  Future<List<StepSample>> readStepSamples(DateTime from, DateTime to) async =>
      stepSamples.where((s) => !s.start.isBefore(from) && !s.end.isAfter(to)).toList();

  @override
  Future<Map<int, double>> readDaily(HealthMetric metric, DateTime from, DateTime to) async => Map.of(daily[metric] ?? {});

  @override
  Future<List<HealthWorkout>> readWorkouts(DateTime from, DateTime to) async => List.of(workouts);

  @override
  Future<List<ExternalMeal>> readExternalMeals(DateTime from, DateTime to) async =>
      meals.where((m) => m.sourceId != ownSourceId).toList();

  int countOwn(String typePrefix) => samples.values.where((s) => s.sourceId == ownSourceId && s.type.startsWith(typePrefix)).length;
}

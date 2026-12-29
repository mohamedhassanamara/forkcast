import 'package:drift/drift.dart';

/// Single-row profile (id = 1).
class UserProfiles extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get displayName => text().withDefault(const Constant(''))();
  TextColumn get sex => text()();
  DateTimeColumn get birthDate => dateTime()();
  RealColumn get heightCm => real()();
  TextColumn get activityLevel => text()();
  TextColumn get goalType => text()();
  RealColumn get goalRateKgWeek => real()();
  RealColumn get goalWeightKg => real().nullable()();
  RealColumn get startWeightKg => real()();
  TextColumn get units => text().withDefault(const Constant('metric'))();
  IntColumn get wakeMinute => integer().withDefault(const Constant(420))();
  IntColumn get sleepMinute => integer().withDefault(const Constant(1380))();
  IntColumn get quietStart => integer().withDefault(const Constant(1350))();
  IntColumn get quietEnd => integer().withDefault(const Constant(420))();
  RealColumn get proteinGPerKg => real().withDefault(const Constant(1.8))();
  IntColumn get checkInWeekday => integer().withDefault(const Constant(1))();
  BoolColumn get hideWeight => boolean().withDefault(const Constant(false))();
  BoolColumn get healthEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get healthWriteNutrition => boolean().withDefault(const Constant(true))();
  BoolColumn get healthImportDietary => boolean().withDefault(const Constant(false))();
  BoolColumn get activityAdjustedTarget => boolean().withDefault(const Constant(false))();
  IntColumn get minWalkSteps => integer().withDefault(const Constant(1000))();
  TextColumn get reminderTogglesJson => text().withDefault(const Constant('{}'))();

  /// Own daily water target; null follows weight and season (v3).
  IntColumn get waterTargetMl => integer().nullable()();
  IntColumn get waterGlassMl => integer().withDefault(const Constant(250))();

  /// Time without a drink before a reminder (v3).
  IntColumn get waterReminderMinutes => integer().withDefault(const Constant(120))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('NutrientRow')
class Nutrients extends Table {
  TextColumn get key => text()();
  TextColumn get name => text()();
  TextColumn get unit => text()();
  TextColumn get category => text()();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

class Foods extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get brand => text().nullable()();

  /// usda | ciqual | custom | ai_capture | tempo | external
  TextColumn get source => text()();
  TextColumn get sourceRef => text().nullable()();
  TextColumn get foodGroup => text().nullable()();
  TextColumn get description => text().nullable()();
  BoolColumn get verified => boolean().withDefault(const Constant(false))();
  RealColumn get defaultServingG => real().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// Icon the user picked (a `FoodLook` key, `juice:red`); null follows the food's name (v5).
  TextColumn get icon => text().nullable()();
}

class FoodNutrients extends Table {
  IntColumn get foodId => integer().references(Foods, #id, onDelete: KeyAction.cascade)();
  TextColumn get nutrientKey => text()();

  /// Per 100 g. Null = unknown (different from 0).
  RealColumn get amount => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {foodId, nutrientKey};
}

class FoodPortions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get foodId => integer().references(Foods, #id, onDelete: KeyAction.cascade)();
  TextColumn get label => text()();
  RealColumn get grams => real()();
}

class Recipes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  RealColumn get cookedWeightG => real().nullable()();
  RealColumn get servings => real().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

@DataClassName('RecipeIngredientRow')
class RecipeIngredients extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get recipeId => integer().references(Recipes, #id, onDelete: KeyAction.cascade)();
  IntColumn get foodId => integer().nullable().references(Foods, #id)();
  @ReferenceName('usedInRecipes')
  IntColumn get subRecipeId => integer().nullable().references(Recipes, #id)();
  RealColumn get grams => real()();
  TextColumn get portionLabel => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

class MealTemplates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get slot => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

class MealTemplateItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get templateId => integer().references(MealTemplates, #id, onDelete: KeyAction.cascade)();
  IntColumn get foodId => integer().nullable().references(Foods, #id)();
  IntColumn get recipeId => integer().nullable().references(Recipes, #id)();
  TextColumn get name => text()();
  RealColumn get grams => real()();
  TextColumn get nutrientsJson => text().nullable()();
}

class LogEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Local day as yyyymmdd.
  IntColumn get date => integer()();
  TextColumn get slot => text()();
  DateTimeColumn get eatenAt => dateTime()();
  DateTimeColumn get loggedAt => dateTime()();
  IntColumn get foodId => integer().nullable().references(Foods, #id)();
  IntColumn get recipeId => integer().nullable().references(Recipes, #id)();

  /// AI-captured one-off without a stored food.
  BoolColumn get inline => boolean().withDefault(const Constant(false))();

  /// Imported read-only from Apple Health (other apps).
  BoolColumn get external => boolean().withDefault(const Constant(false))();
  TextColumn get name => text()();
  RealColumn get grams => real()();

  /// Snapshot of nutrients for the logged amount (JSON map, nulls kept).
  TextColumn get nutrientsJson => text()();
  RealColumn get captureConfidence => real().nullable()();
  IntColumn get captureBatchId => integer().nullable()();

  /// pending | synced | failed | disabled
  TextColumn get healthSyncState => text().withDefault(const Constant('pending'))();
  TextColumn get healthUuidsJson => text().withDefault(const Constant('[]'))();
  TextColumn get externalUuid => text().nullable()();
}

/// Health write operations waiting to be sent (offline / failure safe).
@DataClassName('OutboxItem')
class HealthOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// upsert_log | delete_log | write_weight | delete_samples
  TextColumn get op => text()();
  IntColumn get entityId => integer().nullable()();
  TextColumn get payloadJson => text().withDefault(const Constant('{}'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('DayStatus')
class DayStatuses extends Table {
  IntColumn get date => integer()();
  BoolColumn get markedComplete => boolean().withDefault(const Constant(false))();
  BoolColumn get restDay => boolean().withDefault(const Constant(false))();
  RealColumn get completenessScore => real().withDefault(const Constant(0))();
  TextColumn get matchResult => text().nullable()();
  RealColumn get score => real().nullable()();
  TextColumn get scoreJson => text().nullable()();
  DateTimeColumn get closedAt => dateTime().nullable()();
  BoolColumn get revealed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {date};
}

class WeightEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();
  RealColumn get kg => real()();
  RealColumn get bodyFatPct => real().nullable()();

  /// manual | health
  TextColumn get source => text()();
  TextColumn get healthUuid => text().nullable()();

  /// Sample id of the body-fat value written with this weigh-in (v2).
  TextColumn get bodyFatUuid => text().nullable()();
  TextColumn get healthSyncState => text().withDefault(const Constant('pending'))();
}

/// Drinks logged in Forkcast (v3).
@DataClassName('WaterEntry')
class WaterEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();
  IntColumn get ml => integer()();
  TextColumn get healthUuid => text().nullable()();
}

/// Supplements the user takes, and what one dose holds (v4).
class Supplements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// Catalog units per dose (JSON map).
  TextColumn get nutrientsJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

/// Doses taken (v4). Not log entries: a tablet is no meal and no calories.
@DataClassName('SupplementEntry')
class SupplementEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Local day as yyyymmdd.
  IntColumn get date => integer()();
  DateTimeColumn get at => dateTime()();
  IntColumn get supplementId => integer().nullable().references(Supplements, #id, onDelete: KeyAction.setNull)();

  /// Name and content as they were when it was taken.
  TextColumn get name => text()();
  TextColumn get nutrientsJson => text()();
  TextColumn get healthUuidsJson => text().withDefault(const Constant('[]'))();
}

@DataClassName('HourlyStepRow')
class StepsHourly extends Table {
  IntColumn get date => integer()();
  IntColumn get hour => integer()();
  IntColumn get steps => integer()();

  @override
  Set<Column<Object>> get primaryKey => {date, hour};
}

/// Raw step intervals for walk-quest verification (recent days only).
@DataClassName('StepIntervalRow')
class StepIntervals extends Table {
  DateTimeColumn get start => dateTime()();
  DateTimeColumn get end => dateTime()();
  IntColumn get steps => integer()();

  @override
  Set<Column<Object>> get primaryKey => {start, end};
}

/// Daily Health metrics: sleep_min, active_kcal, basal_kcal, rhr, hrv,
/// body_fat_pct, lean_mass_kg, distance_m, water_ml.
@DataClassName('HealthDailyRow')
class HealthDaily extends Table {
  IntColumn get date => integer()();
  TextColumn get metric => text()();
  RealColumn get value => real()();

  @override
  Set<Column<Object>> get primaryKey => {date, metric};
}

class Workouts extends Table {
  TextColumn get uuid => text()();
  DateTimeColumn get start => dateTime()();
  DateTimeColumn get end => dateTime()();
  TextColumn get activityType => text()();
  RealColumn get kcal => real().nullable()();
  TextColumn get sourceName => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {uuid};
}

@DataClassName('QuestRow')
class Quests extends Table {
  TextColumn get id => text()();
  IntColumn get date => integer()();
  TextColumn get type => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get paramsJson => text().withDefault(const Constant('{}'))();
  DateTimeColumn get windowStart => dateTime().nullable()();
  DateTimeColumn get windowEnd => dateTime().nullable()();

  /// active | done | failed | expired
  TextColumn get status => text()();
  IntColumn get xp => integer()();
  TextColumn get verification => text()();
  BoolColumn get comeback => boolean().withDefault(const Constant(false))();
  BoolColumn get manualDone => boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('XpEventRow')
class XpEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get date => integer()();
  IntColumn get amount => integer()();
  TextColumn get reason => text()();
}

@DataClassName('AchievementRow')
class Achievements extends Table {
  TextColumn get id => text()();
  DateTimeColumn get unlockedAt => dateTime()();
  BoolColumn get seen => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('RankStateRow')
class RankStates extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get points => integer()();
  IntColumn get xp => integer()();
  IntColumn get level => integer()();
  TextColumn get bossJson => text().nullable()();
  TextColumn get codexJson => text().withDefault(const Constant('{}'))();
  TextColumn get recordsJson => text().withDefault(const Constant('{}'))();
  IntColumn get lastSeenDivision => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('StreakStateRow')
class StreakStates extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get loggingStreak => integer()();
  IntColumn get bestLoggingStreak => integer()();
  IntColumn get winStreak => integer()();
  IntColumn get bestWinStreak => integer()();
  IntColumn get shields => integer()();
  IntColumn get shieldsUsed => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('EngineSnapshot')
class EngineSnapshots extends Table {
  IntColumn get date => integer()();
  RealColumn get trendKg => real().nullable()();
  RealColumn get tdeeEstimate => real()();
  TextColumn get tdeeConfidence => text()();
  TextColumn get tdeeReason => text()();
  RealColumn get bmr => real()();
  RealColumn get targetKcal => real()();
  RealColumn get proteinG => real()();
  RealColumn get fatG => real()();
  RealColumn get carbsG => real()();
  RealColumn get fiberG => real()();
  RealColumn get floorKcal => real()();
  TextColumn get driftState => text()();
  TextColumn get driftReason => text()();
  IntColumn get stepGoal => integer()();
  IntColumn get checkInDate => integer().nullable()();
  TextColumn get extrasJson => text().withDefault(const Constant('{}'))();

  @override
  Set<Column<Object>> get primaryKey => {date};
}

@DataClassName('CaptureBatch')
class CaptureBatches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get rawText => text()();
  TextColumn get parsedJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  /// parsed | saved | failed | discarded
  TextColumn get result => text()();
  IntColumn get itemCount => integer().withDefault(const Constant(0))();
}

@DataClassName('HealthSyncStateRow')
class HealthSyncStates extends Table {
  TextColumn get dataType => text()();
  TextColumn get anchor => text().nullable()();
  DateTimeColumn get lastSyncAt => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('never'))();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {dataType};
}

class ReminderStats extends Table {
  TextColumn get type => text()();
  IntColumn get consecutiveIgnores => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastFiredAt => dateTime().nullable()();
  DateTimeColumn get lastOpenedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {type};
}

/// What the user changed on a captured item, so the next capture of the same
/// thing can suggest it (v2).
class FoodCorrections extends Table {
  /// Normalised captured name.
  TextColumn get nameKey => text()();

  /// Name the user gave it, when changed.
  TextColumn get rename => text().nullable()();

  /// Verified or own food it was swapped for.
  IntColumn get foodId => integer().nullable().references(Foods, #id, onDelete: KeyAction.setNull)();

  /// User's grams divided by the estimate, when changed.
  RealColumn get gramsRatio => real().nullable()();
  IntColumn get uses => integer().withDefault(const Constant(1))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {nameKey};
}

/// Shop purchases (v2). Coins themselves are derived by replaying the game;
/// only spending is stored.
class Purchases extends Table {
  TextColumn get itemId => text()();
  IntColumn get price => integer()();
  DateTimeColumn get boughtAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {itemId};
}

/// Imported Health samples the user removed; never import them again (v2).
class IgnoredSamples extends Table {
  TextColumn get uuid => text()();

  @override
  Set<Column<Object>> get primaryKey => {uuid};
}

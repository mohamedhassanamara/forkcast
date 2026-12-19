import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:forkcast/data/db/tables.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    UserProfiles,
    Nutrients,
    Foods,
    FoodNutrients,
    FoodPortions,
    Recipes,
    RecipeIngredients,
    MealTemplates,
    MealTemplateItems,
    LogEntries,
    HealthOutbox,
    DayStatuses,
    WeightEntries,
    StepsHourly,
    StepIntervals,
    HealthDaily,
    Workouts,
    Quests,
    XpEvents,
    Achievements,
    RankStates,
    StreakStates,
    EngineSnapshots,
    CaptureBatches,
    HealthSyncStates,
    ReminderStats,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'forkcast'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await createSearchIndex();
          await _indexes();
          await seedNutrients();
        },
        onUpgrade: (m, from, to) async {
          // Schema v1 is the first version. Future versions add steps here,
          // e.g. `if (from < 2) await m.addColumn(foods, foods.someColumn);`
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _indexes() async {
    await customStatement('CREATE INDEX IF NOT EXISTS idx_log_date ON log_entries(date)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_log_food ON log_entries(food_id)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_weight_at ON weight_entries(at)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_quest_date ON quests(date)');
  }

  /// FTS5 index over food names, kept in sync with triggers.
  Future<void> createSearchIndex() async {
    await customStatement(
      "CREATE VIRTUAL TABLE IF NOT EXISTS food_fts USING fts5(name, description, content='foods', content_rowid='id', tokenize='unicode61 remove_diacritics 2')",
    );
    await customStatement('''
CREATE TRIGGER IF NOT EXISTS foods_ai AFTER INSERT ON foods BEGIN
  INSERT INTO food_fts(rowid, name, description) VALUES (new.id, new.name, coalesce(new.description, ''));
END''');
    await customStatement('''
CREATE TRIGGER IF NOT EXISTS foods_ad AFTER DELETE ON foods BEGIN
  INSERT INTO food_fts(food_fts, rowid, name, description) VALUES ('delete', old.id, old.name, coalesce(old.description, ''));
END''');
    await customStatement('''
CREATE TRIGGER IF NOT EXISTS foods_au AFTER UPDATE ON foods BEGIN
  INSERT INTO food_fts(food_fts, rowid, name, description) VALUES ('delete', old.id, old.name, coalesce(old.description, ''));
  INSERT INTO food_fts(rowid, name, description) VALUES (new.id, new.name, coalesce(new.description, ''));
END''');
  }

  Future<void> seedNutrients() async {
    await batch((b) {
      b.insertAll(
        nutrients,
        [
          for (final n in NutrientCatalog.all)
            NutrientsCompanion.insert(
              key: n.key,
              name: n.name,
              unit: n.unit.symbol,
              category: n.category.name,
              sortOrder: n.order,
            ),
        ],
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  /// Delete every user row (keeps the seeded nutrient catalog), children
  /// first so foreign keys hold. Verified foods are re-seeded by the caller.
  Future<void> wipe() async {
    await transaction(() async {
      for (final t in allTables.toList().reversed) {
        if (t is Nutrients) continue;
        await delete(t).go();
      }
      await customStatement("INSERT INTO food_fts(food_fts) VALUES('rebuild')");
    });
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:forkcast/data/db/tables.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:path_provider/path_provider.dart';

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
    WaterEntries,
    Supplements,
    SupplementEntries,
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
    FoodCorrections,
    Purchases,
    IgnoredSamples,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e, {this.writeBackup});

  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'forkcast'), writeBackup: _writeBackupFile);

  /// Stores the automatic backup taken before a schema change. If it throws,
  /// the upgrade stops before touching anything.
  final Future<void> Function(int fromVersion, String json)? writeBackup;

  /// Folder of the automatic backups, inside the app's documents.
  static Future<Directory> backupFolder() async => Directory('${(await getApplicationDocumentsDirectory()).path}/Backups');

  static Future<void> _writeBackupFile(int from, String json) async {
    final dir = await backupFolder();
    await dir.create(recursive: true);
    final stamp = DateTime.now().toIso8601String().split('.').first.replaceAll(':', '-');
    await File('${dir.path}/forkcast-before-update-v$from-$stamp.json').writeAsString(json, flush: true);
  }

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await createSearchIndex();
          await _indexes();
          await seedNutrients();
        },
        onUpgrade: (m, from, to) async {
          await writeBackup?.call(from, await dumpTables(from));
          await transaction(() async {
            if (from < 2) {
              await m.addColumn(weightEntries, weightEntries.bodyFatUuid);
              await m.createTable(foodCorrections);
              await m.createTable(purchases);
              await m.createTable(ignoredSamples);
              await fixSeparateFibreCarbs();
              await renameStandIns();
            }
            if (from < 3) {
              await m.createTable(waterEntries);
              await m.addColumn(userProfiles, userProfiles.waterTargetMl);
              await m.addColumn(userProfiles, userProfiles.waterGlassMl);
              await m.addColumn(userProfiles, userProfiles.waterReminderMinutes);
              await _waterIndex();
            }
            if (from < 4) {
              await m.createTable(supplements);
              await m.createTable(supplementEntries);
              await _supplementIndex();
            }
            if (from < 5) await m.addColumn(foods, foods.icon);
          });
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Every table that exists right now as a Forkcast backup document. Reads
  /// the schema from the file itself, so it also works before an upgrade.
  Future<String> dumpTables(int version) async {
    final names = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' AND name NOT LIKE 'food_fts%'",
    ).get();
    return jsonEncode({
      'schema': 'forkcast.backup.v1',
      'schemaVersion': version,
      'exportedAt': DateTime.now().toIso8601String(),
      'tables': {
        for (final n in names)
          n.read<String>('name'): [for (final r in await customSelect('SELECT * FROM "${n.read<String>('name')}"').get()) r.data],
      },
    });
  }

  /// v1 stored label carbohydrate as typed. More fibre than carbohydrate can
  /// only be a European label, so those foods get their total. Verified foods
  /// and logged meals are not touched.
  Future<void> fixSeparateFibreCarbs() => customStatement('''
UPDATE food_nutrients SET amount = amount + (
  SELECT f.amount FROM food_nutrients f WHERE f.food_id = food_nutrients.food_id AND f.nutrient_key = 'fiber_g')
WHERE nutrient_key = 'carbs_g'
  AND food_id IN (SELECT id FROM foods WHERE verified = 0)
  AND amount < (SELECT f.amount FROM food_nutrients f WHERE f.food_id = food_nutrients.food_id AND f.nutrient_key = 'fiber_g')''');

  /// Bundled foods that stand in for another one now say so plainly. Only the
  /// name in the food database changes; logged meals keep theirs.
  Future<void> renameStandIns() async {
    for (final MapEntry(key: old, value: name) in _standIns.entries) {
      await customStatement('UPDATE foods SET name = ? WHERE name = ? AND verified = 1', [name, old]);
    }
  }

  static const _standIns = {
    'Halloumi-style (Provolone proxy)': 'Provolone (closest to halloumi)',
    'Date syrup (molasses proxy)': 'Molasses (closest to date syrup)',
    'Shawarma-style chicken wrap proxy (chicken sandwich)': 'Chicken sandwich (closest to a shawarma wrap)',
    'Baklava proxy (pastry, puff)': 'Puff pastry (closest to baklava)',
    'Chicken breast, grilled (stewed proxy)': 'Chicken breast, stewed',
  };

  Future<void> _indexes() async {
    await customStatement('CREATE INDEX IF NOT EXISTS idx_log_date ON log_entries(date)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_log_food ON log_entries(food_id)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_weight_at ON weight_entries(at)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_quest_date ON quests(date)');
    await _waterIndex();
    await _supplementIndex();
  }

  Future<void> _waterIndex() => customStatement('CREATE INDEX IF NOT EXISTS idx_water_at ON water_entries(at)');

  Future<void> _supplementIndex() => customStatement('CREATE INDEX IF NOT EXISTS idx_supplement_date ON supplement_entries(date)');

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
  /// The copies made before an upgrade. Part of "Delete all data".
  static Future<void> deleteBackups([Directory? folder]) async {
    final dir = folder ?? await backupFolder();
    if (dir.existsSync()) await dir.delete(recursive: true);
  }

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

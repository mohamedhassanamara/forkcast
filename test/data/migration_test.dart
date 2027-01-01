import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/supplement_repository.dart';
import 'package:forkcast/data/services/backup_service.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

import '../helpers.dart';

/// Builds a database exactly as version 1 of the app left it.
void _v1(CommonDatabase raw) {
  if (raw.userVersion != 0) return;
  File('test/fixtures/schema_v1.sql').readAsStringSync().split(';\n--\n').forEach(raw.execute);
  raw
    ..execute("INSERT INTO foods (id, name, source, verified, created_at) VALUES (1, 'Rye crispbread', 'custom', 0, 1760000000), (2, 'Lentils', 'usda', 1, 1760000000), (3, 'Oat bar', 'ai_capture', 0, 1760000000)")
    ..execute("INSERT INTO food_nutrients (food_id, nutrient_key, amount) VALUES (1, 'carbs_g', 10), (1, 'fiber_g', 15), (1, 'iron_mg', NULL), (2, 'carbs_g', 5), (2, 'fiber_g', 8), (3, 'carbs_g', 60), (3, 'fiber_g', 7)")
    ..execute("INSERT INTO log_entries (id, date, slot, eaten_at, logged_at, food_id, name, grams, nutrients_json) VALUES (7, 20261110, 'lunch', 1762776000, 1762776000, 1, 'Rye crispbread', 50, '{\"energy_kcal\":160.0,\"carbs_g\":5.0,\"fiber_g\":7.5,\"iron_mg\":null}')")
    ..execute("INSERT INTO weight_entries (at, kg, body_fat_pct, source, health_uuid) VALUES (1762750000, 91.35, 22.5, 'manual', 'WEIGHT:abc')")
    ..userVersion = 1;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('v1 → latest keeps every row, writes a backup first and fixes only own foods', () async {
    final backups = <String>[];
    final db = AppDatabase(NativeDatabase.memory(setup: _v1), writeBackup: (from, json) async {
      expect(from, 1);
      backups.add(json);
    });
    final entry = (await LogRepository(db).get(7))!;
    expect(entry.date, 20261110);
    expect(entry.grams, 50);
    expect(entry.nutrientsJson, '{"energy_kcal":160.0,"carbs_g":5.0,"fiber_g":7.5,"iron_mg":null}', reason: 'logged meals are never rewritten');
    final w = await db.select(db.weightEntries).getSingle();
    expect((w.kg, w.bodyFatPct, w.healthUuid, w.bodyFatUuid), (91.35, 22.5, 'WEIGHT:abc', null));

    final foods = FoodRepository(db);
    expect((await foods.per100(1))['carbs_g'], 25);
    expect((await foods.per100(1))['iron_mg'], isNull);
    expect((await foods.per100(2))['carbs_g'], 5, reason: 'verified foods are untouched');
    expect((await foods.per100(3))['carbs_g'], 60);

    expect(await foods.pickedIcons(), isEmpty);
    await foods.updateFood(3, name: 'Oat bar', per100: await foods.per100(3), icon: 'cookie');
    expect(await foods.pickedIcons(), {3: 'cookie'});
    expect(await db.select(db.waterEntries).get(), isEmpty);
    expect(await db.select(db.supplementEntries).get(), isEmpty);
    expect(await db.select(db.purchases).get(), isEmpty);
    expect(await db.select(db.foodCorrections).get(), isEmpty);
    expect(await db.select(db.ignoredSamples).get(), isEmpty);

    // The backup holds the untouched v1 data and restores into v2.
    final doc = jsonDecode(backups.single) as Map<String, dynamic>;
    expect(doc['schemaVersion'], 1);
    final rows = ((doc['tables'] as Map)['food_nutrients'] as List).cast<Map<String, dynamic>>();
    expect(rows.firstWhere((r) => r['food_id'] == 1 && r['nutrient_key'] == 'carbs_g')['amount'], 10);
    final fresh = memoryDb();
    await BackupService(fresh).import(backups.single);
    expect((await LogRepository(fresh).get(7))!.nutrientsJson, entry.nutrientsJson);
    expect((await FoodRepository(fresh).per100(1))['carbs_g'], 25);
    await fresh.close();
    await db.close();
  });

  test('v2 → latest keeps the profile and weigh-ins, adds water and supplements', () async {
    final db = AppDatabase(
      NativeDatabase.memory(setup: (raw) {
        if (raw.userVersion != 0) return;
        _v1(raw);
        raw
          ..execute('ALTER TABLE weight_entries ADD COLUMN body_fat_uuid TEXT NULL')
          ..execute('CREATE TABLE food_corrections (name_key TEXT NOT NULL, rename TEXT NULL, food_id INTEGER NULL, grams_ratio REAL NULL, uses INTEGER NOT NULL DEFAULT 1, updated_at INTEGER NOT NULL, PRIMARY KEY (name_key))')
          ..execute('CREATE TABLE purchases (item_id TEXT NOT NULL, price INTEGER NOT NULL, bought_at INTEGER NOT NULL, PRIMARY KEY (item_id))')
          ..execute('CREATE TABLE ignored_samples (uuid TEXT NOT NULL, PRIMARY KEY (uuid))')
          ..execute("INSERT INTO user_profiles (id, sex, birth_date, height_cm, activity_level, goal_type, goal_rate_kg_week, start_weight_kg, health_enabled, created_at) VALUES (1, 'male', 673833600, 180, 'moderate', 'lose', 0.5, 92, 1, 1760000000)")
          ..userVersion = 2;
      }),
      writeBackup: (from, _) async => expect(from, 2),
    );
    final p = await db.select(db.userProfiles).getSingle();
    expect((p.startWeightKg, p.healthEnabled), (92, true));
    expect((p.waterTargetMl, p.waterGlassMl, p.waterReminderMinutes), (null, 250, 120));
    expect((await db.select(db.weightEntries).getSingle()).kg, 91.35);
    await db.into(db.waterEntries).insert(WaterEntriesCompanion.insert(at: DateTime(2026, 12, 29, 8), ml: 250));
    expect(await db.select(db.waterEntries).get(), hasLength(1));
    final pills = SupplementRepository(db);
    await pills.take((await pills.get(await pills.create('D3', {'vitamin_d_mcg': 25}, now: DateTime(2026, 12, 29))))!, DateTime(2026, 12, 29, 8));
    expect((await LogRepository(db).summary(DateTime(2026, 12, 29))).totals.get('vitamin_d_mcg'), 25);
    await db.close();
  });

  test('stand-in foods get plain names; own foods and logged meals keep theirs', () async {
    final db = memoryDb();
    const old = 'Baklava proxy (pastry, puff)';
    for (final (id, verified) in [(901, 1), (902, 0)]) {
      await db.customStatement("INSERT INTO foods (id, name, source, verified, created_at) VALUES ($id, '$old', 'usda', $verified, 0)");
    }
    await db.renameStandIns();
    final names = {for (final f in await db.select(db.foods).get()) f.id: f.name};
    expect(names[901], 'Puff pastry (closest to baklava)');
    expect(names[902], old);
    await db.close();
  });

  test('when the backup cannot be written, nothing is changed', () async {
    CommonDatabase? raw;
    final db = AppDatabase(
      NativeDatabase.memory(setup: (r) {
        raw = r;
        _v1(r);
      }),
      writeBackup: (_, _) async => throw const FileSystemException('disk full'),
    );
    await expectLater(db.select(db.foods).get(), throwsA(anything));
    expect(raw!.userVersion, 1);
    expect(raw!.select("SELECT amount FROM food_nutrients WHERE food_id = 1 AND nutrient_key = 'carbs_g'").single['amount'], 10);
    expect(raw!.select("SELECT count(*) AS n FROM sqlite_master WHERE name = 'purchases'").single['n'], 0);
  });

  test('"Delete all data" also removes the backups made before an upgrade', () async {
    final docs = Directory.systemTemp.createTempSync('fc_docs');
    addTearDown(() => docs.deleteSync(recursive: true));
    final folder = Directory('${docs.path}/Backups')..createSync();
    File('${folder.path}/forkcast-before-update-v1.json').writeAsStringSync('{}');
    final other = File('${docs.path}/exported.json')..writeAsStringSync('{}');
    await AppDatabase.deleteBackups(folder);
    expect(folder.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
    await AppDatabase.deleteBackups(folder); // nothing there: no error
  });
}

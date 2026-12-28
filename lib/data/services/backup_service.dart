import 'dart:convert';

import 'package:forkcast/data/db/database.dart';

/// Full JSON backup of every table (raw SQL rows, so it is exact for the
/// schema version it came from).
class BackupService {
  BackupService(this.db);
  final AppDatabase db;

  static const schema = 'forkcast.backup.v1';

  Future<String> export() => db.dumpTables(db.schemaVersion);

  /// Replace all data with the backup. Throws [FormatException] for files
  /// that are not Forkcast backups.
  Future<Map<String, int>> import(String json) async {
    final doc = jsonDecode(json);
    if (doc is! Map<String, dynamic> || doc['schema'] != schema) {
      throw const FormatException('This file is not a Forkcast backup.');
    }
    final version = doc['schemaVersion'] as int? ?? 1;
    if (version > db.schemaVersion) {
      throw FormatException('Backup is from a newer app version (schema $version).');
    }
    final tables = (doc['tables'] as Map<String, dynamic>).cast<String, List<dynamic>>();
    final counts = <String, int>{};
    // One transaction: a damaged file rolls back and the current data stays.
    await db.transaction(() async {
      await db.wipeAll();
      for (final t in db.allTables) {
        final rows = tables[t.actualTableName];
        if (rows == null) continue;
        final known = t.$columns.map((c) => c.name).toSet();
        for (final raw in rows.cast<Map<String, dynamic>>()) {
          final cols = raw.keys.where(known.contains).toList();
          if (cols.isEmpty) continue;
          final placeholders = List.filled(cols.length, '?').join(', ');
          await db.customStatement(
            'INSERT OR REPLACE INTO "${t.actualTableName}" (${cols.map((c) => '"$c"').join(', ')}) VALUES ($placeholders)',
            [for (final c in cols) raw[c]],
          );
        }
        counts[t.actualTableName] = rows.length;
      }
      if (version < 2) {
        await db.fixSeparateFibreCarbs();
        await db.renameStandIns();
      }
      await db.customStatement("INSERT INTO food_fts(food_fts) VALUES('rebuild')");
    });
    return counts;
  }
}

extension WipeAll on AppDatabase {
  /// Delete every row of every table, children first.
  Future<void> wipeAll() async {
    await transaction(() async {
      for (final t in allTables.toList().reversed) {
        await delete(t).go();
      }
      await customStatement("INSERT INTO food_fts(food_fts) VALUES('rebuild')");
    });
  }
}

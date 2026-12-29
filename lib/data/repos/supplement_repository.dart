import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';

extension SupplementX on Supplement {
  /// Per dose.
  NutrientMap get nutrients => decodeNutrients(nutrientsJson);
}

extension SupplementEntryX on SupplementEntry {
  NutrientMap get nutrients => decodeNutrients(nutrientsJson);
}

class SupplementRepository {
  SupplementRepository(this.db, {this.onTaken, this.onSamplesRemoved});
  final AppDatabase db;
  final Future<void> Function(int entryId)? onTaken;
  final Future<void> Function(List<String> uuids)? onSamplesRemoved;

  Future<List<Supplement>> all() => (db.select(db.supplements)
        ..where((s) => s.archived.equals(false))
        ..orderBy([(s) => OrderingTerm(expression: s.name.lower()), (s) => OrderingTerm(expression: s.id)]))
      .get();

  Future<Supplement?> get(int id) => (db.select(db.supplements)..where((s) => s.id.equals(id))).getSingleOrNull();

  Future<int> create(String name, NutrientMap perDose, {required DateTime now}) =>
      db.into(db.supplements).insert(SupplementsCompanion.insert(name: name, nutrientsJson: encodeNutrients(perDose), createdAt: now));

  /// Doses already taken keep what they had.
  Future<void> update(int id, String name, NutrientMap perDose) =>
      (db.update(db.supplements)..where((s) => s.id.equals(id))).write(SupplementsCompanion(name: Value(name), nutrientsJson: Value(encodeNutrients(perDose))));

  /// Off the list or back on it; the days it was taken stay as they are.
  Future<void> setArchived(int id, {required bool archived}) =>
      (db.update(db.supplements)..where((s) => s.id.equals(id))).write(SupplementsCompanion(archived: Value(archived)));

  Future<int> take(Supplement s, DateTime at) async {
    final id = await db.into(db.supplementEntries).insert(SupplementEntriesCompanion.insert(
          date: dateKey(at),
          at: at,
          supplementId: Value(s.id),
          name: s.name,
          nutrientsJson: s.nutrientsJson,
        ));
    await onTaken?.call(id);
    return id;
  }

  /// Takes one dose back, in Apple Health too.
  Future<void> remove(int entryId) async {
    // Read and delete together: a Health write may land in between.
    final uuids = await db.transaction(() async {
      final e = await (db.select(db.supplementEntries)..where((x) => x.id.equals(entryId))).getSingleOrNull();
      await (db.delete(db.supplementEntries)..where((x) => x.id.equals(entryId))).go();
      return e == null ? const <String>[] : (jsonDecode(e.healthUuidsJson) as List<dynamic>).cast<String>();
    });
    if (uuids.isNotEmpty) await onSamplesRemoved?.call(uuids);
  }
}

import 'package:drift/drift.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/domain/engine/dates.dart';

class WaterRepository {
  WaterRepository(this.db, {this.onWritten, this.onSamplesRemoved});
  final AppDatabase db;
  final Future<void> Function(int waterId)? onWritten;
  final Future<void> Function(List<String> uuids)? onSamplesRemoved;

  Future<int> add(DateTime at, int ml) async {
    final id = await db.into(db.waterEntries).insert(WaterEntriesCompanion.insert(at: at, ml: ml));
    await onWritten?.call(id);
    return id;
  }

  /// That day's drinks, oldest first.
  Future<List<WaterEntry>> forDay(DateTime day) {
    final from = dayOf(day);
    return (db.select(db.waterEntries)
          ..where((w) => w.at.isBiggerOrEqualValue(from) & w.at.isSmallerThanValue(addDays(from, 1)))
          ..orderBy([(w) => OrderingTerm(expression: w.at), (w) => OrderingTerm(expression: w.id)]))
        .get();
  }

  /// Takes back the last drink of [day], in Apple Health too.
  Future<void> removeLast(DateTime day) async {
    final last = (await forDay(day)).lastOrNull;
    if (last == null) return;
    // Read and delete together: a Health write may land in between.
    final uuid = await db.transaction(() async {
      final w = await (db.select(db.waterEntries)..where((x) => x.id.equals(last.id))).getSingleOrNull();
      await (db.delete(db.waterEntries)..where((x) => x.id.equals(last.id))).go();
      return w?.healthUuid;
    });
    if (uuid != null) await onSamplesRemoved?.call([uuid]);
  }
}

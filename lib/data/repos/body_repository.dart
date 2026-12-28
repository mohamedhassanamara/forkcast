import 'package:drift/drift.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/domain/engine/dates.dart';

class BodyRepository {
  BodyRepository(this.db, {this.onWeightWritten, this.onSamplesRemoved});
  final AppDatabase db;
  final Future<void> Function(int weightId)? onWeightWritten;
  final Future<void> Function(List<String> uuids)? onSamplesRemoved;

  Future<int> addWeight(DateTime at, double kg, {double? bodyFatPct}) async {
    final id = await db.into(db.weightEntries).insert(WeightEntriesCompanion.insert(
          at: at,
          kg: kg,
          bodyFatPct: Value(bodyFatPct),
          source: 'manual',
        ));
    await onWeightWritten?.call(id);
    return id;
  }

  Future<void> deleteWeight(int id) async {
    final w = await (db.select(db.weightEntries)..where((x) => x.id.equals(id))).getSingleOrNull();
    if (w == null) return;
    final samples = [?w.healthUuid, ?w.bodyFatUuid];
    if (w.source == 'manual' && samples.isNotEmpty) await onSamplesRemoved?.call(samples);
    await (db.delete(db.weightEntries)..where((x) => x.id.equals(id))).go();
  }

  Future<List<WeightEntry>> weights({DateTime? from}) => (db.select(db.weightEntries)
        ..where((w) => from == null ? const Constant(true) : w.at.isBiggerOrEqualValue(from))
        ..orderBy([(w) => OrderingTerm(expression: w.at, mode: OrderingMode.desc)]))
      .get();

  Future<bool> weighedOn(DateTime day) async {
    final from = dayOf(day);
    final rows = await (db.select(db.weightEntries)
          ..where((w) => w.at.isBiggerOrEqualValue(from) & w.at.isSmallerThanValue(addDays(from, 1))))
        .get();
    return rows.isNotEmpty;
  }

  Future<Map<int, int>> dailySteps(DateTime from, DateTime to) async {
    final rows = await (db.select(db.stepsHourly)..where((h) => h.date.isBetweenValues(dateKey(from), dateKey(to)))).get();
    final out = <int, int>{};
    for (final r in rows) {
      out[r.date] = (out[r.date] ?? 0) + r.steps;
    }
    return out;
  }
}

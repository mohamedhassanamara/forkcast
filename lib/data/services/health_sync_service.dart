import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/health/health_rules.dart';

class HealthSyncResult {
  const HealthSyncResult({this.written = 0, this.deleted = 0, this.failed = 0, this.weightsImported = 0, this.mealsImported = 0, this.error});
  final int written;
  final int deleted;
  final int failed;
  final int weightsImported;
  final int mealsImported;
  final String? error;
}

/// Two-way Apple Health sync with an outbox so nothing is lost offline.
class HealthSyncService {
  HealthSyncService(this.db, this.gateway);

  final AppDatabase db;
  HealthGateway gateway;
  static const maxAttempts = 20;

  Future<bool> _enabled() async {
    final p = await (db.select(db.userProfiles)..where((x) => x.id.equals(1))).getSingleOrNull();
    return p != null && p.healthEnabled;
  }

  Future<bool> _writeNutrition() async {
    final p = await (db.select(db.userProfiles)..where((x) => x.id.equals(1))).getSingleOrNull();
    return p != null && p.healthEnabled && p.healthWriteNutrition;
  }

  // -------------------------------------------------------------------------
  // Outbox
  // -------------------------------------------------------------------------

  /// Called by [LogRepository] after each write.
  Future<void> enqueueLog(int entryId, String op) async {
    final e = await (db.select(db.logEntries)..where((x) => x.id.equals(entryId))).getSingleOrNull();
    final uuids = e?.healthUuidsJson ?? '[]';
    await db.into(db.healthOutbox).insert(HealthOutboxCompanion.insert(
          op: op == 'delete' ? 'delete_log' : 'upsert_log',
          entityId: Value(entryId),
          payloadJson: Value(jsonEncode({'uuids': jsonDecode(uuids)})),
          createdAt: DateTime.now(),
        ));
  }

  Future<void> enqueueWeight(int weightId) => db.into(db.healthOutbox).insert(HealthOutboxCompanion.insert(
        op: 'write_weight',
        entityId: Value(weightId),
        createdAt: DateTime.now(),
      ));

  Future<void> enqueueWater(int waterId) => db.into(db.healthOutbox).insert(HealthOutboxCompanion.insert(
        op: 'write_water',
        entityId: Value(waterId),
        createdAt: DateTime.now(),
      ));

  Future<void> enqueueSupplement(int entryId) => db.into(db.healthOutbox).insert(HealthOutboxCompanion.insert(
        op: 'write_supplement',
        entityId: Value(entryId),
        createdAt: DateTime.now(),
      ));

  Future<void> enqueueDeleteSamples(List<String> uuids) => db.into(db.healthOutbox).insert(HealthOutboxCompanion.insert(
        op: 'delete_samples',
        payloadJson: Value(jsonEncode({'uuids': uuids})),
        createdAt: DateTime.now(),
      ));

  Future<int> pendingCount() async {
    final c = db.healthOutbox.id.count();
    return (await (db.selectOnly(db.healthOutbox)..addColumns([c])).getSingle()).read(c) ?? 0;
  }

  /// Process the outbox in order. Failed items stay with an error and are
  /// retried on the next call (app foreground, after a log, pull-to-refresh).
  /// Overlapping calls join the running flush, which then goes round once
  /// more: two at a time would write the same meal twice.
  Future<HealthSyncResult> flush() {
    if (_flushing != null) {
      _again = true;
      return _flushing!;
    }
    return _flushing = _flushAll().whenComplete(() => _flushing = null);
  }

  Future<HealthSyncResult>? _flushing;
  bool _again = false;

  Future<HealthSyncResult> _flushAll() async {
    var r = const HealthSyncResult();
    do {
      _again = false;
      final x = await _flushOnce();
      r = HealthSyncResult(written: r.written + x.written, deleted: r.deleted + x.deleted, failed: x.failed);
    } while (_again);
    return r;
  }

  Future<HealthSyncResult> _flushOnce() async {
    if (!await _enabled() || !await gateway.isAvailable()) return const HealthSyncResult();
    final writeNutrition = await _writeNutrition();
    final items = await (db.select(db.healthOutbox)..orderBy([(o) => OrderingTerm(expression: o.id)])).get();
    var written = 0;
    var deleted = 0;
    var failed = 0;
    for (final item in items) {
      try {
        switch (item.op) {
          case 'upsert_log':
            final e = await (db.select(db.logEntries)..where((x) => x.id.equals(item.entityId!))).getSingleOrNull();
            if (e == null) break; // deleted later; its delete op handles samples
            final old = (jsonDecode(e.healthUuidsJson) as List<dynamic>).cast<String>();
            if (old.isNotEmpty) {
              await gateway.deleteSamples(old);
              deleted += old.length;
              await _setLogState(e.id, 'pending', const []);
            }
            if (!writeNutrition) {
              await _setLogState(e.id, 'disabled', const []);
              break;
            }
            final ids = await gateway.writeNutrition(at: e.eatenAt, name: e.name, nutrients: e.nutrients);
            written += ids.length;
            // Deleted while we were writing: take the samples back out.
            if (await _setLogState(e.id, 'synced', ids) == 0) await gateway.deleteSamples(ids);
          case 'delete_log':
          case 'delete_samples':
            final payload = jsonDecode(item.payloadJson) as Map<String, dynamic>;
            final uuids = ((payload['uuids'] as List<dynamic>?) ?? const []).cast<String>();
            // A pending upsert may have written samples since enqueue.
            final live = item.entityId == null
                ? null
                : await (db.select(db.logEntries)..where((x) => x.id.equals(item.entityId!))).getSingleOrNull();
            final all = {...uuids, ...?live == null ? null : (jsonDecode(live.healthUuidsJson) as List<dynamic>).cast<String>()}.toList();
            if (all.isNotEmpty) {
              await gateway.deleteSamples(all);
              deleted += all.length;
            }
          case 'write_weight':
            final w = await (db.select(db.weightEntries)..where((x) => x.id.equals(item.entityId!))).getSingleOrNull();
            if (w == null || w.source != 'manual') break;
            await gateway.deleteSamples([?w.healthUuid, ?w.bodyFatUuid]);
            final id = await gateway.writeWeight(w.at, w.kg);
            final fatId = w.bodyFatPct == null ? null : await gateway.writeBodyFat(w.at, w.bodyFatPct!);
            final kept = await (db.update(db.weightEntries)..where((x) => x.id.equals(w.id)))
                .write(WeightEntriesCompanion(healthUuid: Value(id), bodyFatUuid: Value(fatId), healthSyncState: const Value('synced')));
            if (kept == 0) await gateway.deleteSamples([?id, ?fatId]);
            written++;
          case 'write_water':
            final w = await (db.select(db.waterEntries)..where((x) => x.id.equals(item.entityId!))).getSingleOrNull();
            if (w == null || w.healthUuid != null || !writeNutrition) break;
            final id = await gateway.writeWater(w.at, w.ml);
            if (id == null) break; // not allowed in Apple Health
            final kept = await (db.update(db.waterEntries)..where((x) => x.id.equals(w.id))).write(WaterEntriesCompanion(healthUuid: Value(id)));
            if (kept == 0) await gateway.deleteSamples([id]);
            written++;
          case 'write_supplement':
            final s = await (db.select(db.supplementEntries)..where((x) => x.id.equals(item.entityId!))).getSingleOrNull();
            if (s == null || s.healthUuidsJson != '[]' || !writeNutrition) break;
            final ids = await gateway.writeNutrition(at: s.at, name: s.name, nutrients: decodeNutrients(s.nutrientsJson));
            final kept = await (db.update(db.supplementEntries)..where((x) => x.id.equals(s.id))).write(SupplementEntriesCompanion(healthUuidsJson: Value(jsonEncode(ids))));
            if (kept == 0) await gateway.deleteSamples(ids);
            written += ids.length;
        }
        await (db.delete(db.healthOutbox)..where((o) => o.id.equals(item.id))).go();
      } on Object catch (err) {
        failed++;
        final attempts = item.attempts + 1;
        if (attempts >= maxAttempts) {
          await (db.delete(db.healthOutbox)..where((o) => o.id.equals(item.id))).go();
          if (item.op == 'upsert_log' && item.entityId != null) await _setLogState(item.entityId!, 'failed', null);
        } else {
          await (db.update(db.healthOutbox)..where((o) => o.id.equals(item.id)))
              .write(HealthOutboxCompanion(attempts: Value(attempts), lastError: Value(err.toString())));
        }
      }
    }
    await _mark('write', failed == 0 ? 'ok' : 'retrying', failed == 0 ? null : '$failed item(s) will retry');
    return HealthSyncResult(written: written, deleted: deleted, failed: failed);
  }

  /// Returns the number of rows updated (0 when the entry is gone).
  Future<int> _setLogState(int id, String state, List<String>? uuids) =>
      (db.update(db.logEntries)..where((x) => x.id.equals(id))).write(LogEntriesCompanion(
            healthSyncState: Value(state),
            healthUuidsJson: uuids == null ? const Value.absent() : Value(jsonEncode(uuids)),
          ));

  // -------------------------------------------------------------------------
  // Reads
  // -------------------------------------------------------------------------

  Future<DateTime> _since(String type, DateTime now, int days) async {
    final s = await (db.select(db.healthSyncStates)..where((x) => x.dataType.equals(type))).getSingleOrNull();
    final full = addDays(dayOf(now), -days);
    if (s?.anchor == null) return full;
    // Re-read a day of overlap to catch late-arriving samples.
    final a = DateTime.tryParse(s!.anchor!);
    if (a == null) return full;
    final since = addDays(dayOf(a), -1);
    return since.isBefore(full) ? full : since;
  }

  Future<void> _mark(String type, String status, String? error, {DateTime? anchor}) =>
      db.into(db.healthSyncStates).insertOnConflictUpdate(HealthSyncStatesCompanion.insert(
            dataType: type,
            anchor: Value(anchor?.toIso8601String()),
            lastSyncAt: Value(DateTime.now()),
            status: Value(status),
            lastError: Value(error),
          ));

  /// Import everything the engine uses. [fullDays] forces a re-read window
  /// (e.g. "Resync last 30 days").
  /// Calls queue up behind each other so nothing is imported twice.
  Future<HealthSyncResult> syncIn({DateTime? now, int? fullDays}) {
    final run = _reading.then((_) => _syncIn(now: now, fullDays: fullDays));
    _reading = run.then((_) {}, onError: (Object _) {});
    return run;
  }

  Future<void> _reading = Future.value();

  Future<HealthSyncResult> _syncIn({DateTime? now, int? fullDays}) async {
    if (!await _enabled() || !await gateway.isAvailable()) return const HealthSyncResult();
    final t = now ?? DateTime.now();
    final profile = await ProfileRepository(db).get();
    var weightsImported = 0;
    var mealsImported = 0;

    Future<DateTime> since(String type, int days) async => fullDays != null ? addDays(dayOf(t), -fullDays) : _since(type, t, days);

    Future<void> guard(String type, Future<void> Function() f) async {
      try {
        await f();
        await _mark(type, 'ok', null, anchor: t);
      } on Object catch (e) {
        await _mark(type, 'error', e.toString());
      }
    }

    await guard('weight', () async {
      final from = await since('weight', 60);
      final readings = await gateway.readWeights(from, t);
      final existingRows = await (db.select(db.weightEntries)..where((w) => w.at.isBiggerOrEqualValue(addDays(from, -1)))).get();
      final existing = [for (final w in existingRows) WeightReading(at: w.at, kg: w.kg, uuid: w.healthUuid)];
      final fresh = HealthRules.newWeights(fromHealth: readings, existing: existing, ownSourceId: gateway.ownSourceId);
      for (final r in fresh) {
        await db.into(db.weightEntries).insert(WeightEntriesCompanion.insert(
              at: r.at,
              kg: r.kg,
              source: 'health',
              healthUuid: Value(r.uuid),
              healthSyncState: const Value('external'),
            ));
      }
      weightsImported = fresh.length;
    });

    await guard('steps', () async {
      final from = await since('steps', 28);
      final hourly = await gateway.readHourlySteps(from, t);
      await db.batch((b) => b.insertAll(
            db.stepsHourly,
            [for (final h in hourly) StepsHourlyCompanion.insert(date: dateKey(h.day), hour: h.hour, steps: h.steps)],
            mode: InsertMode.insertOrReplace,
          ));
      final recent = addDays(dayOf(t), -2);
      final samples = await gateway.readStepSamples(recent, t);
      await (db.delete(db.stepIntervals)..where((s) => s.start.isSmallerThanValue(addDays(dayOf(t), -7)))).go();
      await db.batch((b) => b.insertAll(
            db.stepIntervals,
            [for (final s in samples) StepIntervalsCompanion.insert(start: s.start, end: s.end, steps: s.steps)],
            mode: InsertMode.insertOrReplace,
          ));
    });

    for (final m in HealthMetric.values) {
      await guard(m.key, () async {
        final from = await since(m.key, 35);
        final values = await gateway.readDaily(m, from, t);
        await db.batch((b) => b.insertAll(
              db.healthDaily,
              [for (final e in values.entries) HealthDailyCompanion.insert(date: e.key, metric: m.key, value: e.value)],
              mode: InsertMode.insertOrReplace,
            ));
      });
    }

    await guard('workouts', () async {
      final from = await since('workouts', 35);
      final ws = await gateway.readWorkouts(from, t);
      await db.batch((b) => b.insertAll(
            db.workouts,
            [
              for (final w in ws)
                WorkoutsCompanion.insert(uuid: w.uuid, start: w.start, end: w.end, activityType: w.type, kcal: Value(w.kcal), sourceName: Value(w.sourceName)),
            ],
            mode: InsertMode.insertOrReplace,
          ));
    });

    if (profile?.healthImportDietary ?? false) {
      await guard('dietary', () async {
        final from = await since('dietary', 14);
        final meals = await gateway.readExternalMeals(from, t);
        final logs = LogRepository(db);
        final ignored = {for (final x in await db.select(db.ignoredSamples).get()) x.uuid};
        for (final m in meals) {
          if (HealthRules.isOwnSample(m.sourceId, gateway.ownSourceId) || ignored.contains(m.uuid)) continue;
          final exists = await (db.select(db.logEntries)..where((e) => e.externalUuid.equals(m.uuid))).getSingleOrNull();
          if (exists != null) continue;
          await logs.add(LogDraft(
            name: m.name,
            slot: MealSlot.fromTime(m.at),
            eatenAt: m.at,
            grams: 0,
            nutrients: m.nutrients,
            external: true,
            externalUuid: m.uuid,
          ));
          mealsImported++;
        }
      });
    }
    return HealthSyncResult(weightsImported: weightsImported, mealsImported: mealsImported);
  }

  /// Full sync used on foreground / pull-to-refresh.
  Future<HealthSyncResult> syncAll({DateTime? now, int? fullDays}) async {
    final out = await flush();
    final inn = await syncIn(now: now, fullDays: fullDays);
    return HealthSyncResult(
      written: out.written,
      deleted: out.deleted,
      failed: out.failed,
      weightsImported: inn.weightsImported,
      mealsImported: inn.mealsImported,
    );
  }
}

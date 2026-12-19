import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/bootstrap.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/seed/demo_seeder.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
import 'package:material_ui/material_ui.dart';

/// Debug builds only: demo data and notification/outbox inspection.
class DeveloperScreen extends ConsumerStatefulWidget {
  const DeveloperScreen({super.key});
  @override
  ConsumerState<DeveloperScreen> createState() => _DeveloperScreenState();
}

class _DeveloperScreenState extends ConsumerState<DeveloperScreen> {
  double? _progress;

  Future<void> _seed() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Load demo data?'),
        content: const Text('Replaces ALL data with 60 days of simulated history (steady loss, then a plateau).'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Load')),
        ],
      ),
    );
    if (!(ok ?? false)) return;
    setState(() => _progress = 0);
    final db = ref.read(dbProvider);
    final foods = ref.read(foodRepoProvider);
    final now = ref.read(clockProvider)();
    await ref.read(notificationServiceProvider).cancelAll();
    await db.wipe();
    foods.invalidate();
    await ensureFoodDb(db, repo: foods);
    await ref.read(profileRepoProvider).save(UserProfilesCompanion.insert(
          displayName: const Value('Alex'),
          sex: Sex.male.name,
          birthDate: DateTime(1991, 5, 10),
          heightCm: 180,
          activityLevel: ActivityLevel.moderate.name,
          goalType: GoalType.lose.name,
          goalRateKgWeek: 0.5,
          goalWeightKg: const Value(84),
          startWeightKg: 92.4,
          healthEnabled: const Value(true),
          createdAt: addDays(dayOf(now), -DemoSeeder.days),
        ));
    await DemoSeeder(db: db, foods: foods, engine: ref.read(engineServiceProvider)).run(
      now: now,
      onProgress: (p) {
        if (mounted) setState(() => _progress = p);
      },
    );
    ref.read(appActionsProvider).changed();
    if (mounted) {
      setState(() => _progress = null);
      showSnack(context, 'Demo data loaded');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    ref.watch(dataVersionProvider);
    final notifications = ref.read(notificationServiceProvider);
    final db = ref.read(dbProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Developer')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(onPressed: _progress == null ? _seed : null, icon: const Icon(Icons.science_outlined), label: const Text('Load 60-day demo data')),
          if (_progress != null) ...[const SizedBox(height: 8), LinearProgressIndicator(value: _progress)],
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('dev-sample-capture'),
            onPressed: () => unawaited(PasteFlow.fromText(context, ref, _sampleCapture)),
            icon: const Icon(Icons.content_paste_go),
            label: const Text('Review a sample capture'),
          ),
          const SizedBox(height: 20),
          SectionCard(
            title: 'Scheduled notifications',
            trailing: IconButton(
              tooltip: 'Re-plan now',
              icon: const Icon(Icons.refresh),
              onPressed: () => ref.read(appActionsProvider).changed(),
            ),
            child: FutureBuilder(
              future: ref.read(notificationSchedulerProvider).pending(),
              builder: (context, snap) {
                final pending = {for (final p in snap.data ?? const <({int id, String? title, String? body, String? payload})>[]) p.id: p};
                final plan = notifications.lastPlan;
                if (plan.isEmpty) return const Text('Nothing planned (all sent, toggled off or outside waking hours).');
                return Column(children: [
                  for (final n in plan)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(pending.containsKey(n.id) ? Icons.alarm_on : Icons.alarm_off, size: 20),
                      title: Text('${Fmt.weekday(n.at)} ${Fmt.time(n.at)} · ${n.title}'),
                      subtitle: Text('id ${n.id} · ${n.type.name} · ${n.payload}\n${n.body}'),
                      isThreeLine: true,
                    ),
                  if (notifications.adaptations.isNotEmpty) ...[
                    const Divider(),
                    for (final a in notifications.adaptations.values) Text(a, style: t.textTheme.bodySmall),
                  ],
                ]);
              },
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'Health outbox',
            child: FutureBuilder(
              future: db.select(db.healthOutbox).get(),
              builder: (context, snap) {
                final rows = snap.data ?? const <OutboxItem>[];
                if (rows.isEmpty) return const Text('Empty');
                return Column(children: [
                  for (final r in rows.take(30))
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${r.op} #${r.entityId ?? '-'} · attempts ${r.attempts}'),
                      subtitle: r.lastError == null ? null : Text(r.lastError!, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                ]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A realistic AI reply (prose + fenced JSON, one item missing grams) for QA.
const _sampleCapture = """
Here's your lunch:
```json
{"schema":"forkcast.capture.v1","meal":"lunch","items":[
 {"name":"Grilled chicken breast","quantity":150,"unit":"g","household_measure":"1 breast","basis":"portion","confidence":0.85,"assumptions":"skinless, little oil",
  "nutrients":{"energy_kcal":248,"protein_g":46.5,"fat_g":5.4,"carbs_g":0,"sodium_mg":110,"potassium_mg":390}},
 {"name":"Brown rice, cooked","quantity":180,"unit":"g","basis":"portion","confidence":0.7,
  "nutrients":{"energy_kcal":222,"protein_g":4.6,"fat_g":1.6,"carbs_g":46,"fiber_g":3.2,"magnesium_mg":77}},
 {"name":"Side salad with vinaigrette","unit":"g","household_measure":"1 small bowl","basis":"portion","confidence":0.4,
  "nutrients":{"energy_kcal":90,"fat_g":7,"carbs_g":5,"fiber_g":1.5}}
]}
```
""";

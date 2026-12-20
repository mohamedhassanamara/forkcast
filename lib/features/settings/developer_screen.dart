import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/bootstrap.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/seed/demo_seeder.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
import 'package:forkcast/features/settings/design_gallery_screen.dart';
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
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel', style: FcType.body.tint(context.fc.textSecondary))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Load', style: FcType.body.semibold.tint(context.fc.loss))),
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
      showToast(context, 'Demo data loaded');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    ref.watch(dataVersionProvider);
    final notifications = ref.read(notificationServiceProvider);
    final db = ref.read(dbProvider);
    return FcDetailPage(
      title: 'Developer',
      body: ListView(
        padding: Insets.screenList,
        children: [
          Gap.v16,
          FcButton(label: 'Load 60-day demo data', icon: FcIcons.sparkle, loading: _progress != null, onPressed: _progress == null ? _seed : null),
          if (_progress != null) ...[Gap.v8, FcProgressBar(value: _progress!)],
          Gap.v8,
          FcButton.secondary(
            key: const Key('dev-sample-capture'),
            label: 'Review a sample capture',
            icon: FcIcons.paste,
            onPressed: () => unawaited(PasteFlow.fromText(context, ref, _sampleCapture)),
          ),
          Gap.v24,
          FcGroup(children: [
            FcRow(
              icon: FcIcons.appearance,
              iconColor: c.accent,
              title: 'Design gallery',
              subtitle: 'Every component in every state, light and dark',
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DesignGalleryScreen())),
            ),
          ]),
          Gap.v32,
          SectionHeader('Scheduled notifications', action: 'Re-plan', onAction: () => ref.read(appActionsProvider).changed()),
          FutureBuilder(
            future: ref.read(notificationSchedulerProvider).pending(),
            builder: (context, snap) {
              final pending = {for (final p in snap.data ?? const <({int id, String? title, String? body, String? payload})>[]) p.id: p};
              final plan = notifications.lastPlan;
              if (plan.isEmpty) return Text('Nothing planned (all sent, toggled off or outside waking hours).', style: FcType.subhead.tint(c.textSecondary));
              return FcGroup(
                footer: notifications.adaptations.isEmpty ? null : notifications.adaptations.values.join('\n'),
                children: [
                  for (final n in plan)
                    FcRow(
                      icon: FcIcons.bell,
                      iconColor: pending.containsKey(n.id) ? c.win : null,
                      title: '${Fmt.weekday(n.at)} ${Fmt.time(n.at)} · ${n.title}',
                      subtitle: 'id ${n.id} · ${n.type.name} · ${n.payload}\n${n.body}',
                      chevron: false,
                    ),
                ],
              );
            },
          ),
          Gap.v32,
          const SectionHeader('Health outbox'),
          FutureBuilder(
            future: db.select(db.healthOutbox).get(),
            builder: (context, snap) {
              final rows = snap.data ?? const <OutboxItem>[];
              if (rows.isEmpty) return Text('Empty', style: FcType.subhead.tint(c.textSecondary));
              return FcGroup(children: [
                for (final r in rows.take(30))
                  FcRow(title: '${r.op} #${r.entityId ?? '-'} · attempts ${r.attempts}', subtitle: r.lastError, chevron: false),
              ]);
            },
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

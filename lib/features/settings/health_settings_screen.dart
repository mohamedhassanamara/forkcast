import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:material_ui/material_ui.dart';

class HealthSettingsScreen extends ConsumerStatefulWidget {
  const HealthSettingsScreen({super.key});
  @override
  ConsumerState<HealthSettingsScreen> createState() => _HealthSettingsScreenState();
}

class _HealthSettingsScreenState extends ConsumerState<HealthSettingsScreen> {
  bool _busy = false;

  Future<void> _set(UserProfilesCompanion c) async {
    await ref.read(profileRepoProvider).update(c);
    ref.read(appActionsProvider).changed();
  }

  Future<void> _enable(bool on) async {
    if (on) {
      final gw = ref.read(healthGatewayProvider);
      if (!await gw.isAvailable()) {
        if (mounted) showSnack(context, 'Apple Health is not available on this device.');
        return;
      }
      await gw.requestPermissions();
    }
    await _set(UserProfilesCompanion(healthEnabled: Value(on)));
    if (on) await _sync();
  }

  Future<void> _sync({int? days}) async {
    setState(() => _busy = true);
    await ref.read(appActionsProvider).foreground(fullDays: days);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final p = ref.watch(profileProvider).value;
    ref.watch(dataVersionProvider);
    if (p == null) return const Scaffold();
    final db = ref.read(dbProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Apple Health')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(children: [
              SwitchListTile(
                title: const Text('Connect Apple Health'),
                subtitle: const Text('Read weight, steps, sleep, heart rate and workouts; write meals and weigh-ins'),
                value: p.healthEnabled,
                onChanged: _enable,
              ),
              SwitchListTile(
                title: const Text('Write nutrition to Health'),
                subtitle: const Text('Energy, macros and known micronutrients per logged item'),
                value: p.healthWriteNutrition,
                onChanged: p.healthEnabled ? (v) => _set(UserProfilesCompanion(healthWriteNutrition: Value(v))) : null,
              ),
              SwitchListTile(
                title: const Text('Import meals from other apps'),
                subtitle: const Text('Shown read-only; off by default to avoid double counting'),
                value: p.healthImportDietary,
                onChanged: p.healthEnabled ? (v) => _set(UserProfilesCompanion(healthImportDietary: Value(v))) : null,
              ),
              SwitchListTile(
                title: const Text('Activity-adjusted daily target'),
                subtitle: const Text('Small ±250 kcal nudge from active energy vs your usual; the adaptive TDEE already covers most of this'),
                value: p.activityAdjustedTarget,
                onChanged: p.healthEnabled ? (v) => _set(UserProfilesCompanion(activityAdjustedTarget: Value(v))) : null,
              ),
            ]),
          ),
          const SizedBox(height: 12),
          if (p.healthEnabled) ...[
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _sync,
                  icon: const Icon(Icons.sync),
                  label: const Text('Sync now'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _sync(days: 30),
                  icon: const Icon(Icons.history),
                  label: const Text('Resync 30 days'),
                ),
              ),
            ]),
            if (_busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
            const SizedBox(height: 12),
            FutureBuilder(
              future: Future.wait([ref.read(healthGatewayProvider).permissionStatus(), ref.read(healthSyncProvider).pendingCount()]),
              builder: (context, snap) {
                final perms = (snap.data?[0] as Map<String, bool?>?) ?? const {};
                final pending = (snap.data?[1] as int?) ?? 0;
                return SectionCard(
                  title: 'Permissions',
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (final e in perms.entries)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(children: [
                          Icon(e.value == true ? Icons.check_circle : e.value == false ? Icons.cancel : Icons.help_outline, size: 18, color: e.value == true ? FcColors.win : e.value == false ? FcColors.loss : t.colorScheme.onSurfaceVariant),
                          const SizedBox(width: 8),
                          Text(e.key),
                        ]),
                      ),
                    const SizedBox(height: 8),
                    Text('iOS does not reveal whether read access was granted ("?"). If data is missing, open the Health app → Sharing → Apps → Forkcast.', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    Text(pending == 0 ? 'All writes are synced.' : '$pending write(s) waiting — they retry automatically.', style: t.textTheme.bodyMedium),
                  ]),
                );
              },
            ),
            const SizedBox(height: 12),
            FutureBuilder(
              future: db.select(db.healthSyncStates).get(),
              builder: (context, snap) {
                final rows = snap.data ?? const <HealthSyncStateRow>[];
                if (rows.isEmpty) return const SizedBox.shrink();
                return SectionCard(
                  title: 'Last sync',
                  child: Column(children: [
                    for (final r in rows)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(children: [
                          Expanded(child: Text(r.dataType.replaceAll('_', ' '))),
                          Text(r.lastSyncAt == null ? 'never' : '${Fmt.shortDay(r.lastSyncAt!)} ${Fmt.time(r.lastSyncAt!)}', style: t.textTheme.bodySmall),
                          const SizedBox(width: 8),
                          Icon(r.status == 'ok' ? Icons.check : Icons.warning_amber, size: 16, color: r.status == 'ok' ? FcColors.win : FcColors.gold),
                        ]),
                      ),
                  ]),
                );
              },
            ),
          ] else
            const EmptyState(
              art: EmptyArt.sparkle,
              title: 'Better estimates with Health',
              message: 'Steps and workouts plan your walk quests and explain TDEE changes; sleep and resting heart rate shape advice. Everything stays on your device.',
            ),
        ],
      ),
    );
  }
}

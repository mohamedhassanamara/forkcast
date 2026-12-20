import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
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
        if (mounted) showToast(context, 'Apple Health is not available on this device.');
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
    final c = context.fc;
    final p = ref.watch(profileProvider).value;
    ref.watch(dataVersionProvider);
    if (p == null) return const FcDetailPage(title: 'Apple Health', body: SizedBox.shrink());
    final db = ref.read(dbProvider);
    final on = p.healthEnabled;
    return FcDetailPage(
      title: 'Apple Health',
      body: ListView(
        padding: Insets.screenList,
        children: [
          Gap.v16,
          TourAnchor(target: TourTarget.healthStatus, child: _StatusHeader(on: on, busy: _busy)),
          Gap.v24,
          FcGroup(
            children: [
              TourAnchor(
                target: TourTarget.healthConnect,
                child: FcRow(
                  icon: FcIcons.health,
                  iconColor: c.loss,
                  title: 'Connect Apple Health',
                  subtitle: 'Read weight, steps, sleep, heart rate and workouts; write meals and weigh-ins',
                  chevron: false,
                  trailing: Switch(value: on, onChanged: _enable),
                ),
              ),
              for (final row in [
                FcRow(
                  icon: FcIcons.meal,
                  title: 'Write nutrition to Health',
                  subtitle: 'Energy, macros and known micronutrients per logged item',
                  chevron: false,
                  trailing: Switch(
                    value: p.healthWriteNutrition,
                    onChanged: on ? (v) => _set(UserProfilesCompanion(healthWriteNutrition: Value(v))) : null,
                  ),
                ),
                FcRow(
                  icon: FcIcons.download,
                  title: 'Import meals from other apps',
                  subtitle: 'Shown read-only; off by default to avoid double counting',
                  chevron: false,
                  trailing: Switch(
                    value: p.healthImportDietary,
                    onChanged: on ? (v) => _set(UserProfilesCompanion(healthImportDietary: Value(v))) : null,
                  ),
                ),
                FcRow(
                  icon: FcIcons.flame,
                  title: 'Activity-adjusted daily target',
                  subtitle: 'Small ±250 kcal nudge from active energy vs your usual; the adaptive TDEE already covers most of this',
                  chevron: false,
                  trailing: Switch(
                    value: p.activityAdjustedTarget,
                    onChanged: on ? (v) => _set(UserProfilesCompanion(activityAdjustedTarget: Value(v))) : null,
                  ),
                ),
              ])
                AnimatedOpacity(opacity: on ? 1 : 0.4, duration: Motion.fast, child: row),
            ],
          ),
          Gap.v16,
          if (on) ...[
            Row(
              children: [
                Expanded(
                  child: FcButton.secondary(label: 'Sync now', icon: FcIcons.refresh, loading: _busy, onPressed: _busy ? null : _sync),
                ),
                Gap.h8,
                Expanded(
                  child: FcButton.secondary(label: 'Resync 30 days', icon: FcIcons.calendar, onPressed: _busy ? null : () => _sync(days: 30)),
                ),
              ],
            ),
            Gap.v24,
            FutureBuilder(
              future: Future.wait([ref.read(healthGatewayProvider).permissionStatus(), ref.read(healthSyncProvider).pendingCount()]),
              builder: (context, snap) {
                final perms = (snap.data?[0] as Map<String, bool?>?) ?? const {};
                final pending = (snap.data?[1] as int?) ?? 0;
                return FcGroup(
                  header: 'Permissions',
                  footer: 'iOS does not reveal whether read access was granted ("Unknown"). If data is missing, open the Health app → Sharing → Apps → Forkcast.',
                  children: [
                    FcRow(
                      icon: pending == 0 ? FcIcons.check : FcIcons.refresh,
                      iconColor: pending == 0 ? c.win : c.warning,
                      title: pending == 0 ? 'All writes are synced' : '$pending write${pending == 1 ? '' : 's'} waiting',
                      subtitle: pending == 0 ? null : 'They retry automatically',
                      chevron: false,
                    ),
                    for (final e in perms.entries) FcRow(title: e.key, chevron: false, trailing: _PermState(e.value)),
                  ],
                );
              },
            ),
            Gap.v24,
            FutureBuilder(
              future: db.select(db.healthSyncStates).get(),
              builder: (context, snap) {
                final rows = snap.data ?? const <HealthSyncStateRow>[];
                if (rows.isEmpty) return const SizedBox.shrink();
                return FcGroup(
                  header: 'Last sync',
                  children: [
                    for (final r in rows)
                      FcRow(
                        title: _cap(r.dataType.replaceAll('_', ' ')),
                        chevron: false,
                        value: r.lastSyncAt == null ? 'Never' : '${Fmt.shortDay(r.lastSyncAt!)} ${Fmt.time(r.lastSyncAt!)}',
                        trailing: Icon(
                          r.status == 'ok' ? FcIcons.check : FcIcons.warning,
                          size: Sizes.iconSmall,
                          color: r.status == 'ok' ? c.win : c.warning,
                          semanticLabel: r.status == 'ok' ? 'OK' : 'Problem',
                        ),
                      ),
                  ],
                );
              },
            ),
          ] else
            const EmptyState(
              art: EmptyArt.spark,
              title: 'Better estimates with Health',
              message: 'Steps and workouts plan your walk quests and explain TDEE changes; sleep and resting heart rate shape advice. Everything stays on your device.',
            ),
        ],
      ),
    );
  }

  static String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.on, required this.busy});
  final bool on;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final color = on ? c.win : c.textTertiary;
    return Semantics(
      label: on ? 'Apple Health connected' : 'Apple Health not connected',
      excludeSemantics: true,
      child: Row(
        children: [
          Container(
            width: Space.x10 + Space.x2,
            height: Space.x10 + Space.x2,
            decoration: BoxDecoration(color: c.soft(c.loss), borderRadius: Radii.cardR),
            child: Icon(FcIcons.health, color: c.loss, size: Sizes.iconLarge),
          ),
          Gap.h16,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(on ? 'Connected' : 'Not connected', style: FcType.title2.tint(c.textPrimary)),
                Gap.v4,
                Row(
                  children: [
                    Container(
                      width: Space.x2,
                      height: Space.x2,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                    Gap.h8,
                    Flexible(
                      child: Text(
                        busy
                            ? 'Syncing…'
                            : on
                            ? 'Syncs when you open the app'
                            : 'Turn on to read and write data',
                        style: FcType.footnote.tint(c.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PermState extends StatelessWidget {
  const _PermState(this.granted);
  final bool? granted;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final (label, color, icon) = switch (granted) {
      true => ('Allowed', c.win, FcIcons.check),
      false => ('Denied', c.loss, FcIcons.close),
      null => ('Unknown', c.textTertiary, FcIcons.info),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: FcType.subhead.tint(color == c.textTertiary ? c.textSecondary : color)),
        Gap.h4,
        Icon(icon, size: Sizes.iconSmall, color: color),
      ],
    );
  }
}

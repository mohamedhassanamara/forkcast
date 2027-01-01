import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/phone.dart';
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
        if (mounted) showToast(context, Phone.isAndroid ? 'Health Connect is not ready on this phone. Install or update it from the Play Store.' : 'Apple Health is not available on this device.');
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
    if (p == null) return FcDetailPage(title: Phone.health, body: const SizedBox.shrink());
    final db = ref.read(dbProvider);
    final on = p.healthEnabled;
    return FcDetailPage(
      title: Phone.health,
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
                  title: Phone.connectHealth,
                  subtitle: 'You choose each item on the ${Phone.system} screen',
                  chevron: false,
                  trailing: Switch(value: on, onChanged: _enable),
                ),
              ),
              for (final row in [
                FcRow(
                  icon: FcIcons.meal,
                  title: 'Save meals and water to Health',
                  subtitle: 'With every nutrient that is known, supplements too',
                  chevron: false,
                  trailing: Switch(
                    value: p.healthWriteNutrition,
                    onChanged: on ? (v) => _set(UserProfilesCompanion(healthWriteNutrition: Value(v))) : null,
                  ),
                ),
                FcRow(
                  icon: FcIcons.download,
                  title: 'Import meals from other apps',
                  subtitle: 'Leave off if you log everything here, so nothing counts twice',
                  chevron: false,
                  trailing: Switch(
                    value: p.healthImportDietary,
                    onChanged: on ? (v) => _set(UserProfilesCompanion(healthImportDietary: Value(v))) : null,
                  ),
                ),
                FcRow(
                  icon: FcIcons.flame,
                  title: 'Move the target on active days',
                  subtitle: 'By up to 250 kcal, when you move much more or less than usual',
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
                  child: FcButton.secondary(label: 'Last 30 days', icon: FcIcons.calendar, onPressed: _busy ? null : () => _sync(days: 30)),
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
                  footer: Phone.isAndroid
                      ? 'To change what Forkcast can see, open Health Connect, then App permissions, Forkcast.'
                      : 'iOS never tells apps whether reading is allowed. If something is missing, open Health, then Sharing, Apps, Forkcast.',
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
            EmptyState(
              art: EmptyArt.fig,
              title: 'Let your ${Phone.name} help',
              message: 'Walks tick themselves off, weigh-ins appear on their own, and odd weeks get an explanation. Everything stays on this ${Phone.name}.',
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
      label: '${Phone.health} ${on ? '' : 'not '}connected',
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

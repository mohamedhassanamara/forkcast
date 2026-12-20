import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/appearance.dart';
import 'package:forkcast/app/bootstrap.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/features/capture/capture_prompt_screen.dart';
import 'package:forkcast/features/settings/about_screen.dart';
import 'package:forkcast/features/settings/developer_screen.dart';
import 'package:forkcast/features/settings/health_settings_screen.dart';
import 'package:forkcast/features/settings/profile_screen.dart';
import 'package:forkcast/features/settings/reminders_screen.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/features/tour/tour_entry.dart';
import 'package:forkcast/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _push(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  static String _modeLabel(ThemeMode m) => switch (m) {
        ThemeMode.system => 'System',
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final dev = ref.watch(developerModeProvider);
    final mode = ref.watch(appearanceProvider);
    final health = ref.watch(profileProvider).value?.healthEnabled ?? false;
    final l = AppLocalizations.of(context);
    return LargeTitlePage(
      title: 'Settings',
      slivers: [
        SliverPadding(
          padding: Insets.screenList,
          sliver: SliverList.list(children: [
            FcGroup(header: 'You', children: [
              FcRow(icon: FcIcons.person, iconColor: c.protein, title: 'Profile & goals', subtitle: 'Body, goal rate, protein, check-in day, units', onTap: () => _push(context, const ProfileScreen())),
              FcRow(icon: FcIcons.bell, iconColor: c.warning, title: 'Reminders', subtitle: 'Adaptive, quiet hours respected', onTap: () => _push(context, const RemindersScreen())),
              FcRow(
                icon: FcIcons.health,
                iconColor: c.loss,
                title: 'Apple Health',
                subtitle: 'Permissions, sync status, resync',
                value: health ? 'On' : 'Off',
                onTap: () => _push(context, const HealthSettingsScreen()),
              ),
            ]),
            Gap.v24,
            FcGroup(header: 'Appearance', children: [
              Padding(
                padding: Insets.card,
                child: Row(children: [
                  Container(
                    width: Space.x8,
                    height: Space.x8,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.soft(c.textSecondary), borderRadius: Radii.chipR),
                    child: Icon(FcIcons.appearance, size: Sizes.iconSmall + 2, color: c.textSecondary),
                  ),
                  Gap.h12,
                  Expanded(
                    child: FcSegmented<ThemeMode>(
                      values: const [ThemeMode.system, ThemeMode.light, ThemeMode.dark],
                      selected: mode,
                      label: _modeLabel,
                      onChanged: (m) => unawaited(ref.read(appearanceProvider.notifier).set(m)),
                    ),
                  ),
                ]),
              ),
            ]),
            Gap.v24,
            FcGroup(header: 'Capture', children: [
              FcRow(icon: FcIcons.ai, iconColor: c.ai, title: 'AI capture prompt', subtitle: 'Copy the prompt · 3-step guide · paste history', onTap: () => _push(context, const CapturePromptScreen())),
            ]),
            Gap.v24,
            FcGroup(header: 'Data', footer: 'Backups are a single JSON file you keep. Nothing leaves this device unless you share it.', children: [
              TourAnchor(
                target: TourTarget.settingsBackup,
                child: FcRow(icon: FcIcons.share, iconColor: c.verified, title: 'Export backup', subtitle: 'Everything as one JSON file', onTap: () => unawaited(_export(context, ref))),
              ),
              FcRow(icon: FcIcons.download, iconColor: c.verified, title: 'Import backup', subtitle: 'Replaces all current data', onTap: () => unawaited(_import(context, ref))),
              FcRow(icon: FcIcons.delete, title: 'Delete all data', subtitle: 'Removes everything on this device', destructive: true, chevron: false, onTap: () => unawaited(_deleteAll(context, ref))),
            ]),
            Gap.v24,
            FcGroup(header: l.settingsHelpHeader, children: [
              TourAnchor(
                target: TourTarget.settingsTour,
                child: FcRow(
                  key: const Key('settings-take-tour'),
                  icon: FcIcons.book,
                  iconColor: c.accent,
                  title: l.settingsTakeTour,
                  subtitle: l.settingsTakeTourSub,
                  onTap: () => _push(context, const TourHubScreen()),
                ),
              ),
            ]),
            Gap.v24,
            FcGroup(header: 'About', children: [
              FcRow(icon: FcIcons.info, title: 'About & sources', subtitle: 'Food data, DRIs, formulas, disclaimers', onTap: () => _push(context, const AboutScreen())),
              if (dev) FcRow(icon: FcIcons.code, title: 'Developer', subtitle: 'Demo seeder · notifications · outbox · design gallery', onTap: () => _push(context, const DeveloperScreen())),
            ]),
          ]),
        ),
      ],
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final box = context.findRenderObject() as RenderBox?;
    final json = await ref.read(backupServiceProvider).export();
    final dir = await getTemporaryDirectory();
    final now = DateTime.now();
    final name = 'forkcast-backup-${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.json';
    final file = File('${dir.path}/$name');
    await file.writeAsString(json);
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'application/json')],
      subject: 'Forkcast backup',
      sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    ));
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (files.isEmpty || !context.mounted) return;
    final ok = await _confirm(context, 'Replace all data?', 'Everything currently in Forkcast will be replaced by the backup.', 'Import');
    if (!ok || !context.mounted) return;
    try {
      final text = utf8.decode(await files.first.readAsBytes(), allowMalformed: true);
      final counts = await ref.read(backupServiceProvider).import(text);
      ref.read(foodRepoProvider).invalidate();
      await ensureFoodDb(ref.read(dbProvider), repo: ref.read(foodRepoProvider));
      ref.read(appActionsProvider).changed();
      if (context.mounted) showToast(context, 'Imported ${counts['log_entries'] ?? 0} log entries');
    } on FormatException catch (e) {
      if (context.mounted) showToast(context, e.message);
    }
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final ok = await _confirm(context, 'Delete all data?', 'Logs, weights, foods you created, recipes, game progress and settings will be removed from this device. Samples already written to Apple Health stay there. This cannot be undone.', 'Delete everything');
    if (!ok) return;
    await ref.read(notificationServiceProvider).cancelAll();
    final db = ref.read(dbProvider);
    await db.wipe();
    ref.read(foodRepoProvider).invalidate();
    await ensureFoodDb(db, repo: ref.read(foodRepoProvider));
    ref.read(appActionsProvider).changed();
  }
}

Future<bool> _confirm(BuildContext context, String title, String body, String action) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel', style: FcType.body.tint(context.fc.textSecondary))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(action, style: FcType.body.semibold.tint(action.startsWith('Delete') ? context.fc.loss : context.fc.accent))),
        ],
      ),
    ) ??
    false;

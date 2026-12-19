import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/bootstrap.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/features/capture/capture_prompt_screen.dart';
import 'package:forkcast/features/settings/about_screen.dart';
import 'package:forkcast/features/settings/developer_screen.dart';
import 'package:forkcast/features/settings/health_settings_screen.dart';
import 'package:forkcast/features/settings/profile_screen.dart';
import 'package:forkcast/features/settings/reminders_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _push(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final dev = ref.watch(developerModeProvider);
    Widget group(String title, List<Widget> tiles) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.fromLTRB(4, 0, 0, 6), child: Text(title.toUpperCase(), style: t.textTheme.labelSmall?.copyWith(letterSpacing: 1.2, color: t.colorScheme.onSurfaceVariant))),
            Card(child: Column(children: tiles)),
          ]),
        );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text('Settings', style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            group('You', [
              ListTile(leading: const Icon(Icons.person_outline), title: const Text('Profile & goals'), subtitle: const Text('Body, goal rate, protein, check-in day, units'), trailing: const Icon(Icons.chevron_right), onTap: () => _push(context, const ProfileScreen())),
              ListTile(leading: const Icon(Icons.notifications_none), title: const Text('Reminders'), subtitle: const Text('Adaptive, quiet hours respected'), trailing: const Icon(Icons.chevron_right), onTap: () => _push(context, const RemindersScreen())),
              ListTile(leading: const Icon(Icons.favorite_outline), title: const Text('Apple Health'), subtitle: const Text('Permissions, sync status, resync'), trailing: const Icon(Icons.chevron_right), onTap: () => _push(context, const HealthSettingsScreen())),
            ]),
            group('Capture', [
              ListTile(leading: const Icon(Icons.auto_awesome), title: const Text('AI capture prompt'), subtitle: const Text('Copy the prompt · 3-step guide · paste history'), trailing: const Icon(Icons.chevron_right), onTap: () => _push(context, const CapturePromptScreen())),
            ]),
            group('Data', [
              ListTile(leading: const Icon(Icons.ios_share), title: const Text('Export backup'), subtitle: const Text('Everything as one JSON file'), onTap: () => unawaited(_export(context, ref))),
              ListTile(leading: const Icon(Icons.file_download_outlined), title: const Text('Import backup'), subtitle: const Text('Replaces all current data'), onTap: () => unawaited(_import(context, ref))),
              ListTile(
                leading: Icon(Icons.delete_forever_outlined, color: t.colorScheme.error),
                title: Text('Delete all data', style: TextStyle(color: t.colorScheme.error)),
                subtitle: const Text('Removes everything on this device'),
                onTap: () => unawaited(_deleteAll(context, ref)),
              ),
            ]),
            group('About', [
              ListTile(leading: const Icon(Icons.info_outline), title: const Text('About & sources'), subtitle: const Text('Food data, DRIs, formulas, disclaimers'), trailing: const Icon(Icons.chevron_right), onTap: () => _push(context, const AboutScreen())),
              if (dev)
                ListTile(leading: const Icon(Icons.developer_mode), title: const Text('Developer'), subtitle: const Text('Demo seeder · scheduled notifications · outbox'), trailing: const Icon(Icons.chevron_right), onTap: () => _push(context, const DeveloperScreen())),
            ]),
          ],
        ),
      ),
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
      if (context.mounted) showSnack(context, 'Imported ${counts['log_entries'] ?? 0} log entries');
    } on FormatException catch (e) {
      if (context.mounted) showSnack(context, e.message);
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
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
        ],
      ),
    ) ??
    false;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/domain/engine/reminder_planner.dart';
import 'package:material_ui/material_ui.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  static const _descriptions = {
    ReminderType.weighIn: 'Shortly after you usually wake up, if you haven’t weighed in.',
    ReminderType.meal: 'After your usual meal times, only when that meal isn’t logged.',
    ReminderType.walk: 'At the start of each walk-quest window.',
    ReminderType.closeDay: 'In the evening, if the day isn’t closed.',
    ReminderType.checkIn: 'On your check-in day: the weekly review is ready.',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final p = ref.watch(profileProvider).value;
    if (p == null) return const Scaffold();
    final toggles = p.reminderToggles;
    final adaptations = ref.watch(notificationServiceProvider).adaptations;
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Forkcast plans reminders around your own routine, never during quiet hours, and at most 6 a day. '
            'If you ignore a reminder type several times in a row, it automatically drops to every other day.',
            style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(children: [
              for (final type in ReminderType.values)
                SwitchListTile(
                  title: Text(type.label),
                  subtitle: Text([_descriptions[type]!, ?adaptations[type]].join('\n')),
                  value: toggles[type] ?? true,
                  onChanged: (v) async {
                    await ref.read(profileRepoProvider).setReminderToggle(type, v);
                    ref.read(appActionsProvider).changed();
                  },
                ),
            ]),
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Minimum steps for a walk quest'),
            subtitle: Text('${p.minWalkSteps} steps within the window'),
            trailing: DropdownButton<int>(
              value: p.minWalkSteps,
              items: [for (final s in [600, 800, 1000, 1500, 2000]) DropdownMenuItem(value: s, child: Text('$s'))],
              onChanged: (v) async {
                if (v == null) return;
                await ref.read(profileRepoProvider).update(UserProfilesCompanion(minWalkSteps: Value(v)));
                ref.read(appActionsProvider).changed();
              },
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await ref.read(notificationSchedulerProvider).requestPermission();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Notifications allowed' : 'Notifications are off — enable them in iOS Settings → Forkcast.')));
              }
            },
            icon: const Icon(Icons.notifications_active_outlined),
            label: const Text('Check notification permission'),
          ),
        ],
      ),
    );
  }
}

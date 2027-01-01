import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/domain/engine/reminder_planner.dart';
import 'package:forkcast/features/today/water.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  static const _descriptions = {
    ReminderType.weighIn: 'Shortly after you usually wake up, if you haven’t weighed in.',
    ReminderType.meal: 'After your usual meal times, only when that meal isn’t logged.',
    ReminderType.walk: 'When a walk is waiting, until it is done.',
    ReminderType.closeDay: 'In the evening, if the day isn’t closed.',
    ReminderType.checkIn: 'Once a week, when your review is ready.',
    ReminderType.water: 'When you go too long without a glass, until you reach your target.',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final p = ref.watch(profileProvider).value;
    if (p == null) return const FcDetailPage(title: 'Reminders', body: SizedBox.shrink());
    final toggles = p.reminderToggles;
    final adaptations = ref.watch(notificationServiceProvider).adaptations;
    return FcDetailPage(
      title: 'Reminders',
      body: ListView(
        padding: Insets.screenList,
        children: [
          Gap.v16,
          TourAnchor(
            target: TourTarget.remindersQuiet,
            child: Text(
              'Planned around your day, never in quiet hours, six a day at most. Ignore one a few times and it comes half as often. Water keeps its own rhythm on top.',
              style: FcType.body.tint(c.textSecondary),
            ),
          ),
          Gap.v24,
          TourAnchor(
            target: TourTarget.remindersTypes,
            child: FcGroup(children: [
            for (final type in ReminderType.values)
              FcRow(
                icon: _icon(type),
                title: type.label,
                subtitle: [_descriptions[type]!, ?adaptations[type]].join('\n'),
                chevron: false,
                trailing: Switch(
                  value: toggles[type] ?? true,
                  onChanged: (v) async {
                    await ref.read(profileRepoProvider).setReminderToggle(type, v);
                    ref.read(appActionsProvider).changed();
                  },
                ),
              ),
          ]),
          ),
          Gap.v24,
          const FcGroup(header: 'Water', children: [WaterIntervalRow()]),
          Gap.v24,
          FcGroup(header: 'Walks', children: [
            FcRow(
              icon: FcIcons.steps,
              title: 'Steps that count as a walk',
              subtitle: 'Within the walk’s time',
              chevron: false,
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: p.minWalkSteps,
                  borderRadius: Radii.cardR,
                  dropdownColor: c.surface2,
                  style: FcType.body.tabular.tint(c.textPrimary),
                  icon: Icon(FcIcons.down, size: Sizes.iconSmall, color: c.textTertiary),
                  items: [for (final s in [600, 800, 1000, 1500, 2000]) DropdownMenuItem(value: s, child: Text('$s'))],
                  onChanged: (v) async {
                    if (v == null) return;
                    await ref.read(profileRepoProvider).update(UserProfilesCompanion(minWalkSteps: Value(v)));
                    ref.read(appActionsProvider).changed();
                  },
                ),
              ),
            ),
          ]),
          Gap.v24,
          FcButton.secondary(
            label: 'Check ${Phone.system} permission',
            icon: FcIcons.bell,
            onPressed: () async {
              final ok = await ref.read(notificationSchedulerProvider).requestPermission();
              if (context.mounted) showToast(context, ok ? 'Notifications allowed' : 'Notifications are off. Enable them in ${Phone.system} Settings → Forkcast.');
            },
          ),
        ],
      ),
    );
  }

  static IconData _icon(ReminderType t) => switch (t) {
        ReminderType.weighIn => FcIcons.scale,
        ReminderType.meal => FcIcons.meal,
        ReminderType.walk => FcIcons.walk,
        ReminderType.closeDay => FcIcons.moon,
        ReminderType.checkIn => FcIcons.calendar,
        ReminderType.water => FcIcons.drop,
      };
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/features/log/log_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Set by onboarding, used once by the shell.
class FirstRun extends Notifier<({bool active, bool logNow})> {
  @override
  ({bool active, bool logNow}) build() => (active: false, logNow: false);
  void start({required bool logNow}) => state = (active: true, logNow: logNow);
  void done() => state = (active: false, logNow: false);
}

final firstRunProvider = NotifierProvider<FirstRun, ({bool active, bool logNow})>(FirstRun.new);

/// The end of onboarding: log the first meal, then ask about reminders at the
/// moment they make sense.
Future<void> continueFirstRun(BuildContext context, WidgetRef ref) async {
  final run = ref.read(firstRunProvider);
  if (!run.active) return;
  ref.read(firstRunProvider.notifier).done();
  if (run.logNow) {
    final now = ref.read(clockProvider)();
    await openLog(context, LogTarget(dayOf(now), MealSlot.fromTime(now)));
    if (!context.mounted) return;
    final summary = await ref.read(logRepoProvider).summary(dayOf(now));
    if (!context.mounted || summary.entries.isEmpty) return;
  }
  await showFcSheet<void>(context, builder: (_) => const _ReminderAsk());
}

class _ReminderAsk extends ConsumerWidget {
  const _ReminderAsk();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SheetScaffold(
        title: 'A nudge when it helps?',
        subtitle: 'For meals you haven’t logged, walks that are waiting and long gaps without water. Never during quiet hours, and you can turn off each one. ${Phone.system} asks next.',
        footer: Column(mainAxisSize: MainAxisSize.min, children: [
          FcButton(
            key: const Key('first-reminders'),
            label: 'Turn on reminders',
            icon: FcIcons.bell,
            onPressed: () async {
              final nav = Navigator.of(context);
              final toast = Toaster.of(context);
              final ok = await ref.read(notificationSchedulerProvider).requestPermission();
              ref.read(appActionsProvider).changed();
              nav.pop();
              toast.show(ok ? 'Reminders are on' : 'You can turn them on later in ${Phone.system} Settings.');
            },
          ),
          FcButton.tertiary(key: const Key('first-reminders-skip'), label: 'Not now', onPressed: () => Navigator.pop(context)),
        ]),
        child: const Center(child: FigView(mood: FigMood.cheer, size: Space.x20 * 1.6)),
      );
}

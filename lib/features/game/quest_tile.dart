import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/quest_generator.dart';
import 'package:material_ui/material_ui.dart';

class QuestTile extends ConsumerWidget {
  const QuestTile({required this.quest, super.key});
  final QuestView quest;

  IconData get _icon => switch (quest.spec.type) {
        QuestType.walk => Icons.directions_walk,
        QuestType.hitProtein => Icons.egg_alt_outlined,
        QuestType.hitFiber => Icons.grass,
        QuestType.logAllMealsBy21 => Icons.restaurant_menu,
        QuestType.logWithin30 => Icons.timer_outlined,
        QuestType.bandStreak3 => Icons.track_changes,
        _ => Icons.flag_outlined,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final s = quest.status;
    final done = s == QuestStatus.done;
    final failed = s == QuestStatus.failed || s == QuestStatus.expired;
    final color = done ? FcColors.win : failed ? t.colorScheme.onSurfaceVariant : t.colorScheme.primary;
    final w = quest.spec;
    final window = w.windowStart != null && w.windowEnd != null ? '${Fmt.time(w.windowStart!)}–${Fmt.time(w.windowEnd!)}' : null;
    return Semantics(
      label: '${w.title}. ${done ? 'Done' : failed ? 'Missed' : 'Active'}. ${w.xp} XP',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
            child: Icon(done ? Icons.check : _icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text(w.title,
                      style: t.textTheme.titleSmall?.copyWith(decoration: done ? TextDecoration.lineThrough : null, color: failed ? t.colorScheme.onSurfaceVariant : null)),
                ),
                if (w.comeback) ...[const SizedBox(width: 6), const Icon(Icons.replay, size: 14, color: FcColors.violet)],
              ]),
              Text([?window, w.description].join(' · '), style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant), maxLines: 2, overflow: TextOverflow.ellipsis),
            ]),
          ),
          const SizedBox(width: 8),
          if (w.verification == QuestVerification.manual && s == QuestStatus.active)
            TextButton(
              onPressed: () async {
                await ref.read(dayServiceProvider).completeManualQuest(quest.row.id);
                ref.read(appActionsProvider).changed();
              },
              child: const Text('Done'),
            )
          else
            Text('+${w.xp}', style: t.textTheme.labelLarge?.copyWith(color: done ? FcColors.gold : t.colorScheme.onSurfaceVariant)),
        ]),
      ),
    );
  }
}

/// Fire-and-forget helper for buttons.
void run(Future<void> Function() f) => unawaited(f());

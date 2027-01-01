import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/quest_generator.dart';
import 'package:forkcast/features/game/live_walk.dart';
import 'package:material_ui/material_ui.dart';

/// A quest from the engine, shown with the design-system [QuestCard].
class QuestTile extends ConsumerWidget {
  const QuestTile({required this.quest, super.key});
  final QuestView quest;

  IconData get _icon => switch (quest.spec.type) {
        QuestType.walk => FcIcons.walk,
        QuestType.hitProtein => FcIcons.protein,
        QuestType.hitFiber => FcIcons.fiber,
        QuestType.logAllMealsBy21 => FcIcons.meal,
        QuestType.logWithin30 => FcIcons.timer,
        QuestType.bandStreak3 || QuestType.weekendBand => FcIcons.target,
        QuestType.weighIn => FcIcons.scale,
        QuestType.closeDay => FcIcons.quest,
      };

  /// Presentation state only; the engine's status stays the source of truth.
  QuestCardState _state(DateTime now) {
    final w = quest.spec;
    return switch (quest.status) {
      QuestStatus.done => QuestCardState.done,
      QuestStatus.failed || QuestStatus.expired => QuestCardState.failed,
      QuestStatus.active when w.windowStart != null && now.isBefore(w.windowStart!) => QuestCardState.upcoming,
      QuestStatus.active when w.windowEnd != null && now.isAfter(w.windowEnd!) && w.verification == QuestVerification.autoSteps => QuestCardState.verifying,
      QuestStatus.active => QuestCardState.active,
    };
  }

  /// A finished weigh-in shows the number it was finished with.
  String? _reading(Dashboard? d) {
    final r = d?.latestWeighIn;
    if (quest.spec.type != QuestType.weighIn || quest.status != QuestStatus.done || r == null || d!.profile.hideWeight || dateKey(r.at) != quest.row.date) return null;
    return '${Fmt.weight(r.kg, imperial: d.profile.units == 'imperial')} at ${Fmt.time(r.at)}${r.source == 'health' ? ', from ${Phone.health}' : ''}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = quest.spec;
    if (LiveWalk.isLive(quest, ref.read(clockProvider)())) return LiveWalk(key: ValueKey(quest.row.id), quest: quest);
    // Timed quest titles already carry their window (e.g. "15-min walk 13:28–13:43").
    final titled = RegExp(r'\d:\d\d').hasMatch(w.title);
    final window = !titled && w.windowStart != null && w.windowEnd != null ? '${Fmt.time(w.windowStart!)}–${Fmt.time(w.windowEnd!)}' : null;
    final state = _state(ref.read(clockProvider)());
    return QuestCard(
      title: w.title,
      subtitle: _reading(ref.watch(dashboardProvider).value) ?? w.description,
      xp: w.xp,
      icon: _icon,
      state: state,
      window: window,
      comeback: w.comeback,
      onDone: w.verification == QuestVerification.manual
          ? () async {
              await ref.read(dayServiceProvider).completeManualQuest(quest.row.id);
              ref.read(appActionsProvider).changed();
            }
          : null,
    );
  }
}

/// Fire-and-forget helper for buttons.
void run(Future<void> Function() f) => unawaited(f());

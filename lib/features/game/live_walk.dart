import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/app/ui_prefs.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/quest_generator.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

/// A walk while it runs: Fig crosses the track as the minutes pass, and the
/// steps are asked for once a minute so the quest completes by itself.
class LiveWalk extends ConsumerStatefulWidget {
  const LiveWalk({required this.quest, super.key});
  final QuestView quest;

  static bool isLive(QuestView q, DateTime now) =>
      q.spec.type == QuestType.walk && q.status == QuestStatus.active && q.spec.windowStart != null && q.spec.windowEnd != null && !now.isBefore(q.spec.windowStart!) && now.isBefore(q.spec.windowEnd!);

  @override
  ConsumerState<LiveWalk> createState() => _LiveWalkState();
}

class _LiveWalkState extends ConsumerState<LiveWalk> {
  Timer? _tick;
  int _n = 0;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(Motion.second, (_) {
      if (!mounted) return;
      setState(() {});
      if (++_n % 60 == 0 && !TourScope.active(context)) unawaited(ref.read(appActionsProvider).foreground());
      if (!LiveWalk.isLive(widget.quest, ref.read(clockProvider)())) {
        _tick?.cancel();
        ref.read(appActionsProvider).changed();
      }
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final prefs = ref.watch(uiPrefsProvider);
    final s = widget.quest.spec;
    final now = ref.read(clockProvider)();
    final total = s.windowEnd!.difference(s.windowStart!).inSeconds;
    final gone = now.difference(s.windowStart!).inSeconds;
    final t = total <= 0 ? 1.0 : (gone / total).clamp(0.0, 1.0);
    final left = Duration(seconds: (total - gone).clamp(0, total));
    final need = (s.params['min_steps'] as int?) ?? 1000;
    final auto = s.verification == QuestVerification.autoSteps;
    return Semantics(
      label: 'Walk running, ${plural(left.inMinutes + 1, 'minute')} left',
      child: Container(
        margin: Insets.v(Space.x2),
        padding: Insets.all(Space.x5),
        decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.cardR),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ExcludeSemantics(
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: Text('${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}', style: FcType.display.tabular.tint(c.textPrimary))),
              Text('+${s.xp} XP', style: FcType.headline.tint(c.textSecondary)),
            ]),
          ),
          Text(auto ? 'Out walking. About ${Fmt.number(need.toDouble())} steps does it, and ${Phone.health} ticks it off for you.' : 'Out walking. Mark it done when you’re back.', style: FcType.subhead.tint(c.textSecondary)),
          Gap.v8,
          ExcludeSemantics(
            child: LayoutBuilder(builder: (context, box) {
              const size = Space.x12 + Space.x2;
              return SizedBox(
                height: size + Space.x3,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 0, right: 0, bottom: 0, child: FcProgressBar(value: t, height: Space.x3, color: c.accent)),
                  AnimatedPositioned(
                    duration: Motion.of(context, Motion.second),
                    left: (box.maxWidth - size) * t,
                    bottom: Space.x2,
                    child: prefs.companion ? FigView(mood: FigMood.cheer, outfit: prefs.outfit, size: size) : Icon(FcIcons.walk, size: Sizes.iconLarge, color: c.accent),
                  ),
                ]),
              );
            }),
          ),
          if (!auto) ...[
            Gap.v16,
            FcButton(
              label: 'I’m back',
              onPressed: () async {
                await ref.read(dayServiceProvider).completeManualQuest(widget.quest.row.id);
                ref.read(appActionsProvider).changed();
              },
            ),
          ],
        ]),
      ),
    );
  }
}

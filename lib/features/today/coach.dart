import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:material_ui/material_ui.dart';

/// The one piece of advice, why it was given, and what else could wait.
Future<void> showCoachSheet(BuildContext context, Dashboard d) {
  final advice = [...d.advice]..sort((a, b) => b.priority.compareTo(a.priority));
  if (advice.isEmpty) return Future.value();
  return showFcSheet<void>(
    context,
    builder: (context) {
      final c = context.fc;
      final top = advice.first;
      final does = [
        if (top.stepGoalDelta > 0) 'Your step goal is ${Fmt.number(d.stepGoal)} for now.',
        if (top.kcalDelta != 0) 'Your target moves ${top.kcalDelta.abs()} kcal ${top.kcalDelta > 0 ? 'up' : 'down'} on the next check, in ${plural(d.nextCheckInDays, 'day')}.',
      ];
      Widget para(String s) => Padding(padding: Insets.only(t: Space.x2), child: Text(s, style: FcType.body.tint(c.textSecondary)));
      return SheetScaffold(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(header: true, child: Text(top.title, style: FcType.title1.tint(c.textPrimary))),
          Gap.v4,
          Text(top.why, style: FcType.body.tint(c.textPrimary)),
          for (final x in does) para(x),
          Gap.v32,
          Text('What this is based on', style: FcType.headline.tint(c.textPrimary)),
          para(d.profile.hideWeight ? 'Your last two weeks of weigh-ins and meals.' : d.drift.reason),
          para('${d.tdee.reason} That puts your use at about ${Fmt.number(d.tdee.tdee)} kcal a day.'),
          if (advice.length > 1) ...[
            Gap.v32,
            Text('Can wait', style: FcType.headline.tint(c.textPrimary)),
            for (final a in advice.skip(1).take(2)) ...[
              Gap.v12,
              Text(a.title, style: FcType.body.semibold.tint(c.textPrimary)),
              Text(a.why, style: FcType.subhead.tint(c.textSecondary)),
            ],
          ],
        ]),
      );
    },
  );
}

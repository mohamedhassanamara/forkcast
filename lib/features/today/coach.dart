import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';
import 'package:material_ui/material_ui.dart';

Color driftColor(ForkcastColors c, DriftState s) => switch (s) {
  DriftState.onTrack => c.win,
  DriftState.plateau || DriftState.driftingSlow || DriftState.driftingFast => c.warning,
  DriftState.driftingWrongWay || DriftState.adherenceProblem => c.loss,
  DriftState.insufficientData => c.textSecondary,
};

Future<void> showCoachSheet(BuildContext context, Dashboard d) {
  final advice = [...d.advice]
    ..sort((a, b) => b.priority.compareTo(a.priority));
  return showFcSheet<void>(
    context,
    builder: (context) {
      final c = context.fc;
      Widget para(String s) => Padding(
        padding: Insets.only(b: Space.x3),
        child: Text(s, style: FcType.subhead.tint(c.textSecondary)),
      );
      return SheetScaffold(
        title: advice.isEmpty ? d.drift.state.label : advice.first.title,
        subtitle: advice.isEmpty ? null : advice.first.why,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Gap.v8,
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Estimated TDEE',
                    value: Fmt.number(d.tdee.tdee),
                    sub: '${d.tdee.confidence.name} confidence',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Next check-in',
                    value: '${d.nextCheckInDays} d',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Step goal',
                    value: Fmt.number(d.stepGoal),
                  ),
                ),
              ],
            ),
            Gap.v24,
            Text(
              'Why the engine thinks this',
              style: FcType.headline.tint(c.textPrimary),
            ),
            Gap.v8,
            para(d.drift.reason),
            para(d.tdee.reason),
            if (d.tdeeExplanation != null) para(d.tdeeExplanation!),
            if (advice.length > 1) ...[
              Gap.v8,
              Text(
                'Also worth trying',
                style: FcType.headline.tint(c.textPrimary),
              ),
              Gap.v8,
              for (final a in advice.skip(1)) ...[
                Text(
                  a.title,
                  style: FcType.subhead.semibold.tint(c.textPrimary),
                ),
                para(a.why),
              ],
            ],
            for (final n in d.targets.notes) para(n),
          ],
        ),
      );
    },
  );
}


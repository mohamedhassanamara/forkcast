import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/log/log_screen.dart';
import 'package:forkcast/features/today/meal_list.dart';
import 'package:material_ui/material_ui.dart';

/// One past day: its foods and stored result, live while it is edited.
final dayViewProvider = FutureProvider.autoDispose.family<({DaySummary summary, DayStatus? status}), DateTime>((ref, day) async {
  // After the engine has re-scored the day.
  await ref.watch(dashboardProvider.future);
  return (summary: await ref.read(logRepoProvider).summary(day), status: await ref.read(dayServiceProvider).status(day));
});

Future<void> openDay(BuildContext context, DateTime day) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DayScreen(day: day)));

class DayScreen extends ConsumerWidget {
  const DayScreen({required this.day, super.key});
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final v = ref.watch(dayViewProvider(day)).value;
    return LargeTitlePage(
      title: Fmt.weekdayDate(day),
      bottomBar: StickyActionBar(child: FcButton(label: 'Add food to this day', icon: FcIcons.add, onPressed: () => unawaited(openLog(context, LogTarget(day, MealSlot.lunch))))),
      slivers: [
        if (v != null)
          SliverPadding(
            padding: Insets.fromLTRB(Space.screen, Space.x4, Space.screen, 0),
            sliver: SliverList.list(children: [
              Center(
                child: PlateView(
                  items: plateItems(v.summary.entries, ref.foodIcons),
                  progress: 1,
                  showRim: false,
                  size: math.min(Sizes.plate, MediaQuery.sizeOf(context).width - Space.screen * 2),
                  semanticLabel: 'Plate of the day, ${plural(v.summary.entries.length, 'food')}',
                ),
              ),
              Gap.v16,
              CountUp(v.summary.kcal, textAlign: TextAlign.center, style: FcType.hero.tint(c.textPrimary)),
              Text('kcal eaten · ${v.summary.protein.round()} g protein · ${v.summary.totals.get(NutrientKeys.fiber).round()} g fiber', textAlign: TextAlign.center, style: FcType.subhead.tint(c.textSecondary)),
              if (MatchResult.values.asNameMap()[v.status?.matchResult] case final r?) ...[
                Gap.v12,
                Center(child: MatchBadge(r, large: true)),
                if (v.status?.score case final s?) ...[Gap.v4, Text('${s.round()} of 100 points', textAlign: TextAlign.center, style: FcType.footnote.tint(c.textSecondary))],
              ],
              Gap.v32,
              MealList(entries: v.summary.entries, day: day),
              if (v.summary.supplements.isNotEmpty) ...[
                Gap.v24,
                Text('Supplements', style: FcType.headline.tint(c.textPrimary)),
                Text(v.summary.supplements.map((s) => s.name).join(', '), style: FcType.subhead.tint(c.textSecondary)),
              ],
            ]),
          ),
      ],
    );
  }
}

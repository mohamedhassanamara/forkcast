import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/hydration.dart';
import 'package:forkcast/domain/engine/reminder_planner.dart';
import 'package:material_ui/material_ui.dart';

/// Today's water: one drop per glass, one tap to add.
class WaterSection extends ConsumerWidget {
  const WaterSection({required this.dash, super.key});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final w = dash.water;
    final imperial = dash.profile.units == 'imperial';
    String amount(int ml) => Fmt.water(ml, imperial: imperial);

    Future<void> drink() async {
      final reaches = !w.reached && w.drunkMl + w.glassMl >= w.targetMl;
      if (reaches) {
        Haptics.success();
        Sounds.play(Sfx.chime);
      } else {
        Haptics.light();
      }
      await ref.read(appActionsProvider).drink();
    }

    Future<void> undo() async {
      Haptics.tap();
      await ref.read(waterRepoProvider).removeLast(dash.today);
      ref.read(appActionsProvider).changed();
    }

    final note = w.reached
        ? 'That’s your water for today.'
        : w.lastAt != null
            ? 'Last glass at ${Fmt.time(w.lastAt!)}. ${amount(w.targetMl - w.drunkMl)} to go.'
            : '${plural(w.glassesNeeded, 'glass', 'glasses')} of ${amount(w.glassMl)} for today.';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Semantics(header: true, child: Text('Water', style: FcType.title2.tint(c.textPrimary)))),
        FcIconButton(icon: FcIcons.sliders, label: 'Water settings', onPressed: () => unawaited(showWaterSheet(context))),
      ]),
      MergeSemantics(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text.rich(
            key: const Key('water-amount'),
            TextSpan(children: [
              TextSpan(text: amount(w.drunkMl), style: FcType.title1.tabular.tint(c.textPrimary)),
              TextSpan(text: '  of ${amount(w.targetMl)}', style: FcType.subhead.tint(c.textSecondary)),
            ]),
          ),
          Text(note, style: FcType.subhead.tint(c.textSecondary)),
        ]),
      ),
      Gap.v12,
      ExcludeSemantics(
        child: Wrap(spacing: Space.x1, runSpacing: Space.x1, children: [
          for (var i = 0; i < w.glassesNeeded; i++)
            // The last drop fills when the target is reached, even by a part glass.
            Icon(i < w.glassesDrunk || w.reached ? FcIcons.dropOn : FcIcons.drop, size: Sizes.iconLarge, color: i < w.glassesDrunk || w.reached ? c.water : c.textTertiary),
        ]),
      ),
      Gap.v12,
      Row(children: [
        Expanded(
          child: FcButton.secondary(
            key: const Key('water-add'),
            label: 'Drank a glass',
            icon: FcIcons.add,
            semanticLabel: 'Drank a glass, ${amount(w.glassMl)}',
            onPressed: () => unawaited(drink()),
          ),
        ),
        if (w.count > 0) ...[
          Gap.h8,
          FcIconButton(key: const Key('water-undo'), icon: FcIcons.remove, label: 'Take back the last glass', filled: true, onPressed: () => unawaited(undo())),
        ],
      ]),
      if (w.externalMl > 0) ...[
        Gap.v8,
        Text('Includes ${amount(w.externalMl)} from other apps in ${Phone.health}.', style: FcType.footnote.tint(c.textSecondary)),
      ],
    ]);
  }
}

Future<void> showWaterSheet(BuildContext context) => showFcSheet<void>(context, builder: (_) => const _WaterSheet());

/// Why the target is what it is, and everything about water that can change.
class _WaterSheet extends ConsumerWidget {
  const _WaterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final d = ref.watch(dashboardProvider).value;
    final p = ref.watch(profileProvider).value;
    if (d == null || p == null) return const SheetScaffold(title: 'Your water', child: SizedBox.shrink());
    final w = d.water;
    final imperial = p.units == 'imperial';
    String amount(int ml) => Fmt.water(ml, imperial: imperial);
    final kg = d.trend.latest ?? p.startWeightKg;
    final basis = p.hideWeight ? 'your weight' : 'your ${Fmt.weight(kg, imperial: imperial)}';
    final season = switch (w.season) {
      Season.summer => 'It is at its highest in summer.',
      Season.winter => 'It rises as the weather gets warmer.',
      Season.spring || Season.autumn => 'It is a little higher in summer and lower in winter.',
    };

    Future<void> set(UserProfilesCompanion v) async {
      await ref.read(profileRepoProvider).update(v);
      ref.read(appActionsProvider).changed();
    }

    return SheetScaffold(
      title: 'Your water',
      subtitle: 'Forkcast recommends ${amount(w.recommendedMl)} a day, from $basis and the season (${w.season.label}). $season',
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        FcGroup(children: [
          FcRow(
            icon: FcIcons.target,
            title: 'Daily target',
            chevron: false,
            trailing: _Choice<int>(
              key: const Key('water-target'),
              value: p.waterTargetMl ?? 0,
              // 0 follows the recommendation.
              values: {0, for (var ml = 1000; ml <= 4000; ml += 250) ml, ?p.waterTargetMl}.toList()..sort(),
              label: (ml) => ml == 0 ? 'Recommended' : amount(ml),
              onChanged: (ml) => set(UserProfilesCompanion(waterTargetMl: Value(ml == 0 ? null : ml))),
            ),
          ),
          FcRow(
            icon: FcIcons.drop,
            title: 'Your glass',
            chevron: false,
            trailing: _Choice<int>(
              key: const Key('water-glass'),
              value: p.waterGlassMl,
              values: {150, 200, 250, 300, 330, 400, 500, 750, p.waterGlassMl}.toList()..sort(),
              label: amount,
              onChanged: (ml) => set(UserProfilesCompanion(waterGlassMl: Value(ml))),
            ),
          ),
        ]),
        Gap.v16,
        FcGroup(children: [
          FcRow(
            icon: FcIcons.bell,
            title: 'Remind me to drink',
            chevron: false,
            trailing: Switch(
              value: p.reminderToggles[ReminderType.water] ?? true,
              onChanged: (v) async {
                await ref.read(profileRepoProvider).setReminderToggle(ReminderType.water, v);
                ref.read(appActionsProvider).changed();
              },
            ),
          ),
          const WaterIntervalRow(),
        ]),
        Gap.v12,
        Text(
          'Drink more when you sweat or feel thirsty. If a doctor gave you a limit, set that as your target.',
          style: FcType.footnote.tint(c.textSecondary),
        ),
      ]),
    );
  }
}

/// How long without a drink is too long.
class WaterIntervalRow extends ConsumerWidget {
  const WaterIntervalRow({super.key});

  static String _label(int minutes) => minutes % 60 == 0 ? plural(minutes ~/ 60, 'hour') : '${minutes ~/ 60}½ hours';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final minutes = ref.watch(profileProvider).value?.waterReminderMinutes ?? 120;
    return FcRow(
      icon: FcIcons.timer,
      title: 'After no water for',
      chevron: false,
      trailing: _Choice<int>(
        key: const Key('water-interval'),
        value: minutes,
        values: {90, 120, 150, 180, 240, minutes}.toList()..sort(),
        label: _label,
        onChanged: (v) async {
          await ref.read(profileRepoProvider).update(UserProfilesCompanion(waterReminderMinutes: Value(v)));
          ref.read(appActionsProvider).changed();
        },
      ),
    );
  }
}

class _Choice<T> extends StatelessWidget {
  const _Choice({required this.value, required this.values, required this.label, required this.onChanged, super.key});
  final T value;
  final List<T> values;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        borderRadius: Radii.cardR,
        dropdownColor: c.surface2,
        style: FcType.body.tabular.tint(c.textPrimary),
        icon: Icon(FcIcons.down, size: Sizes.iconSmall, color: c.textTertiary),
        items: [for (final v in values) DropdownMenuItem(value: v, child: Text(label(v)))],
        onChanged: (v) => v == null ? null : onChanged(v),
      ),
    );
  }
}

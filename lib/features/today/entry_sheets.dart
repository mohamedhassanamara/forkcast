import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/log/amount_editor.dart';
import 'package:forkcast/features/log/log_actions.dart';
import 'package:material_ui/material_ui.dart';

/// Change the amount, meal or time of a logged entry, or delete it.
Future<void> showEditEntrySheet(BuildContext context, WidgetRef ref, LogEntry e) => showFcSheet<void>(context, builder: (_) => _EditEntry(entry: e));

class _EditEntry extends ConsumerStatefulWidget {
  const _EditEntry({required this.entry});
  final LogEntry entry;
  @override
  ConsumerState<_EditEntry> createState() => _EditEntryState();
}

class _EditEntryState extends ConsumerState<_EditEntry> {
  late double _grams = widget.entry.grams;
  late MealSlot _slot = widget.entry.mealSlot;
  TimeOfDay? _time;
  List<PortionOption> _portions = const [];

  @override
  void initState() {
    super.initState();
    final id = widget.entry.foodId;
    if (id != null) {
      unawaited(ref.read(foodRepoProvider).detail(id).then((d) {
        if (mounted && d != null) setState(() => _portions = d.portions);
      }));
    }
  }

  Future<void> _save() async {
    final e = widget.entry;
    final actions = LogActions(ref, context);
    final nav = Navigator.of(context);
    final t = _time;
    final grams = _grams > 0 && _grams != e.grams ? _grams : null;
    final slot = _slot != e.mealSlot ? _slot : null;
    if (grams != null || slot != null || t != null) {
      // The day stays what it was: only the clock time moves.
      final d = e.eatenAt;
      await actions.edit(e, grams: grams, slot: slot, eatenAt: t == null ? null : DateTime(d.year, d.month, d.day, t.hour, t.minute), day: dayFromKey(e.date));
    }
    nav.pop();
  }

  Future<void> _delete() async {
    final actions = LogActions(ref, context);
    Navigator.pop(context);
    await actions.delete(widget.entry);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final e = widget.entry;
    final f = e.grams > 0 ? _grams / e.grams : 1.0;
    final nutrients = {for (final n in e.nutrients.entries) n.key: n.value == null ? null : n.value! * f};
    final time = _time ?? TimeOfDay.fromDateTime(e.eatenAt);
    return SheetScaffold(
      title: e.name,
      footer: e.external
          ? null
          : Row(children: [
              Expanded(child: FcButton.destructive(label: 'Delete', onPressed: _delete)),
              Gap.h12,
              Expanded(flex: 2, child: FcButton(label: 'Save', onPressed: _save)),
            ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (e.external || e.grams <= 0)
          Row(children: [
            FoodGlyph(ref.foodIcons.of(e.name, foodId: e.foodId), size: Sizes.badge),
            Gap.h16,
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(Fmt.kcal(e.kcal), style: FcType.title1.tint(c.textPrimary)),
                Text('${(e.nutrients[NutrientKeys.protein] ?? 0).round()} g protein', style: FcType.subhead.tint(c.textSecondary)),
              ]),
            ),
          ])
        else
          AmountEditor(
            grams: _grams,
            onChanged: (g) => setState(() => _grams = g),
            nutrients: nutrients,
            portions: _portions,
            dash: ref.watch(dashboardProvider).value,
            art: ref.foodIcons.of(e.name, foodId: e.foodId),
          ),
        if (e.external) ...[
          Gap.v16,
          Text('This came from ${Phone.health}. Change it in the app that created it.', style: FcType.subhead.tint(c.textSecondary)),
        ] else ...[
          Gap.v16,
          FcSegmented<MealSlot>(values: MealSlot.values, selected: _slot, label: (s) => s.label, onChanged: (s) => setState(() => _slot = s)),
          Gap.v8,
          Align(
            alignment: Alignment.centerLeft,
            child: FcButton.tertiary(
              icon: FcIcons.timer,
              label: 'Eaten at ${time.format(context)}',
              onPressed: () async {
                final t = await showTimePicker(context: context, initialTime: time);
                if (t != null && mounted) setState(() => _time = t);
              },
            ),
          ),
        ],
      ]),
    );
  }
}

/// Calories (and optional macros) without a food: everything else stays unknown.
Future<void> showQuickAddSheet(BuildContext context, WidgetRef ref, {MealSlot? slot, DateTime? day}) => showFcSheet<void>(context, builder: (_) => _QuickAdd(slot: slot, day: day));

class _QuickAdd extends ConsumerStatefulWidget {
  const _QuickAdd({this.slot, this.day});
  final MealSlot? slot;
  final DateTime? day;
  @override
  ConsumerState<_QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends ConsumerState<_QuickAdd> {
  final _name = TextEditingController();
  final _kcal = TextEditingController();
  final _p = TextEditingController();
  final _c = TextEditingController();
  final _f = TextEditingController();
  late MealSlot _slot = widget.slot ?? MealSlot.fromTime(ref.read(clockProvider)());
  bool _more = false;

  @override
  void dispose() {
    for (final c in [_name, _kcal, _p, _c, _f]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final kcal = parseAmount(_kcal.text);
    if (kcal == null || kcal <= 0) return;
    final actions = LogActions(ref, context);
    final nav = Navigator.of(context);
    final day = widget.day ?? dayOf(ref.read(clockProvider)());
    final name = _name.text.trim().isEmpty ? 'Quick calories' : _name.text.trim();
    await actions.add([
      LogDraft(
        name: name,
        slot: _slot,
        eatenAt: actions.timeFor(day, _slot),
        day: day,
        grams: 0,
        inline: true,
        nutrients: {NutrientKeys.energy: kcal, NutrientKeys.protein: parseAmount(_p.text), NutrientKeys.carbs: parseAmount(_c.text), NutrientKeys.fat: parseAmount(_f.text)},
      ),
    ], message: 'Added ${Fmt.kcal(kcal)} to ${_slot.label.toLowerCase()}');
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    Widget grams(TextEditingController ctl, String label) => Expanded(
          child: TextField(controller: ctl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: label, suffixText: 'g')),
        );
    return SheetScaffold(
      title: 'Quick calories',
      subtitle: 'A good guess beats a gap. Vitamins and minerals stay unknown.',
      footer: ValueListenableBuilder(
        valueListenable: _kcal,
        builder: (_, v, _) => FcButton(key: const Key('quick-save'), label: 'Add to ${_slot.label.toLowerCase()}', onPressed: (parseAmount(v.text) ?? 0) > 0 ? () => unawaited(_save()) : null),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          key: const Key('quick-kcal'),
          controller: _kcal,
          autofocus: true,
          textAlign: TextAlign.center,
          style: FcType.display.tabular.tint(c.textPrimary),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(hintText: '0', suffixText: 'kcal', filled: false),
          onSubmitted: (_) => unawaited(_save()),
        ),
        Gap.v16,
        FcSegmented<MealSlot>(values: MealSlot.values, selected: _slot, label: (s) => s.label, onChanged: (s) => setState(() => _slot = s)),
        Gap.v8,
        AnimatedSize(
          duration: Motion.of(context, Motion.base),
          curve: Motion.emphasized,
          alignment: Alignment.topCenter,
          child: !_more
              ? Align(alignment: Alignment.centerLeft, child: FcButton.tertiary(label: 'Add a name or macros', icon: FcIcons.add, onPressed: () => setState(() => _more = true)))
              : Column(children: [
                  Gap.v8,
                  TextField(controller: _name, decoration: const InputDecoration(labelText: 'What was it?')),
                  Gap.v12,
                  Row(children: [grams(_p, 'Protein'), Gap.h8, grams(_c, 'Carbs'), Gap.h8, grams(_f, 'Fat')]),
                ]),
        ),
      ]),
    );
  }
}

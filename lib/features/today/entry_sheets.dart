import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:material_ui/material_ui.dart';

/// Edit grams / meal / time of a logged entry, or delete it.
Future<void> showEditEntrySheet(
  BuildContext context,
  WidgetRef ref,
  LogEntry e,
) => showFcSheet<void>(context, builder: (_) => _EditEntry(entry: e));

class _EditEntry extends ConsumerStatefulWidget {
  const _EditEntry({required this.entry});
  final LogEntry entry;
  @override
  ConsumerState<_EditEntry> createState() => _EditEntryState();
}

class _EditEntryState extends ConsumerState<_EditEntry> {
  late final _grams = TextEditingController(
    text: widget.entry.grams.round().toString(),
  );
  late MealSlot _slot = widget.entry.mealSlot;
  late TimeOfDay _time = TimeOfDay.fromDateTime(widget.entry.eatenAt);

  @override
  void dispose() {
    _grams.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final g = double.tryParse(_grams.text.replaceAll(',', '.'));
    final d = widget.entry.eatenAt;
    await ref
        .read(logRepoProvider)
        .update(
          widget.entry.id,
          grams: g != null && g > 0 ? g : null,
          slot: _slot,
          eatenAt: DateTime(d.year, d.month, d.day, _time.hour, _time.minute),
        );
    ref.read(appActionsProvider).changed();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    await ref.read(logRepoProvider).delete(widget.entry.id);
    ref.read(appActionsProvider).changed();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final e = widget.entry;
    final g = double.tryParse(_grams.text) ?? e.grams;
    final f = e.grams > 0 ? g / e.grams : 1;
    return SheetScaffold(
      title: e.name,
      footer: e.external
          ? null
          : Row(
              children: [
                Expanded(
                  child: FcButton.destructive(
                    label: 'Delete',
                    icon: FcIcons.delete,
                    onPressed: _delete,
                  ),
                ),
                Gap.h12,
                Expanded(
                  flex: 2,
                  child: FcButton(label: 'Save', onPressed: _save),
                ),
              ],
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CountUp(e.kcal * f, style: FcType.title1.tint(c.textPrimary)),
              Gap.h4,
              Padding(
                padding: Insets.only(b: Space.x1),
                child: Text(
                  'kcal',
                  style: FcType.subhead.tint(c.textSecondary),
                ),
              ),
              Gap.h16,
              Padding(
                padding: Insets.only(b: Space.x1),
                child: Text(
                  'P ${((e.nutrients[NutrientKeys.protein] ?? 0) * f).round()} g',
                  style: FcType.subhead.tabular.tint(c.protein),
                ),
              ),
            ],
          ),
          if (e.external) ...[
            Gap.v12,
            Text(
              'Imported from Apple Health — edit it in the app that created it.',
              style: FcType.subhead.tint(c.textSecondary),
            ),
          ] else ...[
            Gap.v16,
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _grams,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      suffixText: 'g',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                Gap.h12,
                FcButton.secondary(
                  expand: false,
                  icon: FcIcons.timer,
                  label: _time.format(context),
                  onPressed: () async {
                    final tm = await showTimePicker(
                      context: context,
                      initialTime: _time,
                    );
                    if (tm != null) setState(() => _time = tm);
                  },
                ),
              ],
            ),
            Gap.v16,
            FcSegmented<MealSlot>(
              values: MealSlot.values,
              selected: _slot,
              label: (s) => s.label,
              onChanged: (s) => setState(() => _slot = s),
            ),
          ],
        ],
      ),
    );
  }
}

/// Calories (and optional macros) without a food: unknown micros stay null.
Future<void> showQuickAddSheet(
  BuildContext context,
  WidgetRef ref, {
  MealSlot? slot,
  DateTime? day,
}) => showFcSheet<void>(
  context,
  builder: (_) => _QuickAdd(slot: slot, day: day),
);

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
  late MealSlot _slot =
      widget.slot ?? MealSlot.fromTime(ref.read(clockProvider)());

  @override
  void dispose() {
    for (final c in [_name, _kcal, _p, _c, _f]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _num(TextEditingController c) =>
      double.tryParse(c.text.replaceAll(',', '.'));

  Future<void> _save() async {
    final kcal = _num(_kcal);
    if (kcal == null || kcal <= 0) return;
    final now = ref.read(clockProvider)();
    final day = widget.day ?? now;
    final at = DateTime(day.year, day.month, day.day, now.hour, now.minute);
    await ref
        .read(logRepoProvider)
        .add(
          LogDraft(
            name: _name.text.trim().isEmpty ? 'Quick add' : _name.text.trim(),
            slot: _slot,
            eatenAt: at,
            grams: 0,
            inline: true,
            nutrients: {
              NutrientKeys.energy: kcal,
              NutrientKeys.protein: _num(_p),
              NutrientKeys.carbs: _num(_c),
              NutrientKeys.fat: _num(_f),
            },
          ),
        );
    ref.read(appActionsProvider).changed();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    Widget field(
      TextEditingController ctl,
      String label,
      String suffix, {
      Key? key,
    }) => Expanded(
      child: TextField(
        key: key,
        controller: ctl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, suffixText: suffix),
      ),
    );
    return SheetScaffold(
      title: 'Quick add',
      subtitle:
          'Calories without a food. Micronutrients stay “unknown” (not zero).',
      footer: FcButton(
        key: const Key('quick-save'),
        label: 'Add',
        onPressed: () => unawaited(_save()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'What was it? (optional)',
            ),
          ),
          Gap.v12,
          Row(
            children: [
              field(_kcal, 'Calories', 'kcal', key: const Key('quick-kcal')),
            ],
          ),
          Gap.v12,
          Row(
            children: [
              field(_p, 'Protein', 'g'),
              Gap.h8,
              field(_c, 'Carbs', 'g'),
              Gap.h8,
              field(_f, 'Fat', 'g'),
            ],
          ),
          Gap.v16,
          FcSegmented<MealSlot>(
            values: MealSlot.values,
            selected: _slot,
            label: (s) => s.label,
            onChanged: (s) => setState(() => _slot = s),
          ),
        ],
      ),
    );
  }
}

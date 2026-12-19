import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:material_ui/material_ui.dart';

/// Edit grams / meal / time of a logged entry, or delete it.
Future<void> showEditEntrySheet(BuildContext context, WidgetRef ref, LogEntry e) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _EditEntry(entry: e),
    );

class _EditEntry extends ConsumerStatefulWidget {
  const _EditEntry({required this.entry});
  final LogEntry entry;
  @override
  ConsumerState<_EditEntry> createState() => _EditEntryState();
}

class _EditEntryState extends ConsumerState<_EditEntry> {
  late final _grams = TextEditingController(text: widget.entry.grams.round().toString());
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
    await ref.read(logRepoProvider).update(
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
    final t = Theme.of(context);
    final e = widget.entry;
    final g = double.tryParse(_grams.text) ?? e.grams;
    final f = e.grams > 0 ? g / e.grams : 1;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(e.name, style: t.textTheme.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Text('${Fmt.kcal(e.kcal * f)} · P ${((e.nutrients[NutrientKeys.protein] ?? 0) * f).round()} g', style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        if (e.external) ...[
          const SizedBox(height: 12),
          const Text('Imported from Apple Health — edit it in the app that created it.'),
        ] else ...[
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _grams,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Amount', suffixText: 'g'),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final tm = await showTimePicker(context: context, initialTime: _time);
                if (tm != null) setState(() => _time = tm);
              },
              icon: const Icon(Icons.schedule),
              label: Text(_time.format(context)),
            ),
          ]),
          const SizedBox(height: 12),
          SegmentedButton<MealSlot>(
            segments: [for (final s in MealSlot.values) ButtonSegment(value: s, label: Text(s.label, style: const TextStyle(fontSize: 12)))],
            selected: {_slot},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _slot = s.first),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: _delete, icon: const Icon(Icons.delete_outline), label: const Text('Delete'))),
            const SizedBox(width: 12),
            Expanded(child: FilledButton(onPressed: _save, child: const Text('Save'))),
          ]),
        ],
      ]),
    );
  }
}

/// Calories (and optional macros) without a food: unknown micros stay null.
Future<void> showQuickAddSheet(BuildContext context, WidgetRef ref, {MealSlot? slot, DateTime? day}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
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
  late MealSlot _slot = widget.slot ?? MealSlot.fromTime(ref.read(clockProvider)());

  @override
  void dispose() {
    for (final c in [_name, _kcal, _p, _c, _f]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _num(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '.'));

  Future<void> _save() async {
    final kcal = _num(_kcal);
    if (kcal == null || kcal <= 0) return;
    final now = ref.read(clockProvider)();
    final day = widget.day ?? now;
    final at = DateTime(day.year, day.month, day.day, now.hour, now.minute);
    await ref.read(logRepoProvider).add(LogDraft(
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
        ));
    ref.read(appActionsProvider).changed();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    Widget field(TextEditingController c, String label, String suffix, {Key? key}) => Expanded(
          child: TextField(key: key, controller: c, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: label, suffixText: suffix)),
        );
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Quick add', style: t.textTheme.titleLarge),
        const SizedBox(height: 12),
        TextField(controller: _name, decoration: const InputDecoration(labelText: 'What was it? (optional)')),
        const SizedBox(height: 12),
        Row(children: [field(_kcal, 'Calories', 'kcal', key: const Key('quick-kcal'))]),
        const SizedBox(height: 12),
        Row(children: [field(_p, 'Protein', 'g'), const SizedBox(width: 8), field(_c, 'Carbs', 'g'), const SizedBox(width: 8), field(_f, 'Fat', 'g')]),
        const SizedBox(height: 12),
        Wrap(spacing: 8, children: [
          for (final s in MealSlot.values) ChoiceChip(label: Text(s.label), selected: _slot == s, onSelected: (_) => setState(() => _slot = s)),
        ]),
        const SizedBox(height: 8),
        Text('Micronutrients stay "unknown" (not zero) for quick adds.', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, child: FilledButton(key: const Key('quick-save'), onPressed: () => unawaited(_save()), child: const Text('Add'))),
      ]),
    );
  }
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/repos/supplement_repository.dart';
import 'package:forkcast/domain/capture/food_json.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/nutrients/supplements.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
import 'package:forkcast/features/pantry/supplements.dart';
import 'package:material_ui/material_ui.dart';

/// Create or edit a supplement: a name and what one dose holds.
class SupplementScreen extends ConsumerStatefulWidget {
  const SupplementScreen({super.key, this.id, this.nutrientKey});
  final int? id;

  /// The jar this was opened from: its amount is asked first.
  final String? nutrientKey;

  @override
  ConsumerState<SupplementScreen> createState() => _SupplementScreenState();
}

class _SupplementScreenState extends ConsumerState<SupplementScreen> {
  final _name = TextEditingController();
  final _values = {for (final n in SupplementFacts.nutrients) n.key: TextEditingController()};
  final _units = {for (final n in SupplementFacts.nutrients) n.key: SupplementFacts.units(n.key).first};

  /// Shown on their own; the rest waits behind a button. Empty shows all.
  Set<String> _first = {};
  bool _all = false;

  @override
  void initState() {
    super.initState();
    final key = widget.nutrientKey;
    if (key != null) {
      _first = {key};
      _name.text = _plainName(key);
    }
    if (widget.id != null) unawaited(_load());
  }

  /// "Vitamin A" rather than "Vitamin A (RAE)".
  static String _plainName(String key) => NutrientCatalog.byKey[key]!.name.split(' (').first;

  static String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : double.parse(v.toStringAsFixed(3)).toString();

  Future<void> _load() async {
    final s = await ref.read(supplementRepoProvider).get(widget.id!);
    if (s == null || !mounted) return;
    setState(() {
      _name.text = s.name;
      _fill(s.nutrients);
    });
  }

  /// Amounts are in catalog units, so every row goes back to the unit worth 1.
  void _fill(NutrientMap m) {
    for (final e in _values.entries) {
      final v = m[e.key];
      e.value.text = v == null ? '' : _fmt(v);
      if (v != null) _units[e.key] = SupplementFacts.units(e.key).firstWhere((u) => u.factor == 1);
    }
    _first = {for (final e in m.entries) if (_values.containsKey(e.key) && e.value != null) e.key};
  }

  @override
  void dispose() {
    _name.dispose();
    for (final c in _values.values) {
      c.dispose();
    }
    super.dispose();
  }

  NutrientMap get _perDose => {
        for (final e in _values.entries)
          if (double.tryParse(e.value.text.trim().replaceAll(',', '.')) case final v? when v > 0) e.key: v * _units[e.key]!.factor,
      };

  Future<void> _save() async {
    final name = _name.text.trim();
    final dose = _perDose;
    if (name.isEmpty || dose.isEmpty) {
      showToast(context, name.isEmpty ? 'Give it a name.' : 'Enter at least one amount from the label.');
      return;
    }
    final repo = ref.read(supplementRepoProvider);
    if (widget.id == null) {
      await repo.create(name, dose, now: ref.read(clockProvider)());
    } else {
      await repo.update(widget.id!, name, dose);
    }
    ref.read(appActionsProvider).changed();
    if (!mounted) return;
    showToast(context, 'Saved $name');
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final repo = ref.read(supplementRepoProvider);
    final app = ref.read(appActionsProvider);
    final id = widget.id!;
    await repo.setArchived(id, archived: true);
    app.changed();
    if (!mounted) return;
    showToast(context, 'Deleted ${_name.text}', icon: FcIcons.delete, action: 'Undo', onAction: () => unawaited(repo.setArchived(id, archived: false).then((_) => app.changed())));
    Navigator.pop(context);
  }

  Future<void> _copyRequest() async {
    await Clipboard.setData(ClipboardData(text: SupplementFacts.jsonTemplate));
    if (mounted) showToast(context, 'Copied. Send it to your AI chat with a photo of the label.');
  }

  Future<void> _pasteAnswer() async {
    final text = await PasteFlow.readClipboardOrAsk(context, title: 'Paste the answer', hint: '{"name":"", "nutrients":{…}}', action: 'Fill form');
    if (text == null || !mounted) return;
    try {
      final r = SupplementFacts.parse(text);
      setState(() {
        if (r.name != null) _name.text = r.name!;
        _fill(r.nutrients);
      });
      showToast(context, 'Filled in ${plural(r.nutrients.length, 'amount')}. Check them against the label, then save.');
    } on FoodJsonException catch (e) {
      showToast(context, e.message);
    }
  }

  Widget _field(Nutrient n) {
    final c = context.fc;
    final units = SupplementFacts.units(n.key);
    final unitStyle = FcType.subhead.tint(c.textSecondary);
    return Padding(
      padding: Insets.fromLTRB(Space.x4, Space.x1, Space.x3, Space.x1),
      child: Row(children: [
        Expanded(child: Text(_plainName(n.key), style: FcType.body.tint(c.textPrimary))),
        SizedBox(
          width: Space.x20,
          child: Semantics(
            label: '${_plainName(n.key)}, amount in one dose',
            child: TextField(
            key: Key('dose-${n.key}'),
            controller: _values[n.key],
            textAlign: TextAlign.end,
            style: FcType.body.tabular.tint(c.textPrimary),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(hintText: '—', isDense: true, filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none),
            onChanged: (_) => setState(() {}),
          )),
        ),
        Gap.h8,
        if (units.length == 1)
          SizedBox(width: Space.x10, child: Text(units.single.label, style: unitStyle))
        else
          DropdownButtonHideUnderline(
            child: DropdownButton<SupplementUnit>(
              key: Key('unit-${n.key}'),
              value: units.firstWhere((u) => u.label == _units[n.key]!.label),
              borderRadius: Radii.cardR,
              dropdownColor: c.surface2,
              style: unitStyle,
              icon: Icon(FcIcons.down, size: Sizes.iconSmall, color: c.textTertiary),
              items: [for (final u in units) DropdownMenuItem(value: u, child: Text(u.label))],
              onChanged: (u) => setState(() => _units[n.key] = u!),
            ),
          ),
      ]),
    );
  }

  Widget _group(List<Nutrient> list) {
    final c = context.fc;
    return DecoratedBox(
      decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.cardR, boxShadow: Elevation.soft(c.shadow)),
      child: Column(children: [
        for (final (i, n) in list.indexed) ...[
          if (i > 0) Padding(padding: Insets.only(l: Space.x4), child: Divider(height: Elevation.hairline, color: c.border)),
          _field(n),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final first = [for (final n in SupplementFacts.nutrients) if (_first.isEmpty || _first.contains(n.key)) n];
    final rest = [for (final n in SupplementFacts.nutrients) if (!first.contains(n)) n];
    final targets = ref.watch(dashboardProvider).value?.nutrientTargets ?? const {};
    final dose = NutrientTotals.of(const [], supplements: [_perDose]);
    final over = [
      for (final n in SupplementFacts.nutrients)
        if (targets[n.key] case final t? when t.exceedsUl(dose)) (n, t),
    ];
    // Every amount is on screen: the shortcut goes first, not under the list.
    final everything = rest.isEmpty;
    final label = FcCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('A long label?', style: FcType.headline.tint(c.textPrimary)),
        Gap.v4,
        Text('Copy the request, send it to your AI chat with a photo of the label, then paste the answer here.', style: FcType.subhead.tint(c.textSecondary)),
        Gap.v12,
        Row(children: [
          Expanded(child: FcButton.secondary(label: 'Copy request', onPressed: _copyRequest)),
          Gap.h8,
          Expanded(child: FcButton.secondary(key: const Key('supplement-paste'), label: 'Paste answer', onPressed: _pasteAnswer)),
        ]),
      ]),
    );
    return FcDetailPage(
      title: widget.id == null ? 'New supplement' : 'Edit supplement',
      actions: [if (widget.id != null) FcIconButton(key: const Key('supplement-delete'), icon: FcIcons.delete, label: 'Delete this supplement', onPressed: () => unawaited(_delete()))],
      bottomBar: StickyActionBar(child: FcButton(key: const Key('supplement-save'), label: 'Save supplement', onPressed: _save)),
      body: ListView(padding: Insets.screenList, children: [
        Gap.v8,
        TextField(key: const Key('supplement-name'), controller: _name, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Name')),
        Gap.v24,
        if (everything) ...[label, Gap.v24],
        SectionHeader('In one dose', padding: Insets.only(b: Space.x2)),
        _group(first),
        for (final (n, t) in over) ...[
          Gap.v8,
          Text('${_plainName(n.key)}: one dose is above ${upperLimitText(t)}. Check the amount and the unit.', style: FcType.footnote.tint(c.warning)),
        ],
        Padding(
          padding: Insets.fromLTRB(Space.x1, Space.x2, Space.x1, 0),
          child: Text('Copy the amounts from the label. If a dose is two tablets, enter what both hold together.', style: FcType.footnote.tint(c.textSecondary)),
        ),
        if (rest.isNotEmpty) ...[
          Gap.v12,
          Align(
            alignment: Alignment.centerLeft,
            child: FcButton.tertiary(
              key: const Key('supplement-more'),
              label: _all ? 'Hide the others' : 'It holds more than that',
              icon: _all ? FcIcons.remove : FcIcons.add,
              onPressed: () => setState(() => _all = !_all),
            ),
          ),
          if (_all) ...[Gap.v8, _group(rest)],
        ],
        if (!everything) ...[Gap.v24, label],
      ]),
    );
  }
}

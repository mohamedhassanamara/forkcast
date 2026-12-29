import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/domain/capture/food_json.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
import 'package:forkcast/features/foods/food_icon_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Create or edit a custom food, entered per 100 g or per serving.
class CustomFoodScreen extends ConsumerStatefulWidget {
  const CustomFoodScreen({super.key, this.foodId, this.initialName});
  final int? foodId;
  final String? initialName;

  @override
  ConsumerState<CustomFoodScreen> createState() => _CustomFoodScreenState();
}

class _CustomFoodScreenState extends ConsumerState<CustomFoodScreen> {
  late final _name = TextEditingController(text: widget.initialName ?? '');
  final _brand = TextEditingController();
  final _serving = TextEditingController();
  final Map<String, TextEditingController> _values = {for (final n in NutrientCatalog.all) n.key: TextEditingController()};
  bool _perServing = false;
  bool _showMicros = false;

  /// Picked by hand; null follows the name.
  FoodArt? _icon;

  static const _main = [NutrientKeys.energy, NutrientKeys.protein, NutrientKeys.carbs, NutrientKeys.fat, NutrientKeys.fiber, NutrientKeys.sugars, NutrientKeys.satFat, NutrientKeys.sodium];

  @override
  void initState() {
    super.initState();
    if (widget.foodId != null) unawaited(_load());
  }

  Future<void> _load() async {
    final d = await ref.read(foodRepoProvider).detail(widget.foodId!);
    if (d == null || !mounted) return;
    setState(() {
      _name.text = d.food.name;
      _brand.text = d.food.brand ?? '';
      _icon = FoodArt.values.asNameMap()[d.food.icon];
      if (d.food.defaultServingG != null) _serving.text = d.food.defaultServingG!.round().toString();
      for (final e in d.per100.entries) {
        if (e.value != null) _values[e.key]?.text = _fmt(e.value!);
      }
    });
  }

  static String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(2);

  @override
  void dispose() {
    for (final c in [_name, _brand, _serving, ..._values.values]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _num(String key) => double.tryParse(_values[key]!.text.replaceAll(',', '.'));

  Future<void> _save() async {
    final name = _name.text.trim();
    final serving = double.tryParse(_serving.text.replaceAll(',', '.'));
    if (name.isEmpty || _num(NutrientKeys.energy) == null) {
      showToast(context, 'Name and calories are required.');
      return;
    }
    if (_perServing && (serving == null || serving <= 0)) {
      showToast(context, 'Enter the serving size in grams.');
      return;
    }
    final raw = <String, double?>{for (final k in _values.keys) if (_values[k]!.text.trim().isNotEmpty) k: _num(k)};
    final per100 = _perServing ? NutrientMath.toPer100(raw, serving!) : raw;
    final atwater = NutrientMath.atwater(per100);
    final kcal = per100[NutrientKeys.energy] ?? 0;
    final foods = ref.read(foodRepoProvider);
    if (widget.foodId == null) {
      await foods.createFood(name: name, brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(), source: FoodSource.custom, per100: per100, defaultServingG: serving, icon: _icon?.name);
    } else {
      await foods.updateFood(widget.foodId!, name: name, brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(), per100: per100, defaultServingG: serving, icon: _icon?.name);
    }
    ref.read(appActionsProvider).changed();
    if (!mounted) return;
    Navigator.pop(context);
    if (kcal > 15 && (atwater - kcal).abs() / kcal > 0.2) {
      showToast(context, 'Saved. Protein, carbs and fat add up to ${atwater.round()} kcal per 100 g, not ${kcal.round()}. Worth a second look at the label.');
    } else {
      showToast(context, 'Saved $name');
    }
  }

  Future<void> _copyTemplate() async {
    await Clipboard.setData(ClipboardData(text: foodJsonTemplate));
    if (mounted) showToast(context, 'Copied. Send it to your AI chat with a photo of the label.');
  }

  Future<void> _pasteJson() async {
    final text = await PasteFlow.readClipboardOrAsk(context, title: 'Paste food JSON', hint: '{"schema":"forkcast.food.v1", …}', action: 'Fill form');
    if (text == null || !mounted) return;
    final FoodJson food;
    try {
      food = parseFoodJson(text);
    } on FoodJsonException catch (e) {
      showToast(context, e.message);
      return;
    }
    setState(() {
      if (food.name != null) _name.text = food.name!;
      if (food.brand != null) _brand.text = food.brand!;
      _serving.text = food.servingG == null ? '' : _fmt(food.servingG!);
      _perServing = food.perServing;
      // The JSON describes the whole food: fields it leaves out become unknown.
      for (final e in _values.entries) {
        final v = food.nutrients[e.key];
        e.value.text = v == null ? '' : _fmt(v);
      }
      if (food.nutrients.keys.any((k) => !_main.contains(k))) _showMicros = true;
    });
    final n = food.nutrients.length;
    showToast(context, food.warnings.isNotEmpty ? food.warnings.first : 'Filled $n nutrient${n == 1 ? '' : 's'} in. Check them, then save.');
  }

  Widget _field(String key) {
    final c = context.fc;
    final n = NutrientCatalog.byKey[key]!;
    return Padding(
      padding: Insets.fromLTRB(Space.x4, Space.x1, Space.x3, Space.x1),
      child: Row(children: [
        Expanded(child: Text(n.name, style: FcType.body.tint(c.textPrimary))),
        SizedBox(
          width: Space.x10 * 2 + Space.x5,
          child: TextField(
            key: Key('nutrient-$key'),
            controller: _values[key],
            textAlign: TextAlign.end,
            style: FcType.body.tabular.tint(c.textPrimary),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(hintText: '—', isDense: true, filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none),
            onChanged: key == NutrientKeys.energy ? (_) => setState(() {}) : null,
          ),
        ),
        SizedBox(width: Space.x10, child: Text(n.unit.symbol, style: FcType.subhead.tint(c.textSecondary))),
      ]),
    );
  }

  Widget _group(List<Widget> rows, BuildContext context) {
    final c = context.fc;
    return DecoratedBox(
      decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.cardR, boxShadow: Elevation.soft(c.shadow)),
      child: Column(children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) Padding(padding: Insets.only(l: Space.x4), child: Divider(height: Elevation.hairline, color: c.border)),
          rows[i],
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return FcDetailPage(
      title: widget.foodId == null ? 'New food' : 'Edit food',
      bottomBar: StickyActionBar(child: FcButton(key: const Key('food-save'), label: 'Save food', onPressed: _save)),
      body: ListView(
        padding: Insets.screenList,
        children: [
          FcCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(FcIcons.paste, size: Sizes.icon, color: c.textSecondary),
                Gap.h8,
                Expanded(child: Text('Let an assistant read the label', style: FcType.headline.tint(c.textPrimary))),
              ]),
              Gap.v4,
              Text(
                'Copy the request, send it to your AI chat with a photo of the label, then paste the answer here.',
                style: FcType.subhead.tint(c.textSecondary),
              ),
              Gap.v12,
              Row(children: [
                Expanded(child: FcButton.secondary(key: const Key('food-json-copy'), label: 'Copy request', onPressed: _copyTemplate)),
                Gap.h8,
                Expanded(child: FcButton.secondary(key: const Key('food-json-paste'), label: 'Paste answer', onPressed: _pasteJson)),
              ]),
            ]),
          ),
          Gap.v24,
          Row(children: [
            // The guess follows the name while you type.
            ValueListenableBuilder(
              valueListenable: _name,
              builder: (_, name, _) => FoodIconButton(name: name.text, picked: _icon, onChanged: (v) => setState(() => _icon = v)),
            ),
            Gap.h12,
            Expanded(child: TextField(key: const Key('food-name'), controller: _name, decoration: const InputDecoration(labelText: 'Name'))),
          ]),
          Gap.v12,
          TextField(controller: _brand, decoration: const InputDecoration(labelText: 'Brand (optional)')),
          Gap.v12,
          TextField(
            controller: _serving,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Serving size (optional)', suffixText: 'g'),
          ),
          Gap.v24,
          SectionHeader('Nutrition', padding: Insets.only(b: Space.x2)),
          FcSegmented<bool>(values: const [false, true], selected: _perServing, label: (v) => v ? 'Per serving' : 'Per 100 g', onChanged: (v) => setState(() => _perServing = v)),
          Gap.v12,
          _group([for (final k in _main) _field(k)], context),
          Padding(
            padding: Insets.fromLTRB(Space.x1, Space.x2, Space.x1, 0),
            child: Text('Leave a field empty if the label doesn’t list it. Empty means unknown, not zero.', style: FcType.footnote.tint(c.textTertiary)),
          ),
          Gap.v16,
          Align(
            alignment: Alignment.centerLeft,
            child: FcButton.tertiary(
              label: _showMicros ? 'Hide vitamins and minerals' : 'Add vitamins and minerals',
              icon: _showMicros ? FcIcons.remove : FcIcons.add,
              onPressed: () => setState(() => _showMicros = !_showMicros),
            ),
          ),
          if (_showMicros) ...[
            Gap.v8,
            _group([for (final n in NutrientCatalog.all.where((n) => !_main.contains(n.key))) _field(n.key)], context),
          ],
        ],
      ),
    );
  }
}

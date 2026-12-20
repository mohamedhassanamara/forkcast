import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/domain/capture/food_json.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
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
      showSnack(context, 'Name and calories are required.');
      return;
    }
    if (_perServing && (serving == null || serving <= 0)) {
      showSnack(context, 'Enter the serving size in grams.');
      return;
    }
    final raw = <String, double?>{for (final k in _values.keys) if (_values[k]!.text.trim().isNotEmpty) k: _num(k)};
    final per100 = _perServing ? NutrientMath.toPer100(raw, serving!) : raw;
    final atwater = NutrientMath.atwater(per100);
    final kcal = per100[NutrientKeys.energy] ?? 0;
    final foods = ref.read(foodRepoProvider);
    if (widget.foodId == null) {
      await foods.createFood(name: name, brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(), source: FoodSource.custom, per100: per100, defaultServingG: serving);
    } else {
      await foods.updateFood(widget.foodId!, name: name, brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(), per100: per100, defaultServingG: serving);
    }
    ref.read(appActionsProvider).changed();
    if (!mounted) return;
    Navigator.pop(context);
    if (kcal > 15 && (atwater - kcal).abs() / kcal > 0.2) {
      showSnack(context, 'Saved. Note: macros add up to ${atwater.round()} kcal per 100 g, not ${kcal.round()} — double-check the label.');
    } else {
      showSnack(context, 'Saved $name');
    }
  }

  Future<void> _copyTemplate() async {
    await Clipboard.setData(ClipboardData(text: foodJsonTemplate));
    if (mounted) showSnack(context, 'Template copied. Fill it in, or give it to an AI with a photo of the label.');
  }

  Future<void> _pasteJson() async {
    final text = await PasteFlow.readClipboardOrAsk(context, title: 'Paste food JSON', hint: '{"schema":"forkcast.food.v1", …}', action: 'Fill form');
    if (text == null || !mounted) return;
    final FoodJson food;
    try {
      food = parseFoodJson(text);
    } on FoodJsonException catch (e) {
      showSnack(context, e.message);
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
    showSnack(context, food.warnings.isNotEmpty ? food.warnings.first : 'Filled $n nutrient${n == 1 ? '' : 's'} from JSON. Check the values, then save.');
  }

  Widget _field(String key) {
    final n = NutrientCatalog.byKey[key]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        key: Key('nutrient-$key'),
        controller: _values[key],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: n.name, suffixText: n.unit.symbol, isDense: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.foodId == null ? 'Create food' : 'Edit food'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'Fill from JSON',
            icon: Icons.data_object,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                'Copy the template, fill it in yourself or give it to an AI with a photo of the label, then paste the result.',
                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                OutlinedButton.icon(key: const Key('food-json-copy'), onPressed: _copyTemplate, icon: const Icon(Icons.copy, size: 18), label: const Text('Copy template')),
                FilledButton.tonalIcon(key: const Key('food-json-paste'), onPressed: _pasteJson, icon: const Icon(Icons.content_paste, size: 18), label: const Text('Paste JSON')),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          TextField(key: const Key('food-name'), controller: _name, decoration: const InputDecoration(labelText: 'Name')),
          const SizedBox(height: 10),
          TextField(controller: _brand, decoration: const InputDecoration(labelText: 'Brand (optional)')),
          const SizedBox(height: 10),
          TextField(
            controller: _serving,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Serving size (optional)', suffixText: 'g'),
          ),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: const [ButtonSegment(value: false, label: Text('Per 100 g')), ButtonSegment(value: true, label: Text('Per serving'))],
            selected: {_perServing},
            onSelectionChanged: (s) => setState(() => _perServing = s.first),
          ),
          const SizedBox(height: 8),
          Text('Leave a field empty if the label doesn’t list it — empty means unknown, not zero.', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          for (final k in _main) _field(k),
          TextButton.icon(
            onPressed: () => setState(() => _showMicros = !_showMicros),
            icon: Icon(_showMicros ? Icons.expand_less : Icons.expand_more),
            label: Text(_showMicros ? 'Hide vitamins & minerals' : 'Add vitamins & minerals'),
          ),
          if (_showMicros)
            for (final n in NutrientCatalog.all.where((n) => !_main.contains(n.key))) _field(n.key),
          const SizedBox(height: 12),
          if (_num(NutrientKeys.energy) != null)
            Text('Preview: ${Fmt.kcal(_num(NutrientKeys.energy)!)} ${_perServing ? 'per serving' : 'per 100 g'}', style: t.textTheme.bodySmall),
          const SizedBox(height: 16),
          FilledButton(key: const Key('save-food'), onPressed: _save, child: const Text('Save food')),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/services/label_reader.dart';
import 'package:forkcast/domain/capture/food_json.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/label/label_parser.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
import 'package:forkcast/features/foods/food_icon_picker.dart';
import 'package:forkcast/features/photo/food_photo_screen.dart' show takePhoto;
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

  /// The photographed label, shown while its values are checked.
  Uint8List? _photo;
  bool _reading = false;
  List<String> _notes = const [];

  /// Values read from the photo that don't fit the rest.
  final _doubtful = <String>{};

  /// Picked by hand; null follows the name.
  FoodLook? _icon;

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
      _icon = FoodLook.parse(d.food.icon);
      if (d.food.defaultServingG != null) _serving.text = d.food.defaultServingG!.round().toString();
      for (final e in d.per100.entries) {
        if (e.value != null) _values[e.key]?.text = _fmt(e.value!);
      }
    });
  }

  static String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');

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
      await foods.createFood(name: name, brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(), source: FoodSource.custom, per100: per100, defaultServingG: serving, icon: _icon?.key);
    } else {
      await foods.updateFood(widget.foodId!, name: name, brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(), per100: per100, defaultServingG: serving, icon: _icon?.key);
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

  Future<void> _readLabel() async {
    final photo = await takePhoto(
      context,
      ref,
      title: 'Photo of the label',
      subtitle: 'Get close to the nutrition table and keep it flat. The photo stays on your phone and isn’t kept.',
      side: DeviceLabelReader.side.toDouble(),
    );
    if (photo == null || !mounted) return;
    setState(() => _reading = true);
    LabelRead? label;
    try {
      label = await ref.read(labelReaderProvider).read(photo);
    } on Object catch (e) {
      debugPrint('Label not read: $e');
    }
    if (!mounted) return;
    setState(() {
      _reading = false;
      if (label == null) return;
      _photo = photo;
      _notes = label.notes;
      _doubtful
        ..clear()
        ..addAll(label.check);
      _perServing = label.perServing;
      _serving.text = label.servingG == null ? '' : _fmt(label.servingG!);
      _fill(label.nutrients);
    });
    if (label == null) showToast(context, 'I couldn’t find a nutrition table. Try closer, flat and in good light.', icon: FcIcons.camera);
  }

  /// A label or a pasted food describes the whole food: what it leaves out becomes unknown.
  void _fill(Map<String, double> nutrients) {
    for (final e in _values.entries) {
      final v = nutrients[e.key];
      e.value.text = v == null ? '' : _fmt(v);
    }
    if (nutrients.keys.any((k) => !_main.contains(k))) _showMicros = true;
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
      _photo = null;
      _notes = const [];
      _doubtful.clear();
      _fill(food.nutrients);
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
        if (_doubtful.contains(key)) Icon(FcIcons.warning, size: Sizes.icon, color: c.warning, semanticLabel: 'Check this value'),
        SizedBox(
          width: Space.x10 * 2 + Space.x5,
          child: TextField(
            key: Key('nutrient-$key'),
            controller: _values[key],
            textAlign: TextAlign.end,
            style: FcType.body.tabular.tint(c.textPrimary),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(hintText: '—', isDense: true, filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none),
            onChanged: key == NutrientKeys.energy || _doubtful.contains(key) ? (_) => setState(() => _doubtful.remove(key)) : null,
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
          _LabelCard(photo: _photo, reading: _reading, notes: _notes, doubtful: _doubtful.length, onRead: () => unawaited(_readLabel())),
          Gap.v12,
          FcCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(FcIcons.paste, size: Sizes.icon, color: c.textSecondary),
                Gap.h8,
                Expanded(child: Text('Or ask your AI chat', style: FcType.headline.tint(c.textPrimary))),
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

/// Reads a label with the camera, then shows the photo next to the values to check.
class _LabelCard extends StatelessWidget {
  const _LabelCard({required this.photo, required this.reading, required this.notes, required this.doubtful, required this.onRead});
  final Uint8List? photo;
  final bool reading;
  final List<String> notes;
  final int doubtful;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final photo = this.photo;
    final title = reading
        ? 'Reading the label…'
        : photo == null
            ? 'Photograph the label'
            : doubtful == 0
                ? 'Compare with the label'
                : 'Check the marked value${doubtful == 1 ? '' : 's'}';
    return FcCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(FcIcons.camera, size: Sizes.icon, color: c.textSecondary),
          Gap.h8,
          Expanded(child: Text(title, style: FcType.headline.tint(c.textPrimary))),
        ]),
        Gap.v4,
        if (photo == null)
          Text('Forkcast reads the nutrition table on your phone and fills this in. You check it, then save.', style: FcType.subhead.tint(c.textSecondary))
        else ...[
          Text('A photo can be misread. Tap it to look closer.', style: FcType.subhead.tint(c.textSecondary)),
          for (final n in notes) ...[Gap.v4, Text(n, style: FcType.subhead.tint(c.textSecondary))],
          Gap.v12,
          Pressable(
            key: const Key('label-photo'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _LabelPhoto(photo), fullscreenDialog: true)),
            scale: .985,
            child: ClipRRect(
              borderRadius: Radii.cardR,
              child: AspectRatio(
                aspectRatio: 2,
                child: Image.memory(photo, fit: BoxFit.cover, semanticLabel: 'Your photo of the label', errorBuilder: (_, _, _) => ColoredBox(color: c.surface2)),
              ),
            ),
          ),
        ],
        Gap.v12,
        // Its own element, or VoiceOver takes the whole card for the button.
        Semantics(
          container: true,
          child: FcButton.secondary(key: const Key('label-read'), label: photo == null ? 'Read a label' : 'Read again', icon: FcIcons.camera, onPressed: reading ? null : onRead),
        ),
      ]),
    );
  }
}

class _LabelPhoto extends StatelessWidget {
  const _LabelPhoto(this.photo);
  final Uint8List photo;
  @override
  Widget build(BuildContext context) => FcDetailPage(
        title: 'Label',
        body: InteractiveViewer(maxScale: 6, child: Center(child: Image.memory(photo, semanticLabel: 'Your photo of the label'))),
      );
}

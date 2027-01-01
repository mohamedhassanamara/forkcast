import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/recipes/recipe_math.dart';
import 'package:forkcast/features/foods/food_picker.dart';
import 'package:forkcast/features/log/amount_editor.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/features/tour/tour_content.dart';
import 'package:forkcast/features/tour/tour_entry.dart';
import 'package:material_ui/material_ui.dart';

class _Ing {
  _Ing({required this.name, required this.per100, required this.grams, this.foodId, this.recipeId, this.spec});
  final String name;
  final NutrientMap per100;
  double grams;
  final int? foodId;
  final int? recipeId;
  final RecipeSpec? spec;

  RecipeIngredient get ingredient => spec != null ? RecipeIngredient.recipe(grams: grams, recipe: spec!) : RecipeIngredient.food(grams: grams, per100: per100);
}

/// Build a recipe from foods (and other recipes); cooked weight sets the
/// per-100 g values of the finished dish.
class RecipeComposerScreen extends ConsumerStatefulWidget {
  const RecipeComposerScreen({super.key, this.recipeId});
  final int? recipeId;
  @override
  ConsumerState<RecipeComposerScreen> createState() => _RecipeComposerScreenState();
}

class _RecipeComposerScreenState extends ConsumerState<RecipeComposerScreen> {
  final _name = TextEditingController();
  final _servings = TextEditingController(text: '4');
  final _cooked = TextEditingController();
  final _notes = TextEditingController();
  final List<_Ing> _items = [];

  @override
  void initState() {
    super.initState();
    if (widget.recipeId != null) unawaited(_load());
  }

  Future<void> _load() async {
    final r = await ref.read(foodRepoProvider).recipe(widget.recipeId!);
    if (r == null || !mounted) return;
    final foods = ref.read(foodRepoProvider);
    final loaded = <_Ing>[];
    for (final i in r.ingredients) {
      final sub = i.row.subRecipeId == null ? null : await foods.recipe(i.row.subRecipeId!);
      loaded.add(_Ing(name: i.name, per100: i.per100, grams: i.row.grams, foodId: i.row.foodId, recipeId: i.row.subRecipeId, spec: sub?.spec));
    }
    setState(() {
      _name.text = r.recipe.name;
      _servings.text = r.recipe.servings?.toStringAsFixed(0) ?? '';
      _cooked.text = r.recipe.cookedWeightG?.round().toString() ?? '';
      _notes.text = r.recipe.notes ?? '';
      _items.addAll(loaded);
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _servings, _cooked, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  RecipeSpec get _spec => RecipeSpec(ingredients: [for (final i in _items) i.ingredient], cookedWeightG: parseAmount(_cooked.text), servings: parseAmount(_servings.text));

  Future<void> _addIngredient() async {
    final hit = await pickFood(context, hint: 'Search ingredient or recipe', recipes: true, excludeRecipe: widget.recipeId);
    if (hit == null) return;
    final foods = ref.read(foodRepoProvider);
    if (hit.isRecipe) {
      final r = await foods.recipe(hit.id);
      if (r == null) return;
      if (!mounted) return;
      Haptics.light();
      Sounds.play(Sfx.plate);
      setState(() => _items.add(_Ing(name: r.recipe.name, per100: r.per100, grams: RecipeMath.servingGrams(r.spec) ?? 100, recipeId: hit.id, spec: r.spec)));
    } else {
      final d = await foods.detail(hit.id);
      if (d == null) return;
      if (!mounted) return;
      Haptics.light();
      Sounds.play(Sfx.plate);
      setState(() => _items.add(_Ing(name: d.food.name, per100: d.per100, grams: d.portions.isNotEmpty ? d.portions.first.grams : 100, foodId: hit.id)));
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _items.isEmpty) {
      showToast(context, 'Add a name and at least one ingredient.');
      return;
    }
    await ref
        .read(foodRepoProvider)
        .saveRecipe(
          id: widget.recipeId,
          name: _name.text.trim(),
          servings: parseAmount(_servings.text),
          cookedWeightG: parseAmount(_cooked.text),
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          ingredients: [for (final i in _items) (foodId: i.foodId, subRecipeId: i.recipeId, grams: i.grams, portionLabel: null)],
        );
    ref.read(appActionsProvider).changed();
    if (mounted) Navigator.pop(context);
  }

  void _remove(_Ing item) {
    final at = _items.indexOf(item);
    setState(() => _items.removeAt(at));
    showToast(context, 'Took out ${item.name}', action: 'Undo', onAction: () {
      if (mounted) setState(() => _items.insert(at.clamp(0, _items.length), item));
    });
  }

  void _step(int d) {
    final v = ((parseAmount(_servings.text) ?? 0) + d).clamp(1, 99);
    Haptics.tap();
    setState(() => _servings.text = v % 1 == 0 ? '${v.round()}' : '$v');
  }

  Future<void> _archive() async {
    final foods = ref.read(foodRepoProvider);
    final app = ref.read(appActionsProvider);
    final toast = Toaster.of(context);
    final nav = Navigator.of(context);
    await foods.archiveRecipe(widget.recipeId!);
    app.changed();
    nav.pop();
    toast.show('Removed ${_name.text}', icon: FcIcons.delete, action: 'Undo', onAction: () => unawaited(foods.unarchiveRecipe(widget.recipeId!).then((_) => app.changed())));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final spec = _spec;
    final per100 = RecipeMath.per100(spec);
    final perServing = RecipeMath.perServing(spec);
    final raw = spec.ingredients.fold<double>(0, (a, i) => a + i.grams);
    final cooked = spec.cookedWeightG;
    final hasServing = spec.servings != null && spec.servings! > 0 && raw > 0;
    final hero = hasServing ? perServing : per100;
    final servingG = RecipeMath.servingGrams(spec);
    final lost = cooked == null || cooked <= 0 || raw <= 0 ? null : raw - cooked;
    return FcDetailPage(
      title: widget.recipeId == null ? 'New recipe' : 'Edit recipe',
      actions: [
        const TourHelpButton(TourHelpTopic.recipeComposer),
        if (widget.recipeId != null) FcIconButton(icon: FcIcons.delete, label: 'Remove recipe', onPressed: () => unawaited(_archive())),
      ],
      bottomBar: StickyActionBar(child: FcButton(label: 'Save recipe', onPressed: _items.isEmpty ? null : _save)),
      body: Column(children: [
        // The dish and its numbers stay in view while you compose.
        Padding(
          padding: Insets.fromLTRB(Space.screen, 0, Space.screen, Space.x3),
          child: Row(children: [
            PlateView(
              items: [for (final i in _items) PlateItem(id: identityHashCode(i), art: ref.foodIcons.of(i.name, foodId: i.foodId), weight: i.grams)],
              progress: 0,
              showRim: false,
              size: Space.x20 * 1.9,
              semanticLabel: 'Dish with ${plural(_items.length, 'ingredient')}',
            ),
            Gap.h16,
            Expanded(
              child: _items.isEmpty
                  ? Text('Add what goes in. The dish and its numbers build up here.', style: FcType.body.tint(c.textSecondary))
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                FittedBox(fit: BoxFit.scaleDown, child: CountUp(hero[NutrientKeys.energy] ?? 0, style: FcType.display.tint(c.textPrimary))),
                Text(hasServing ? 'kcal per serving${servingG == null ? '' : ' of ${servingG.round()} g'}' : 'kcal per 100 g', style: FcType.subhead.tint(c.textSecondary)),
                Gap.v4,
                Text.rich(TextSpan(children: [
                  for (final (i, (label, key, color)) in [('protein', NutrientKeys.protein, c.protein), ('carbs', NutrientKeys.carbs, c.carbs), ('fat', NutrientKeys.fat, c.fat)].indexed) ...[
                    if (i > 0) const TextSpan(text: '  '),
                    TextSpan(text: '${(hero[key] ?? 0).round()}\u00a0g', style: FcType.subhead.semibold.tabular.tint(color)),
                    TextSpan(text: '\u00a0$label', style: FcType.footnote.tint(c.textSecondary)),
                  ],
                ])),
              ]),
            ),
          ]),
        ),
        Expanded(
          child: ListView(padding: Insets.screenList, children: [
            TextField(controller: _name, textCapitalization: TextCapitalization.sentences, style: FcType.title2.tint(c.textPrimary), decoration: const InputDecoration(hintText: 'What are you cooking?')),
            Gap.v24,
            TourAnchor(target: TourTarget.recipeIngredients, child: SectionHeader('Ingredients', trailing: raw > 0 ? '${raw.round()} g' : null, padding: Insets.none)),
            for (final i in _items) RiseIn(key: ObjectKey(i), child: _IngredientRow(item: i, onChanged: () => setState(() {}), onRemove: () => _remove(i))),
            Gap.v8,
            Align(alignment: Alignment.centerLeft, child: FcButton.secondary(label: 'Add ingredient', icon: FcIcons.add, expand: false, onPressed: () => unawaited(_addIngredient()))),
            Gap.v32,
            TourAnchor(
              target: TourTarget.recipeServings,
              child: Row(children: [
                Expanded(child: Text('Servings', style: FcType.title2.tint(c.textPrimary))),
                FcIconButton(icon: FcIcons.remove, label: 'Fewer servings', filled: true, onPressed: () => _step(-1)),
                SizedBox(
                  width: Space.x20,
                  child: TextField(
                    controller: _servings,
                    textAlign: TextAlign.center,
                    style: FcType.title2.tabular.tint(c.textPrimary),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                FcIconButton(icon: FcIcons.add, label: 'More servings', filled: true, onPressed: () => _step(1)),
              ]),
            ),
            Gap.v24,
            TourAnchor(
              target: TourTarget.recipeCookedWeight,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('Weight after cooking', style: FcType.title2.tint(c.textPrimary)),
                Gap.v4,
                AnimatedSwitcher(
                  duration: Motion.base,
                  child: Text(
                    lost == null
                        ? 'Weigh the finished dish without the pot. Water boils off, so a spoonful of cooked food holds more than a spoonful of raw. Skip it and Forkcast uses the raw weight.'
                        : lost >= 0
                            ? '${lost.round()} g of water cooked off. Every 100 g on your plate now counts as ${(per100[NutrientKeys.energy] ?? 0).round()} kcal.'
                            : 'It took up ${(-lost).round()} g of water. Every 100 g on your plate now counts as ${(per100[NutrientKeys.energy] ?? 0).round()} kcal.',
                    key: ValueKey(lost == null),
                    style: FcType.subhead.tint(c.textSecondary),
                  ),
                ),
                Gap.v12,
                TextField(
                  controller: _cooked,
                  style: FcType.title2.tabular.tint(c.textPrimary),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(hintText: raw > 0 ? '${raw.round()}' : '0', suffixText: 'g'),
                  onChanged: (_) => setState(() {}),
                ),
              ]),
            ),
            Gap.v24,
            TextField(controller: _notes, minLines: 1, maxLines: 4, decoration: const InputDecoration(hintText: 'Notes')),
          ]),
        ),
      ]),
    );
  }
}

class _IngredientRow extends ConsumerStatefulWidget {
  const _IngredientRow({required this.item, required this.onChanged, required this.onRemove});
  final _Ing item;
  final VoidCallback onChanged;
  final VoidCallback onRemove;
  @override
  ConsumerState<_IngredientRow> createState() => _IngredientRowState();
}

class _IngredientRowState extends ConsumerState<_IngredientRow> {
  late final _g = TextEditingController(text: widget.item.grams.round().toString());
  @override
  void dispose() {
    _g.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final kcal = (widget.item.per100[NutrientKeys.energy] ?? 0) * widget.item.grams / 100;
    return Padding(
      padding: Insets.v(Space.x1),
      child: Row(children: [
        FoodGlyph(ref.foodIcons.of(widget.item.name, foodId: widget.item.foodId)),
        Gap.h12,
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.item.name, style: FcType.body.tint(c.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(Fmt.kcal(kcal), style: FcType.footnote.tabular.tint(c.textSecondary)),
          ]),
        ),
        Gap.h8,
        SizedBox(
          width: Space.x20 + Space.x4,
          child: TextField(
            controller: _g,
            textAlign: TextAlign.end,
            style: FcType.headline.tabular.tint(c.textPrimary),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(suffixText: 'g'),
            onTap: () => _g.selection = TextSelection(baseOffset: 0, extentOffset: _g.text.length),
            onChanged: (v) {
              widget.item.grams = parseAmount(v) ?? 0;
              widget.onChanged();
            },
          ),
        ),
        FcIconButton(icon: FcIcons.close, label: 'Take out ${widget.item.name}', color: c.textSecondary, onPressed: widget.onRemove),
      ]),
    );
  }
}

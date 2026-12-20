import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/recipes/recipe_math.dart';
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

  RecipeSpec get _spec => RecipeSpec(ingredients: [for (final i in _items) i.ingredient], cookedWeightG: double.tryParse(_cooked.text), servings: double.tryParse(_servings.text));

  Future<void> _addIngredient() async {
    final hit = await showFcSheet<FoodHit>(context, builder: (_) => _IngredientPicker(excludeRecipe: widget.recipeId));
    if (hit == null) return;
    final foods = ref.read(foodRepoProvider);
    if (hit.isRecipe) {
      final r = await foods.recipe(hit.id);
      if (r == null) return;
      setState(() => _items.add(_Ing(name: r.recipe.name, per100: r.per100, grams: RecipeMath.servingGrams(r.spec) ?? 100, recipeId: hit.id, spec: r.spec)));
    } else {
      final d = await foods.detail(hit.id);
      if (d == null) return;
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
          servings: double.tryParse(_servings.text),
          cookedWeightG: double.tryParse(_cooked.text),
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          ingredients: [for (final i in _items) (foodId: i.foodId, subRecipeId: i.recipeId, grams: i.grams, portionLabel: null)],
        );
    ref.read(appActionsProvider).changed();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final spec = _spec;
    final total = RecipeMath.total(spec);
    final per100 = RecipeMath.per100(spec);
    final perServing = RecipeMath.perServing(spec);
    final raw = spec.ingredients.fold<double>(0, (a, i) => a + i.grams);
    final hasServing = spec.servings != null && spec.servings! > 0;
    final hero = hasServing ? perServing : per100;
    return FcDetailPage(
      title: widget.recipeId == null ? 'New recipe' : 'Edit recipe',
      actions: [
        const TourHelpButton(TourHelpTopic.recipeComposer),
        if (widget.recipeId != null)
          FcIconButton(
            icon: FcIcons.delete,
            label: 'Archive recipe',
            onPressed: () async {
              await ref.read(foodRepoProvider).archiveRecipe(widget.recipeId!);
              ref.read(appActionsProvider).changed();
              if (context.mounted) Navigator.pop(context);
            },
          ),
      ],
      bottomBar: StickyActionBar(child: FcButton(label: 'Save recipe', onPressed: _save)),
      body: Column(children: [
        // Live totals stay visible while composing.
        Container(
          width: double.infinity,
          color: c.bg,
          padding: Insets.fromLTRB(Space.screen, Space.x3, Space.screen, Space.x3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(
                  hasServing ? 'Per serving · ${RecipeMath.servingGrams(spec)?.round() ?? 0} g' : 'Per 100 g ${spec.cookedWeightG != null ? '(cooked)' : '(raw)'}',
                  style: FcType.footnote.tint(c.textSecondary),
                ),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.bottomLeft, child: CountUp(hero[NutrientKeys.energy] ?? 0, style: FcType.displaySmall.tint(c.textPrimary)))),
                  Gap.h4,
                  Padding(padding: Insets.only(b: Space.x1), child: Text('kcal', style: FcType.subhead.tint(c.textSecondary))),
                ]),
              ]),
            ),
            _MacroCol('P', hero[NutrientKeys.protein], c.protein),
            _MacroCol('C', hero[NutrientKeys.carbs], c.carbs),
            _MacroCol('F', hero[NutrientKeys.fat], c.fat),
          ]),
        ),
        Divider(height: Elevation.hairline, color: c.border),
        Expanded(
          child: ListView(
            padding: Insets.screenList,
            children: [
              Gap.v8,
              TextField(controller: _name, style: FcType.body.tint(c.textPrimary), decoration: const InputDecoration(hintText: 'Recipe name')),
              Gap.v12,
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: TourAnchor(
                    target: TourTarget.recipeServings,
                    child: TextField(
                    controller: _servings,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Servings'),
                    onChanged: (_) => setState(() {}),
                  ),
                  ),
                ),
                Gap.h12,
                Expanded(
                  child: TourAnchor(
                    target: TourTarget.recipeCookedWeight,
                    child: TextField(
                    controller: _cooked,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: 'Cooked weight', suffixText: 'g', helperText: 'Raw total ${raw.round()} g'),
                    onChanged: (_) => setState(() {}),
                  ),
                  ),
                ),
              ]),
              Gap.v24,
              TourAnchor(target: TourTarget.recipeIngredients, child: SectionHeader('Ingredients', action: 'Add', onAction: _addIngredient, padding: Insets.only(b: Space.x1))),
              if (_items.isEmpty)
                EmptyState(
                  art: EmptyArt.pot,
                  title: 'No ingredients yet',
                  message: 'Weigh the pot after cooking for accurate portions.',
                  compact: true,
                  action: FcButton.secondary(label: 'Add ingredient', icon: FcIcons.add, expand: false, onPressed: _addIngredient),
                )
              else
                DecoratedBox(
                  decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.cardR, boxShadow: Elevation.soft(c.shadow)),
                  child: Column(children: [
                    for (var i = 0; i < _items.length; i++) ...[
                      if (i > 0) Padding(padding: Insets.only(l: Space.x4), child: Divider(height: Elevation.hairline, color: c.border)),
                      _IngredientRow(key: ObjectKey(_items[i]), item: _items[i], onChanged: () => setState(() {}), onRemove: () => setState(() => _items.removeAt(i))),
                    ],
                  ]),
                ),
              if (_items.isNotEmpty) ...[
                Gap.v24,
                FcGroup(header: 'Nutrition', children: [
                  _row(context, 'Whole recipe', total),
                  _row(context, 'Per 100 g ${spec.cookedWeightG != null ? '(cooked)' : '(raw)'}', per100),
                  if (hasServing) _row(context, 'Per serving (${RecipeMath.servingGrams(spec)?.round()} g)', perServing),
                ]),
              ],
              Gap.v24,
              TextField(controller: _notes, maxLines: 3, decoration: const InputDecoration(hintText: 'Notes')),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _row(BuildContext context, String label, NutrientMap n) {
    final c = context.fc;
    return Padding(
      padding: Insets.hv(Space.x4, Space.x3),
      child: Row(children: [
        Expanded(child: Text(label, style: FcType.subhead.tint(c.textPrimary))),
        Text(Fmt.kcal(n[NutrientKeys.energy] ?? 0), style: FcType.subhead.semibold.tabular.tint(c.textPrimary)),
        Gap.h12,
        Text('P ${(n[NutrientKeys.protein] ?? 0).round()} · C ${(n[NutrientKeys.carbs] ?? 0).round()} · F ${(n[NutrientKeys.fat] ?? 0).round()}', style: FcType.footnote.tabular.tint(c.textSecondary)),
      ]),
    );
  }
}

class _MacroCol extends StatelessWidget {
  const _MacroCol(this.label, this.g, this.color);
  final String label;
  final double? g;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Padding(
      padding: Insets.only(l: Space.x4),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(label, style: FcType.footnote.semibold.tint(color)),
        Text('${(g ?? 0).round()} g', style: FcType.subhead.semibold.tabular.tint(c.textPrimary)),
      ]),
    );
  }
}

class _IngredientRow extends StatefulWidget {
  const _IngredientRow({required this.item, required this.onChanged, required this.onRemove, super.key});
  final _Ing item;
  final VoidCallback onChanged;
  final VoidCallback onRemove;
  @override
  State<_IngredientRow> createState() => _IngredientRowState();
}

class _IngredientRowState extends State<_IngredientRow> {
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
      padding: Insets.fromLTRB(Space.x4, Space.x2, Space.x1, Space.x2),
      child: Row(children: [
        if (widget.item.spec != null) ...[Icon(FcIcons.recipe, size: Sizes.iconSmall, color: c.textSecondary, semanticLabel: 'Recipe'), Gap.h8],
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.item.name, style: FcType.body.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(Fmt.kcal(kcal), style: FcType.footnote.tabular.tint(c.textSecondary)),
          ]),
        ),
        Gap.h8,
        SizedBox(
          width: Space.x10 * 2 + Space.x1,
          child: TextField(
            controller: _g,
            textAlign: TextAlign.end,
            style: FcType.body.tabular.tint(c.textPrimary),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(suffixText: 'g'),
            onChanged: (v) {
              widget.item.grams = double.tryParse(v.replaceAll(',', '.')) ?? 0;
              widget.onChanged();
            },
          ),
        ),
        FcIconButton(icon: FcIcons.close, label: 'Remove ${widget.item.name}', color: c.textTertiary, onPressed: widget.onRemove),
      ]),
    );
  }
}

class _IngredientPicker extends ConsumerStatefulWidget {
  const _IngredientPicker({this.excludeRecipe});
  final int? excludeRecipe;
  @override
  ConsumerState<_IngredientPicker> createState() => _IngredientPickerState();
}

class _IngredientPickerState extends ConsumerState<_IngredientPicker> {
  final _q = TextEditingController();
  Future<List<FoodHit>>? _hits;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          Padding(
            padding: Insets.fromLTRB(Space.screen, 0, Space.screen, Space.x2),
            child: TextField(
              controller: _q,
              autofocus: true,
              decoration: InputDecoration(hintText: 'Search ingredient or recipe', prefixIcon: Icon(FcIcons.search, size: Sizes.icon - 2, color: c.textTertiary)),
              onChanged: (v) {
                final next = ref.read(foodRepoProvider).search(v.trim());
                setState(() {
                  _hits = next;
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<FoodHit>>(
              future: _hits,
              builder: (context, snap) {
                final hits = (snap.data ?? const <FoodHit>[]).where((h) => !(h.isRecipe && h.id == widget.excludeRecipe)).toList();
                if (_hits == null) {
                  return const EmptyState(art: EmptyArt.search, title: 'Find an ingredient', message: 'Foods and your recipes.', compact: true);
                }
                return ListView.builder(
                  padding: Insets.h(Space.x1),
                  itemCount: hits.length,
                  itemBuilder: (_, i) => FcRow(
                    icon: hits[i].isRecipe
                        ? FcIcons.recipe
                        : hits[i].verified
                            ? FcIcons.verified
                            : FcIcons.meal,
                    iconColor: hits[i].verified ? c.verified : null,
                    title: hits[i].name,
                    subtitle: hits[i].kcalPer100 == null ? null : '${hits[i].kcalPer100!.round()} kcal/100 g',
                    chevron: false,
                    onTap: () => Navigator.pop(context, hits[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

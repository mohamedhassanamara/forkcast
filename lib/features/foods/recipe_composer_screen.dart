import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/recipes/recipe_math.dart';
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
    final hit = await showModalBottomSheet<FoodHit>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _IngredientPicker(excludeRecipe: widget.recipeId),
    );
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
      showSnack(context, 'Add a name and at least one ingredient.');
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
    final t = Theme.of(context);
    final spec = _spec;
    final total = RecipeMath.total(spec);
    final per100 = RecipeMath.per100(spec);
    final perServing = RecipeMath.perServing(spec);
    final raw = spec.ingredients.fold<double>(0, (a, i) => a + i.grams);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipeId == null ? 'New recipe' : 'Edit recipe'),
        actions: [
          if (widget.recipeId != null)
            IconButton(
              tooltip: 'Archive recipe',
              icon: const Icon(Icons.archive_outlined),
              onPressed: () async {
                await ref.read(foodRepoProvider).archiveRecipe(widget.recipeId!);
                ref.read(appActionsProvider).changed();
                if (context.mounted) Navigator.pop(context);
              },
            ),
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Recipe name'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _servings,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Servings'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _cooked,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Cooked weight', suffixText: 'g', helperText: 'Raw total ${raw.round()} g'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Ingredients', style: t.textTheme.titleMedium),
              const Spacer(),
              TextButton.icon(onPressed: _addIngredient, icon: const Icon(Icons.add), label: const Text('Add')),
            ],
          ),
          if (_items.isEmpty)
            const EmptyState(art: EmptyArt.plate, title: 'No ingredients yet', message: 'Add foods or other recipes. Weigh the pot after cooking for accurate per-portion numbers.', compact: true),
          for (var i = 0; i < _items.length; i++) _IngredientRow(key: ObjectKey(_items[i]), item: _items[i], onChanged: () => setState(() {}), onRemove: () => setState(() => _items.removeAt(i))),
          const SizedBox(height: 16),
          if (_items.isNotEmpty)
            SectionCard(
              title: 'Nutrition',
              child: Column(
                children: [
                  _row(context, 'Whole recipe', total),
                  _row(context, 'Per 100 g ${spec.cookedWeightG != null ? '(cooked)' : '(raw)'}', per100),
                  if (spec.servings != null && spec.servings! > 0) _row(context, 'Per serving (${RecipeMath.servingGrams(spec)?.round()} g)', perServing),
                ],
              ),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Notes'),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, NutrientMap n) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: t.textTheme.bodyMedium)),
          Text(Fmt.kcal(n[NutrientKeys.energy] ?? 0), style: t.textTheme.titleSmall),
          const SizedBox(width: 10),
          Text('P ${(n[NutrientKeys.protein] ?? 0).round()}', style: const TextStyle(color: FcColors.protein)),
          const SizedBox(width: 6),
          Text('C ${(n[NutrientKeys.carbs] ?? 0).round()}', style: const TextStyle(color: FcColors.carbs)),
          const SizedBox(width: 6),
          Text('F ${(n[NutrientKeys.fat] ?? 0).round()}', style: const TextStyle(color: FcColors.fat)),
        ],
      ),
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
    final t = Theme.of(context);
    final kcal = (widget.item.per100[NutrientKeys.energy] ?? 0) * widget.item.grams / 100;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          if (widget.item.spec != null)
            const Padding(
              padding: EdgeInsets.only(right: 6),
              child: Icon(Icons.menu_book, size: 16, color: FcColors.violet),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(Fmt.kcal(kcal), style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          SizedBox(
            width: 84,
            child: TextField(
              controller: _g,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(suffixText: 'g', isDense: true),
              onChanged: (v) {
                widget.item.grams = double.tryParse(v.replaceAll(',', '.')) ?? 0;
                widget.onChanged();
              },
            ),
          ),
          IconButton(tooltip: 'Remove', onPressed: widget.onRemove, icon: const Icon(Icons.remove_circle_outline)),
        ],
      ),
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
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      builder: (_, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _q,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Search ingredient or recipe', prefixIcon: Icon(Icons.search)),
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
                return ListView.builder(
                  controller: controller,
                  itemCount: hits.length,
                  itemBuilder: (_, i) => ListTile(
                    title: Text(hits[i].name),
                    subtitle: Text(hits[i].kcalPer100 == null ? '' : '${hits[i].kcalPer100!.round()} kcal/100 g'),
                    leading: Icon(
                      hits[i].isRecipe
                          ? Icons.menu_book
                          : hits[i].verified
                          ? Icons.verified
                          : Icons.restaurant,
                    ),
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

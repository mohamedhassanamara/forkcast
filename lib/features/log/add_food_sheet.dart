import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart' hide SourceBadge;
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/recipes/recipe_math.dart';
import 'package:forkcast/features/foods/food_badges.dart';
import 'package:forkcast/features/foods/food_detail_screen.dart';
import 'package:forkcast/features/log/amount_editor.dart';
import 'package:forkcast/features/log/log_actions.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

/// Pick an amount of a food or recipe and log it.
Future<bool?> showAddFoodSheet(BuildContext context, {required FoodHit hit, required DateTime day, required MealSlot slot}) =>
    showFcSheet<bool>(context, builder: (_) => AddFoodSheet(hit: hit, day: day, slot: slot));

/// What it takes to choose an amount of [hit]. Null when it was deleted.
Future<({NutrientMap per100, List<PortionOption> portions, double grams})?> loadAmounts(FoodRepository foods, FoodHit hit) async {
  final NutrientMap per100;
  final List<PortionOption> portions;
  if (hit.isRecipe) {
    final r = await foods.recipe(hit.id);
    if (r == null) return null;
    final sg = RecipeMath.servingGrams(r.spec);
    per100 = r.per100;
    portions = [if (sg != null) PortionOption('1 serving', sg), PortionOption('Whole recipe', r.spec.yieldG)];
  } else {
    final d = await foods.detail(hit.id);
    if (d == null) return null;
    per100 = d.per100;
    portions = d.portions;
  }
  // What you had last time is the best guess for this time.
  return (per100: per100, portions: portions, grams: hit.lastGrams ?? (portions.isEmpty ? 100 : portions.first.grams));
}

class AddFoodSheet extends ConsumerStatefulWidget {
  const AddFoodSheet({required this.hit, required this.day, required this.slot, super.key});
  final FoodHit hit;
  final DateTime day;
  final MealSlot slot;

  @override
  ConsumerState<AddFoodSheet> createState() => _AddFoodSheetState();
}

class _AddFoodSheetState extends ConsumerState<AddFoodSheet> {
  NutrientMap? _per100;
  List<PortionOption> _portions = const [];
  double _grams = 100;
  late MealSlot _slot = widget.slot;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final a = await loadAmounts(ref.read(foodRepoProvider), widget.hit);
    if (!mounted || a == null) return;
    setState(() {
      _per100 = a.per100;
      _portions = a.portions;
      _grams = a.grams;
    });
  }

  Future<void> _add() async {
    final per100 = _per100;
    if (per100 == null || _grams <= 0 || _done) return;
    // Morph the button into a checkmark, then close.
    setState(() => _done = true);
    final actions = LogActions(ref, context);
    await actions.add([
      LogDraft(
        name: widget.hit.name,
        slot: _slot,
        eatenAt: actions.timeFor(widget.day, _slot),
        day: widget.day,
        grams: _grams,
        nutrients: NutrientMath.scalePer100(per100, _grams),
        foodId: widget.hit.isRecipe ? null : widget.hit.id,
        recipeId: widget.hit.isRecipe ? widget.hit.id : null,
      ),
    ], message: 'Added ${widget.hit.name} to ${_slot.label.toLowerCase()}');
    if (!mounted) return;
    await Future<void>.delayed(Motion.of(context, Motion.base));
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final per100 = _per100;
    return SheetScaffold(
      title: widget.hit.name,
      trailing: widget.hit.isRecipe
          ? null
          : FcIconButton(
              icon: FcIcons.info,
              label: 'About this food',
              color: c.textSecondary,
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FoodDetailScreen(foodId: widget.hit.id))),
            ),
      footer: TourAnchor(
        target: TourTarget.addButton,
        child: FcButton(key: const Key('add-food'), label: 'Add to ${_slot.label.toLowerCase()}', done: _done, onPressed: per100 == null || _grams <= 0 ? null : _add),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(alignment: Alignment.centerLeft, child: SourceBadge(source: widget.hit.source, verified: widget.hit.verified, recipe: widget.hit.isRecipe)),
        Gap.v8,
        if (per100 == null)
          const Skeleton(height: Space.x20 * 3)
        else
          AmountEditor(
            grams: _grams,
            onChanged: (g) => setState(() => _grams = g),
            nutrients: NutrientMath.scalePer100(per100, _grams),
            portions: _portions,
            dash: ref.watch(dashboardProvider).value,
            art: ref.foodIcons.of(widget.hit.name, foodId: widget.hit.isRecipe ? null : widget.hit.id, group: widget.hit.isRecipe ? 'recipe' : widget.hit.group),
          ),
        Gap.v16,
        FcSegmented<MealSlot>(values: MealSlot.values, selected: _slot, label: (s) => s.label, onChanged: (s) => setState(() => _slot = s)),
      ]),
    );
  }
}

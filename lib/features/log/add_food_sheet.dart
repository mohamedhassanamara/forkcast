import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/recipes/recipe_math.dart';
import 'package:forkcast/features/foods/food_badges.dart';
import 'package:forkcast/features/foods/food_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Pick an amount of a food or recipe and log it.
Future<bool?> showAddFoodSheet(BuildContext context, {required FoodHit hit, required DateTime day, required MealSlot slot}) =>
    showModalBottomSheet<bool>(context: context, isScrollControlled: true, builder: (_) => AddFoodSheet(hit: hit, day: day, slot: slot));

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
  final _grams = TextEditingController();
  late MealSlot _slot = widget.slot;
  PortionOption? _portion;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final foods = ref.read(foodRepoProvider);
    if (widget.hit.isRecipe) {
      final r = await foods.recipe(widget.hit.id);
      if (r == null || !mounted) return;
      final sg = RecipeMath.servingGrams(r.spec);
      setState(() {
        _per100 = r.per100;
        _portions = [if (sg != null) PortionOption('1 serving', sg), PortionOption('Whole recipe', r.spec.yieldG)];
      });
    } else {
      final d = await foods.detail(widget.hit.id);
      if (d == null || !mounted) return;
      setState(() {
        _per100 = d.per100;
        _portions = d.portions;
      });
    }
    if (_portions.isNotEmpty) {
      _choose(_portions.first);
    } else {
      _grams.text = '100';
    }
  }

  void _choose(PortionOption p) {
    setState(() {
      _portion = p;
      _grams.text = p.grams.toStringAsFixed(p.grams % 1 == 0 ? 0 : 1);
    });
  }

  @override
  void dispose() {
    _grams.dispose();
    super.dispose();
  }

  double get _g => double.tryParse(_grams.text.replaceAll(',', '.')) ?? 0;

  Future<void> _add() async {
    final per100 = _per100;
    if (per100 == null || _g <= 0) return;
    final now = ref.read(clockProvider)();
    final d = widget.day;
    final sameDay = d.year == now.year && d.month == now.month && d.day == now.day;
    final at = sameDay ? now : DateTime(d.year, d.month, d.day, _slot.defaultMinuteOfDay ~/ 60, _slot.defaultMinuteOfDay % 60);
    await ref.read(logRepoProvider).add(LogDraft(
          name: widget.hit.name,
          slot: _slot,
          eatenAt: at,
          grams: _g,
          nutrients: NutrientMath.scalePer100(per100, _g),
          foodId: widget.hit.isRecipe ? null : widget.hit.id,
          recipeId: widget.hit.isRecipe ? widget.hit.id : null,
        ));
    ref.read(appActionsProvider).changed();
    await HapticFeedback.lightImpact();
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final per100 = _per100;
    final n = per100 == null ? const <String, double?>{} : NutrientMath.scalePer100(per100, _g);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(widget.hit.name, style: t.textTheme.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis)),
          SourceBadge(source: widget.hit.source, verified: widget.hit.verified, recipe: widget.hit.isRecipe),
        ]),
        if (!widget.hit.isRecipe)
          TextButton.icon(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FoodDetailScreen(foodId: widget.hit.id))),
            icon: const Icon(Icons.info_outline, size: 16),
            label: const Text('Full nutrients'),
          ),
        const SizedBox(height: 8),
        if (_portions.isNotEmpty)
          SizedBox(
            height: 40,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final p in _portions)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(label: Text('${p.label} · ${p.grams.round()} g'), selected: identical(_portion, p), onSelected: (_) => _choose(p)),
                ),
            ]),
          ),
        const SizedBox(height: 12),
        Row(children: [
          IconButton.filledTonal(tooltip: 'Less', onPressed: () => setState(() => _grams.text = (_g - 10).clamp(0, 9999).round().toString()), icon: const Icon(Icons.remove)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: const Key('grams-field'),
              controller: _grams,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(suffixText: 'g', labelText: 'Amount'),
              onChanged: (_) => setState(() => _portion = null),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(tooltip: 'More', onPressed: () => setState(() => _grams.text = (_g + 10).round().toString()), icon: const Icon(Icons.add)),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 6, children: [
          Pill(Fmt.kcal(n[NutrientKeys.energy] ?? 0), icon: Icons.local_fire_department),
          Pill('P ${Fmt.nutrient(NutrientKeys.protein, n[NutrientKeys.protein])}', color: FcColors.protein),
          Pill('C ${Fmt.nutrient(NutrientKeys.carbs, n[NutrientKeys.carbs])}', color: FcColors.carbs),
          Pill('F ${Fmt.nutrient(NutrientKeys.fat, n[NutrientKeys.fat])}', color: FcColors.fat),
          Pill('Fiber ${Fmt.nutrient(NutrientKeys.fiber, n[NutrientKeys.fiber])}', color: FcColors.fiber),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 8, children: [
          for (final s in MealSlot.values) ChoiceChip(label: Text(s.label), selected: _slot == s, onSelected: (_) => setState(() => _slot = s)),
        ]),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const Key('add-food'),
            onPressed: per100 == null || _g <= 0 ? null : _add,
            child: Text('Add to ${_slot.label}'),
          ),
        ),
        if (per100 == null) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
        const SizedBox(height: 4),
        if (_g > 0 && per100 != null && per100[NutrientKeys.energy] == null)
          Text('Calories unknown for this food.', style: t.textTheme.bodySmall?.copyWith(color: FcColors.gold)),
      ]),
    );
  }
}

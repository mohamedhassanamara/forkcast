import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart' hide SourceBadge;
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/recipes/recipe_math.dart';
import 'package:forkcast/features/foods/food_badges.dart';
import 'package:forkcast/features/foods/food_detail_screen.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

/// Pick an amount of a food or recipe and log it.
Future<bool?> showAddFoodSheet(BuildContext context, {required FoodHit hit, required DateTime day, required MealSlot slot}) =>
    showFcSheet<bool>(context, builder: (_) => AddFoodSheet(hit: hit, day: day, slot: slot));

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
  bool _done = false;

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
    Haptics.success();
    if (!mounted) return;
    // Morph the button into a checkmark, then close.
    setState(() => _done = true);
    await Future<void>.delayed(Motion.of(context, Motion.slow));
    if (mounted) Navigator.pop(context, true);
  }

  void _step(double delta) {
    Haptics.tap();
    setState(() {
      _portion = null;
      _grams.text = (_g + delta).clamp(0, 9999).round().toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final per100 = _per100;
    final n = per100 == null ? const <String, double?>{} : NutrientMath.scalePer100(per100, _g);
    final unknownKcal = _g > 0 && per100 != null && per100[NutrientKeys.energy] == null;
    return SheetScaffold(
      title: widget.hit.name,
      trailing: SourceBadge(source: widget.hit.source, verified: widget.hit.verified, recipe: widget.hit.isRecipe),
      footer: TourAnchor(
        target: TourTarget.addButton,
        child: FcButton(
          key: const Key('add-food'),
          label: 'Add to ${_slot.label}',
          done: _done,
          onPressed: per100 == null || _g <= 0 ? null : _add,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Hero: calories for the chosen amount.
        if (per100 == null)
          const Skeleton(height: Space.x10 * 2)
        else
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Flexible(child: CountUp(n[NutrientKeys.energy] ?? 0, style: FcType.display.tint(unknownKcal ? c.textTertiary : c.textPrimary))),
            Gap.h8,
            Padding(padding: Insets.only(b: Space.x1 + 2), child: Text('kcal', style: FcType.body.tint(c.textSecondary))),
            const Spacer(),
            if (!widget.hit.isRecipe)
              FcIconButton(
                icon: FcIcons.info,
                label: 'Full nutrients',
                color: c.textSecondary,
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FoodDetailScreen(foodId: widget.hit.id))),
              ),
          ]),
        if (unknownKcal) Text('Calories unknown for this food.', style: FcType.footnote.tint(c.warning)),
        Gap.v12,
        Row(children: [
          _Macro('Protein', n[NutrientKeys.protein], c.protein),
          _Macro('Carbs', n[NutrientKeys.carbs], c.carbs),
          _Macro('Fat', n[NutrientKeys.fat], c.fat),
          _Macro('Fiber', n[NutrientKeys.fiber], c.fiber),
        ]),
        Gap.v20,
        if (_portions.isNotEmpty) ...[
          SizedBox(
            height: Space.touch * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final p in _portions)
                Padding(
                  padding: Insets.only(r: Space.x2),
                  child: FcChoiceChip(label: '${p.label} · ${p.grams.round()} g', selected: identical(_portion, p), onTap: () => _choose(p)),
                ),
            ]),
          ),
          Gap.v8,
        ],
        TourAnchor(
          target: TourTarget.addGrams,
          child: Row(children: [
          FcIconButton(icon: FcIcons.remove, label: 'Less', filled: true, onPressed: () => _step(-10)),
          Gap.h12,
          Expanded(
            child: TextField(
              key: const Key('grams-field'),
              controller: _grams,
              textAlign: TextAlign.center,
              style: FcType.title2.tabular.tint(c.textPrimary),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(suffixText: 'g', hintText: '0'),
              onChanged: (_) => setState(() => _portion = null),
            ),
          ),
          Gap.h12,
          FcIconButton(icon: FcIcons.add, label: 'More', filled: true, onPressed: () => _step(10)),
        ]),
        ),
        Gap.v20,
        FcSegmented<MealSlot>(values: MealSlot.values, selected: _slot, label: (s) => s.label, onChanged: (s) => setState(() => _slot = s)),
      ]),
    );
  }
}

class _Macro extends StatelessWidget {
  const _Macro(this.label, this.grams, this.color);
  final String label;
  final double? grams;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Expanded(
      child: Semantics(
        label: '$label ${grams == null ? 'unknown' : '${grams!.round()} grams'}',
        excludeSemantics: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: Space.x2, height: Space.x2, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            Gap.h4,
            Flexible(child: Text(label, style: FcType.footnote.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 2),
          Text(Fmt.nutrient(NutrientKeys.protein, grams), style: FcType.headline.tabular.tint(c.textPrimary)),
        ]),
      ),
    );
  }
}

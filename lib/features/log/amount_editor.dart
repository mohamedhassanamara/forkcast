import 'package:flutter/services.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/pantry/pantry_screen.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

double? parseAmount(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

/// The amount of a food: a big number you can type, a dial you can push, and
/// household measures. Everything it changes is shown live.
class AmountEditor extends StatefulWidget {
  const AmountEditor({required this.grams, required this.onChanged, required this.nutrients, super.key, this.portions = const [], this.dash, this.art, this.artSize = 104, this.trailing});
  final double grams;
  final ValueChanged<double> onChanged;

  /// Nutrients for the amount chosen now.
  final Map<String, double?> nutrients;
  final List<PortionOption> portions;
  final Dashboard? dash;
  final FoodLook? art;
  final double artSize;
  final Widget? trailing;

  @override
  State<AmountEditor> createState() => _AmountEditorState();
}

class _AmountEditorState extends State<AmountEditor> {
  late final _text = TextEditingController(text: _fmt(widget.grams));
  final _focus = FocusNode();

  static String _fmt(double g) => g % 1 == 0 ? '${g.round()}' : g.toStringAsFixed(1);

  @override
  void didUpdateWidget(AmountEditor old) {
    super.didUpdateWidget(old);
    if (old.grams != widget.grams && (parseAmount(_text.text) ?? -1) != widget.grams) _text.text = _fmt(widget.grams);
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Fine ticks for small foods (oil, spices), coarser for big ones.
  double get _step => widget.portions.any((p) => p.grams <= 20) || (widget.portions.isEmpty && widget.grams > 0 && widget.grams <= 25) ? 1 : 5;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final n = widget.nutrients;
    final kcal = n[NutrientKeys.energy];
    final unknown = kcal == null && widget.grams > 0;
    final d = widget.dash;
    // The jars this amount fills the most.
    final fills = d == null
        ? const <(JarView, double)>[]
        : ([
            for (final j in JarView.all(d, c))
              if ((n[j.nutrient.key] ?? 0) > 0 && n[j.nutrient.key]! / j.target >= .04) (j, n[j.nutrient.key]! / j.target),
          ]..sort((a, b) => b.$2.compareTo(a.$2)));
    final step = _step;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        // The food grows and shrinks a little with the amount.
        if (widget.art != null)
          AnimatedScale(
            scale: .78 + .22 * (widget.grams / 200).clamp(0.0, 1.0),
            duration: Motion.of(context, Motion.base),
            curve: Motion.spring,
            child: FoodGlyph(widget.art!, size: widget.artSize),
          ),
        Gap.h16,
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: unknown ? Text('?', style: FcType.display.tint(c.textSecondary)) : CountUp(kcal ?? 0, duration: Motion.fast, style: FcType.display.tint(c.textPrimary)))),
              Text(' kcal', style: FcType.headline.tint(c.textSecondary)),
            ]),
            Text.rich(
              TextSpan(children: [
                for (final (i, (label, key, color)) in [('protein', NutrientKeys.protein, c.protein), ('carbs', NutrientKeys.carbs, c.carbs), ('fat', NutrientKeys.fat, c.fat)].indexed) ...[
                  if (i > 0) const TextSpan(text: '   '),
                  TextSpan(text: n[key] == null ? '?' : '${n[key]!.round()} g', style: FcType.subhead.semibold.tabular.tint(color)),
                  TextSpan(text: ' $label', style: FcType.footnote.tint(c.textSecondary)),
                ],
              ]),
            ),
            if (unknown) Text('Calories unknown for this food.', style: FcType.footnote.tint(c.warning)),
          ]),
        ),
        ?widget.trailing,
      ]),
      Gap.v20,
      TourAnchor(
        target: TourTarget.addGrams,
        child: Column(children: [
          SizedBox(
            width: Space.x20 * 2.4,
            child: TextField(
              key: const Key('grams-field'),
              controller: _text,
              focusNode: _focus,
              textAlign: TextAlign.center,
              style: FcType.displaySmall.tabular.tint(c.textPrimary),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,]')), LengthLimitingTextInputFormatter(6)],
              decoration: const InputDecoration(suffixText: 'g', hintText: '0', filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, isDense: true),
              onTap: () => _text.selection = TextSelection(baseOffset: 0, extentOffset: _text.text.length),
              onChanged: (s) => widget.onChanged(parseAmount(s) ?? 0),
            ),
          ),
          PortionDial(
            value: widget.grams,
            step: step,
            max: step == 1 ? 500 : 3000,
            onChanged: (g) {
              _focus.unfocus();
              _text.text = _fmt(g);
              widget.onChanged(g);
            },
          ),
        ]),
      ),
      if (widget.portions.isNotEmpty)
        SizedBox(
          height: Space.touch * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.8),
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final p in widget.portions)
              Padding(
                padding: Insets.only(r: Space.x2),
                child: FcChoiceChip(
                  label: p.label.contains(' g') ? p.label : '${p.label} · ${_fmt(p.grams)} g',
                  selected: (p.grams - widget.grams).abs() < .05,
                  onTap: () {
                    _focus.unfocus();
                    Haptics.light();
                    widget.onChanged(p.grams);
                  },
                ),
              ),
          ]),
        ),
      if (d != null) ...[
        Gap.v16,
        AnimatedSwitcher(
          duration: Motion.base,
          child: fills.isEmpty
              ? const SizedBox(width: double.infinity)
              : Row(key: ValueKey(fills.take(4).map((f) => f.$1.nutrient.key).join()), children: [
                  for (final (j, r) in fills.take(4))
                    Expanded(
                      child: Semantics(
                        label: '${j.nutrient.name} plus ${Fmt.pct(r)}',
                        excludeSemantics: true,
                        child: Column(children: [
                          NutrientJar(color: j.color, ratio: r, width: Space.x10 - Space.x1),
                          Gap.v4,
                          Text(j.nutrient.shortName, style: FcType.footnote.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text('+${Fmt.pct(r)}', style: FcType.footnote.semibold.tabular.tint(c.textPrimary)),
                        ]),
                      ),
                    ),
                ]),
        ),
      ],
    ]);
  }
}

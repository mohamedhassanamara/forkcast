import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart' hide SourceBadge;
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/nutrients/nutrient_targets.dart';
import 'package:forkcast/features/foods/custom_food_screen.dart';
import 'package:forkcast/features/foods/food_badges.dart';
import 'package:forkcast/features/log/add_food_sheet.dart';
import 'package:material_ui/material_ui.dart';

class FoodDetailScreen extends ConsumerStatefulWidget {
  const FoodDetailScreen({required this.foodId, super.key});
  final int foodId;
  @override
  ConsumerState<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends ConsumerState<FoodDetailScreen> {
  PortionOption? _portion;

  @override
  Widget build(BuildContext context) {
    ref.watch(dataVersionProvider);
    final c = context.fc;
    // Today's targets, when available, give each nutrient a "% of target".
    final targets = ref.watch(dashboardProvider).value?.nutrientTargets ?? const {};
    return FutureBuilder<FoodDetail?>(
      future: ref.read(foodRepoProvider).detail(widget.foodId),
      builder: (context, snap) {
        final d = snap.data;
        if (d == null) {
          return FcDetailPage(
            title: '',
            body: ListView(padding: Insets.screenList, children: const [Skeleton(height: Space.x10 * 2), Gap.v16, Skeleton(height: Space.x10 * 6)]),
          );
        }
        final f = d.food;
        final grams = _portion?.grams ?? 100;
        final n = NutrientMath.scalePer100(d.per100, grams);
        final editable = !f.verified;
        String value(String key) => d.per100.containsKey(key) && n[key] != null ? Fmt.nutrient(key, n[key]) : '—';
        return FcDetailPage(
          title: '', // The name is the body's headline; the bar keeps only navigation.
          actions: [
            if (editable)
              FcIconButton(
                icon: FcIcons.edit,
                label: 'Edit',
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CustomFoodScreen(foodId: f.id))),
              ),
            if (editable)
              FcIconButton(
                icon: FcIcons.delete,
                label: 'Remove food',
                onPressed: () async {
                  final foods = ref.read(foodRepoProvider);
                  final app = ref.read(appActionsProvider);
                  final toast = Toaster.of(context);
                  final nav = Navigator.of(context);
                  await foods.archiveFood(f.id);
                  app.changed();
                  nav.pop();
                  toast.show('Removed ${f.name}', icon: FcIcons.delete, action: 'Undo', onAction: () => unawaited(foods.unarchiveFood(f.id).then((_) => app.changed())));
                },
              ),
          ],
          bottomBar: StickyActionBar(child: FcButton(label: 'Add to today', icon: FcIcons.add, onPressed: () => unawaited(_add(d)))),
          body: ListView(
            padding: Insets.screenList,
            children: [
              Center(child: RiseIn(child: FoodGlyph(ref.foodIcons.of(f.name, foodId: f.id), size: Space.x20 * 1.9))),
              Gap.v12,
              Semantics(header: true, child: Text(f.name, textAlign: TextAlign.center, style: FcType.title1.tint(c.textPrimary))),
              Gap.v8,
              Center(child: SourceBadge(source: f.source, verified: f.verified)),
              if (f.description != null && f.description != f.name) ...[
                Gap.v4,
                Text(f.description!, textAlign: TextAlign.center, style: FcType.subhead.tint(c.textSecondary)),
              ],
              Gap.v24,
              Center(child: n[NutrientKeys.energy] == null ? Text('—', style: FcType.hero.tint(c.textSecondary)) : CountUp(n[NutrientKeys.energy]!, style: FcType.hero.tint(c.textPrimary))),
              Text('kcal in ${grams.round()} g', textAlign: TextAlign.center, style: FcType.headline.tint(c.textSecondary)),
              Gap.v16,
              Row(children: [
                Expanded(child: _Macro('Protein', value(NutrientKeys.protein), c.protein)),
                Expanded(child: _Macro('Carbs', value(NutrientKeys.carbs), c.carbs)),
                Expanded(child: _Macro('Fat', value(NutrientKeys.fat), c.fat)),
                Expanded(child: _Macro('Fiber', value(NutrientKeys.fiber), c.fiber)),
              ]),
              Gap.v20,
              SizedBox(
                height: Space.touch * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
                child: ListView(scrollDirection: Axis.horizontal, clipBehavior: Clip.none, children: [
                  FcChoiceChip(label: 'Per 100 g', selected: _portion == null, onTap: () => setState(() => _portion = null)),
                  for (final p in d.portions) ...[
                    Gap.h8,
                    FcChoiceChip(label: '${p.label} · ${p.grams.round()} g', selected: identical(_portion, p), onTap: () => setState(() => _portion = p)),
                  ],
                ]),
              ),
              if (_best(c, n, targets) case final best when best.isNotEmpty) ...[
                Gap.v32,
                Text('What it fills', style: FcType.title2.tint(c.textPrimary)),
                Text('Share of a day’s target in ${grams.round()} g', style: FcType.subhead.tint(c.textSecondary)),
                Gap.v16,
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final (nut, ratio, color) in best)
                    Expanded(
                      child: Semantics(
                        label: '${nut.name}, ${Fmt.pct(ratio)} of a day',
                        excludeSemantics: true,
                        child: Column(children: [
                          NutrientJar(color: color, ratio: ratio, width: Space.x12 + Space.x2),
                          Gap.v8,
                          Text(nut.shortName, style: FcType.footnote.semibold.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(Fmt.pct(ratio), style: FcType.footnote.tabular.tint(c.textSecondary)),
                        ]),
                      ),
                    ),
                ]),
              ],
              for (final cat in NutrientCategory.values.where((c) => c != NutrientCategory.energy)) ...[
                Gap.v32,
                SectionHeader(switch (cat) {
                  NutrientCategory.energy => 'Energy',
                  NutrientCategory.macro => 'Macronutrients',
                  NutrientCategory.mineral => 'Minerals',
                  NutrientCategory.vitamin => 'Vitamins',
                  NutrientCategory.other => 'Other',
                }),
                _Table(
                  rows: [
                    for (final (i, nut) in NutrientCatalog.all.where((x) => x.category == cat).indexed)
                      _Row(
                        name: nut.name,
                        value: value(nut.key),
                        known: d.per100.containsKey(nut.key) && n[nut.key] != null,
                        ratio: (targets[nut.key]?.value ?? 0) > 0 && n[nut.key] != null ? n[nut.key]! / targets[nut.key]!.value : null,
                        limit: nut.targetType == TargetType.limit,
                        color: _tint(c, cat, nut.key, i, NutrientCatalog.all.where((x) => x.category == cat).length),
                      ),
                  ],
                ),
              ],
              if (f.sourceRef != null) ...[
                Gap.v24,
                Text(
                  'Source: ${f.source == 'usda' ? 'USDA FoodData Central (SR Legacy) FDC ${f.sourceRef}' : f.sourceRef}',
                  style: FcType.footnote.tint(c.textTertiary),
                ),
              ],
              Gap.v8,
              Text('A dash means the source doesn’t list it. That is unknown, not zero.', style: FcType.footnote.tint(c.textTertiary)),
            ],
          ),
        );
      },
    );
  }

  /// The four jars this portion fills most, leaving out what is unknown.
  static List<(Nutrient, double, Color)> _best(ForkcastColors c, Map<String, double?> n, Map<String, NutrientTarget> targets) {
    final out = <(Nutrient, double, Color)>[];
    for (final cat in const [NutrientCategory.mineral, NutrientCategory.vitamin]) {
      final list = NutrientCatalog.codex.where((x) => x.category == cat).toList();
      for (final (i, x) in list.indexed) {
        final t = targets[x.key]?.value ?? 0;
        final v = n[x.key];
        if (t > 0 && v != null && v / t >= .05) out.add((x, v / t, _tint(c, cat, x.key, i, list.length)));
      }
    }
    out.sort((a, b) => b.$2.compareTo(a.$2));
    return out.take(4).toList();
  }

  Future<void> _add(FoodDetail d) {
    final now = ref.read(clockProvider)();
    final f = d.food;
    return showAddFoodSheet(
      context,
      hit: FoodHit(id: f.id, name: f.name, source: f.source, verified: f.verified, kcalPer100: d.per100[NutrientKeys.energy], proteinPer100: d.per100[NutrientKeys.protein], brand: f.brand),
      day: dayOf(now),
      slot: MealSlot.fromTime(now),
    );
  }

  static Color _tint(ForkcastColors c, NutrientCategory cat, String key, int i, int n) => switch (cat) {
        NutrientCategory.mineral => c.mineral(i, n),
        NutrientCategory.vitamin => c.vitamin(i, n),
        _ => switch (key) {
            NutrientKeys.protein => c.protein,
            NutrientKeys.carbs => c.carbs,
            NutrientKeys.fat => c.fat,
            NutrientKeys.fiber => c.fiber,
            _ => c.textTertiary,
          },
      };
}

class _Macro extends StatelessWidget {
  const _Macro(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Semantics(
      label: '$label $value',
      excludeSemantics: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: Space.x2, height: Space.x2, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          Gap.h4,
          Flexible(child: Text(label, style: FcType.footnote.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
        const SizedBox(height: 2),
        Text(value, style: FcType.headline.tabular.tint(c.textPrimary), maxLines: 1),
      ]),
    );
  }
}

class _Row {
  const _Row({required this.name, required this.value, required this.known, required this.ratio, required this.limit, required this.color});
  final String name;
  final String value;
  final bool known;
  final double? ratio;
  final bool limit;
  final Color color;
}

class _Table extends StatelessWidget {
  const _Table({required this.rows});
  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return DecoratedBox(
      decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.cardR, boxShadow: Elevation.soft(c.shadow)),
      child: Column(children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) Padding(padding: Insets.only(l: Space.x4), child: Divider(height: Elevation.hairline, color: c.border)),
          Padding(
            padding: Insets.hv(Space.x4, Space.x3),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Text(rows[i].name, style: FcType.subhead.tint(c.textPrimary))),
                Text(rows[i].value, style: FcType.subhead.semibold.tabular.tint(rows[i].known ? c.textPrimary : c.textTertiary)),
                if (rows[i].ratio != null)
                  SizedBox(
                    width: Space.x10 + Space.x2,
                    child: Text(
                      '${(rows[i].ratio! * 100).round()}%',
                      textAlign: TextAlign.end,
                      style: FcType.footnote.tabular.tint(rows[i].limit && rows[i].ratio! > 1 ? c.warning : c.textTertiary),
                    ),
                  ),
              ]),
              if (rows[i].ratio != null && rows[i].ratio! > 0) ...[
                Gap.v8,
                FcProgressBar(
                  value: rows[i].ratio!,
                  color: rows[i].limit && rows[i].ratio! > 1 ? c.warning : rows[i].color,
                  height: Space.x1,
                ),
              ],
            ]),
          ),
        ],
      ]),
    );
  }
}

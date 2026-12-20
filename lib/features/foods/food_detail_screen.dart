import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart' hide SourceBadge;
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/features/foods/custom_food_screen.dart';
import 'package:forkcast/features/foods/food_badges.dart';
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
          title: f.foodGroup == null || f.foodGroup!.isEmpty ? 'Food' : '${f.foodGroup![0].toUpperCase()}${f.foodGroup!.substring(1)}',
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
                label: 'Archive',
                onPressed: () async {
                  await ref.read(foodRepoProvider).archiveFood(f.id);
                  ref.read(appActionsProvider).changed();
                  if (context.mounted) Navigator.pop(context);
                },
              ),
          ],
          body: ListView(
            padding: Insets.screenList,
            children: [
              Gap.v8,
              Align(alignment: Alignment.centerLeft, child: SourceBadge(source: f.source, verified: f.verified)),
              Gap.v8,
              Text(f.name, style: FcType.title1.tint(c.textPrimary)),
              if (f.description != null && f.description != f.name) ...[
                Gap.v4,
                Text(f.description!, style: FcType.subhead.tint(c.textSecondary)),
              ],
              Gap.v24,
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                CountUp(n[NutrientKeys.energy] ?? 0, style: FcType.display.tint(c.textPrimary)),
                Gap.h8,
                Padding(padding: Insets.only(b: Space.x1 + 2), child: Text('kcal · ${grams.round()} g', style: FcType.body.tint(c.textSecondary))),
              ]),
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
              Text('— means the source does not list this nutrient (unknown, not zero).', style: FcType.footnote.tint(c.textTertiary)),
            ],
          ),
        );
      },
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

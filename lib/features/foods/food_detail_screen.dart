import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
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
    final t = Theme.of(context);
    return FutureBuilder<FoodDetail?>(
      future: ref.read(foodRepoProvider).detail(widget.foodId),
      builder: (context, snap) {
        final d = snap.data;
        if (d == null) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
        final f = d.food;
        final grams = _portion?.grams ?? 100;
        final n = NutrientMath.scalePer100(d.per100, grams);
        final editable = !f.verified;
        return Scaffold(
          appBar: AppBar(
            title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: [
              if (editable)
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CustomFoodScreen(foodId: f.id))),
                ),
              if (editable)
                IconButton(
                  tooltip: 'Archive',
                  icon: const Icon(Icons.archive_outlined),
                  onPressed: () async {
                    await ref.read(foodRepoProvider).archiveFood(f.id);
                    ref.read(appActionsProvider).changed();
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(children: [
                SourceBadge(source: f.source, verified: f.verified),
                const SizedBox(width: 8),
                if (f.foodGroup != null) Text(f.foodGroup!, style: t.textTheme.bodySmall),
              ]),
              const SizedBox(height: 8),
              Text(f.name, style: t.textTheme.headlineSmall),
              if (f.description != null && f.description != f.name) ...[
                const SizedBox(height: 4),
                Text(f.description!, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ],
              if (f.sourceRef != null) ...[
                const SizedBox(height: 4),
                Text('Source: ${f.source == 'usda' ? 'USDA FoodData Central (SR Legacy) FDC ${f.sourceRef}' : f.sourceRef}', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ],
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 6, children: [
                ChoiceChip(label: const Text('Per 100 g'), selected: _portion == null, onSelected: (_) => setState(() => _portion = null)),
                for (final p in d.portions) ChoiceChip(label: Text('${p.label} (${p.grams.round()} g)'), selected: identical(_portion, p), onSelected: (_) => setState(() => _portion = p)),
              ]),
              const SizedBox(height: 16),
              for (final cat in NutrientCategory.values) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Text(switch (cat) {
                    NutrientCategory.energy => 'Energy',
                    NutrientCategory.macro => 'Macronutrients',
                    NutrientCategory.mineral => 'Minerals',
                    NutrientCategory.vitamin => 'Vitamins',
                    NutrientCategory.other => 'Other',
                  }, style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.primary)),
                ),
                for (final nut in NutrientCatalog.all.where((x) => x.category == cat))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(children: [
                      Expanded(child: Text(nut.name)),
                      Text(
                        d.per100.containsKey(nut.key) && n[nut.key] != null ? Fmt.nutrient(nut.key, n[nut.key]) : 'unknown',
                        style: t.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: n[nut.key] == null ? t.colorScheme.onSurfaceVariant : null,
                        ),
                      ),
                    ]),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

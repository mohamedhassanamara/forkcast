import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
import 'package:forkcast/features/foods/custom_food_screen.dart';
import 'package:forkcast/features/foods/food_badges.dart';
import 'package:forkcast/features/foods/recipe_composer_screen.dart';
import 'package:forkcast/features/log/add_food_sheet.dart';
import 'package:forkcast/features/today/entry_sheets.dart';
import 'package:material_ui/material_ui.dart';

class LogScreen extends ConsumerStatefulWidget {
  const LogScreen({super.key});
  @override
  ConsumerState<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends ConsumerState<LogScreen> {
  final _query = TextEditingController();
  FoodFilter _filter = FoodFilter.all;
  Future<List<FoodHit>>? _results;
  Timer? _debounce;

  @override
  void dispose() {
    _query.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _search() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      final q = _query.text.trim();
      final next = q.isEmpty && _filter == FoodFilter.all ? null : ref.read(foodRepoProvider).search(q, filter: _filter);
      setState(() {
        _results = next;
      });
    });
  }

  LogTarget _resolve(LogTarget? t) {
    final now = ref.read(clockProvider)();
    return t ?? LogTarget(dayOf(now), MealSlot.fromTime(now));
  }

  Future<void> _open(FoodHit hit) async {
    FocusScope.of(context).unfocus();
    final target = _resolve(ref.read(logTargetProvider));
    final added = await showAddFoodSheet(context, hit: hit, day: target.day, slot: target.slot);
    if ((added ?? false) && mounted) showSnack(context, 'Added ${hit.name}');
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    ref.watch(dataVersionProvider);
    final target = _resolve(ref.watch(logTargetProvider));
    final today = dayOf(ref.read(clockProvider)());
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Log food', style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                _DateStrip(selected: target.day, today: today, onSelect: (d) => ref.read(logTargetProvider.notifier).set(LogTarget(d, target.slot))),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final s in MealSlot.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(label: Text(s.label), selected: target.slot == s, onSelected: (_) => ref.read(logTargetProvider.notifier).set(LogTarget(target.day, s))),
                      ),
                  ]),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('food-search'),
                  controller: _query,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search foods, recipes…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.text.isEmpty ? null : IconButton(tooltip: 'Clear', icon: const Icon(Icons.close), onPressed: () {
                      _query.clear();
                      _search();
                    }),
                  ),
                  onChanged: (_) => _search(),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final f in FoodFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(switch (f) { FoodFilter.all => 'All', FoodFilter.verified => 'Verified', FoodFilter.mine => 'My foods', FoodFilter.ai => 'AI', FoodFilter.recipes => 'Recipes' }),
                          selected: _filter == f,
                          onSelected: (_) {
                            setState(() => _filter = f);
                            _search();
                          },
                        ),
                      ),
                  ]),
                ),
              ]),
            ),
          ),
          if (_results != null)
            _ResultsSliver(future: _results!, onTap: _open, query: _query.text)
          else
            SliverToBoxAdapter(child: _Browse(onTap: _open, target: target)),
        ]),
      ),
    );
  }
}

class _DateStrip extends StatelessWidget {
  const _DateStrip({required this.selected, required this.today, required this.onSelect});
  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final days = [for (var i = 6; i >= -1; i--) addDays(today, -i)];
    return SizedBox(
      height: 58,
      child: ListView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        children: [
          for (final d in days.reversed)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Semantics(
                selected: sameDay(d, selected),
                button: true,
                label: sameDay(d, today) ? 'Today' : Fmt.day(d),
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onSelect(d),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 48,
                    decoration: BoxDecoration(
                      color: sameDay(d, selected) ? t.colorScheme.primary : t.colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(sameDay(d, today) ? 'Today' : Fmt.weekday(d), style: t.textTheme.labelSmall?.copyWith(color: sameDay(d, selected) ? t.colorScheme.onPrimary : null)),
                      Text('${d.day}', style: t.textTheme.titleMedium?.copyWith(color: sameDay(d, selected) ? t.colorScheme.onPrimary : null)),
                    ]),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ResultsSliver extends StatelessWidget {
  const _ResultsSliver({required this.future, required this.onTap, required this.query});
  final Future<List<FoodHit>> future;
  final ValueChanged<FoodHit> onTap;
  final String query;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<FoodHit>>(
        future: future,
        builder: (context, snap) {
          final hits = snap.data;
          if (hits == null) return const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())));
          if (hits.isEmpty) {
            return SliverToBoxAdapter(
              child: EmptyState(
                art: EmptyArt.search,
                title: 'No match for “$query”',
                message: 'Try a simpler word, create your own food, or paste an AI capture.',
                action: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CustomFoodScreen(initialName: query))),
                  icon: const Icon(Icons.add),
                  label: const Text('Create food'),
                ),
              ),
            );
          }
          return SliverList.builder(itemCount: hits.length, itemBuilder: (_, i) => FoodHitTile(hit: hits[i], onTap: () => onTap(hits[i])));
        },
      );
}

class FoodHitTile extends StatelessWidget {
  const FoodHitTile({required this.hit, required this.onTap, super.key});
  final FoodHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListTile(
      onTap: onTap,
      title: Text(hit.name, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text([
        if (hit.kcalPer100 != null) '${hit.kcalPer100!.round()} kcal/100 g',
        if (hit.proteinPer100 != null) 'P ${hit.proteinPer100!.toStringAsFixed(hit.proteinPer100! < 10 ? 1 : 0)} g',
        ?hit.brand,
      ].join(' · '), style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
      trailing: SourceBadge(source: hit.source, verified: hit.verified, recipe: hit.isRecipe),
    );
  }
}

class _Browse extends ConsumerWidget {
  const _Browse({required this.onTap, required this.target});
  final ValueChanged<FoodHit> onTap;
  final LogTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(dataVersionProvider);
    final foods = ref.read(foodRepoProvider);
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: _Action(icon: Icons.content_paste_go, label: 'Paste capture', onTap: () => unawaited(PasteFlow.fromClipboard(context, ref)))),
          const SizedBox(width: 8),
          Expanded(child: _Action(icon: Icons.bolt, label: 'Quick add', onTap: () => unawaited(showQuickAddSheet(context, ref, slot: target.slot, day: target.day)))),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _Action(icon: Icons.add_box_outlined, label: 'Create food', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CustomFoodScreen())))),
          const SizedBox(width: 8),
          Expanded(child: _Action(icon: Icons.menu_book_outlined, label: 'New recipe', onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RecipeComposerScreen())))),
        ]),
        const SizedBox(height: 16),
        FutureBuilder(
          future: Future.wait([foods.recentFoods(), foods.frequentFoods(limit: 8)]),
          builder: (context, snap) {
            final recent = snap.data?[0] ?? const <FoodHit>[];
            final frequent = snap.data?[1] ?? const <FoodHit>[];
            if (snap.hasData && recent.isEmpty) {
              return const EmptyState(
                art: EmptyArt.plate,
                title: 'Your foods will live here',
                message: 'Search 369 verified foods above, or paste an AI capture. Recent and frequent foods show up after a few logs.',
                compact: true,
              );
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (recent.isNotEmpty) ...[
                Text('Recent', style: t.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final h in recent) ActionChip(label: Text(h.name, overflow: TextOverflow.ellipsis), onPressed: () => onTap(h)),
                ]),
                const SizedBox(height: 16),
              ],
              if (frequent.isNotEmpty) ...[
                Text('Frequent', style: t.textTheme.titleMedium),
                for (final h in frequent) FoodHitTile(hit: h, onTap: () => onTap(h)),
                const SizedBox(height: 8),
              ],
            ]);
          },
        ),
        FutureBuilder(
          future: foods.templates(),
          builder: (context, snap) {
            final ts = snap.data ?? const [];
            if (ts.isEmpty) return const SizedBox.shrink();
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Meal templates', style: t.textTheme.titleMedium),
              for (final tp in ts)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.bookmark_outline),
                  title: Text(tp.template.name),
                  subtitle: Text('${tp.items.length} items · ${Fmt.kcal(tp.items.fold<double>(0, (a, i) => a + ((jsonDecode(i.nutrientsJson ?? '{}') as Map<String, dynamic>)[NutrientKeys.energy] as num? ?? 0)))}'),
                  trailing: IconButton(
                    tooltip: 'Log template',
                    icon: const Icon(Icons.playlist_add),
                    onPressed: () async {
                      final now = ref.read(clockProvider)();
                      final at = DateTime(target.day.year, target.day.month, target.day.day, now.hour, now.minute);
                      for (final i in tp.items) {
                        await ref.read(logRepoProvider).add(LogDraft(
                              name: i.name,
                              slot: target.slot,
                              eatenAt: at,
                              grams: i.grams,
                              nutrients: decodeNutrients(i.nutrientsJson ?? '{}'),
                              foodId: i.foodId,
                              recipeId: i.recipeId,
                            ));
                      }
                      ref.read(appActionsProvider).changed();
                      if (context.mounted) showSnack(context, 'Logged ${tp.template.name}');
                    },
                  ),
                  onLongPress: () async {
                    await foods.deleteTemplate(tp.template.id);
                    ref.read(appActionsProvider).changed();
                  },
                ),
              const SizedBox(height: 8),
            ]);
          },
        ),
        FutureBuilder(
          future: foods.listRecipes(),
          builder: (context, snap) {
            final rs = snap.data ?? const [];
            if (rs.isEmpty) return const SizedBox.shrink();
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Recipes', style: t.textTheme.titleMedium),
              for (final r in rs)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(r.recipe.name),
                  subtitle: Text('${(r.per100[NutrientKeys.energy] ?? 0).round()} kcal/100 g${r.recipe.servings != null ? ' · ${r.recipe.servings!.toStringAsFixed(0)} servings' : ''}'),
                  onTap: () => onTap(FoodHit(id: r.recipe.id, name: r.recipe.name, source: 'recipe', verified: false, kcalPer100: r.per100[NutrientKeys.energy], proteinPer100: r.per100[NutrientKeys.protein], isRecipe: true)),
                  trailing: IconButton(
                    tooltip: 'Edit recipe',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RecipeComposerScreen(recipeId: r.recipe.id))),
                  ),
                ),
            ]);
          },
        ),
      ]),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label));
}

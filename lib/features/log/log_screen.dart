import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart' hide SourceBadge;
import 'package:forkcast/core/format.dart';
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
import 'package:forkcast/features/tour/tour_anchor.dart';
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
    _debounce = Timer(Motion.debounce, () {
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
    if ((added ?? false) && mounted) showToast(context, 'Added ${hit.name} to ${target.slot.label}', icon: FcIcons.check);
  }

  static String _filterLabel(FoodFilter f) => switch (f) {
        FoodFilter.all => 'All',
        FoodFilter.verified => 'Verified',
        FoodFilter.mine => 'Mine',
        FoodFilter.ai => 'AI',
        FoodFilter.recipes => 'Recipes',
      };

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    ref.watch(dataVersionProvider);
    final target = _resolve(ref.watch(logTargetProvider));
    final today = dayOf(ref.read(clockProvider)());
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    return LargeTitlePage(
      title: 'Log food',
      showBack: false,
      subtitle: '${target.slot.label.toUpperCase()} · ${sameDay(target.day, today) ? 'TODAY' : Fmt.day(target.day).toUpperCase()}',
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(Space.x1 + (Space.touch + Space.x2) * scale + Space.x2 + Space.touch * scale + Space.x1),
        child: ColoredBox(
          color: c.bg,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: Insets.fromLTRB(Space.screen, Space.x1, Space.screen, Space.x2),
              child: TourAnchor(
                target: TourTarget.logSearch,
                child: TextField(
                key: const Key('food-search'),
                controller: _query,
                textInputAction: TextInputAction.search,
                style: FcType.body.tint(c.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search foods and recipes',
                  prefixIcon: Icon(FcIcons.search, color: c.textTertiary, size: Sizes.icon - 2),
                  suffixIcon: _query.text.isEmpty
                      ? null
                      : FcIconButton(
                          icon: FcIcons.close,
                          label: 'Clear search',
                          color: c.textTertiary,
                          onPressed: () {
                            _query.clear();
                            _search();
                          },
                        ),
                ),
                onChanged: (_) {
                  setState(() {});
                  _search();
                },
              ),
              ),
            ),
            TourAnchor(
              target: TourTarget.logFilters,
              child: SizedBox(
              height: Space.touch * scale,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: Insets.h(Space.screen),
                children: [
                  for (final f in FoodFilter.values)
                    Padding(
                      padding: Insets.only(r: Space.x2),
                      child: FcChoiceChip(
                        label: _filterLabel(f),
                        selected: _filter == f,
                        onTap: () {
                          setState(() => _filter = f);
                          _search();
                        },
                      ),
                    ),
                ],
              ),
            ),
            ),
          ]),
        ),
      ),
      slivers: [
        if (_results != null)
          _ResultsSliver(future: _results!, onTap: _open, query: _query.text)
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: Insets.fromLTRB(Space.screen, Space.x3, Space.screen, 0),
              child: _Destination(
                target: target,
                today: today,
                onDay: (d) => ref.read(logTargetProvider.notifier).set(LogTarget(d, target.slot)),
                onSlot: (s) => ref.read(logTargetProvider.notifier).set(LogTarget(target.day, s)),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _Browse(onTap: _open, target: target)),
        ],
      ],
    );
  }
}

/// Where new entries go: the day and the meal.
class _Destination extends StatelessWidget {
  const _Destination({required this.target, required this.today, required this.onDay, required this.onSlot});
  final LogTarget target;
  final DateTime today;
  final ValueChanged<DateTime> onDay;
  final ValueChanged<MealSlot> onSlot;

  @override
  Widget build(BuildContext context) {
    final days = [for (var i = 6; i >= -1; i--) addDays(today, -i)];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      DateStrip(days: days, selected: target.day, today: today, onSelect: onDay, weekday: Fmt.weekday),
      Gap.v16,
      FcSegmented<MealSlot>(values: MealSlot.values, selected: target.slot, label: (s) => s.label, onChanged: onSlot),
    ]);
  }
}

/// Rows on one surface with inset hairlines.
class _RowGroup extends StatelessWidget {
  const _RowGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return DecoratedBox(
      decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.cardR, boxShadow: Elevation.soft(c.shadow)),
      child: ClipRRect(
        borderRadius: Radii.cardR,
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Padding(padding: Insets.only(l: Space.x4), child: Divider(height: Elevation.hairline, color: c.border)),
            children[i],
          ],
        ]),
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
          if (hits == null) {
            return SliverPadding(
              padding: Insets.fromLTRB(Space.screen, Space.x3, Space.screen, 0),
              sliver: SliverList.list(children: [for (var i = 0; i < 5; i++) Padding(padding: Insets.only(b: Space.x2), child: const Skeleton(height: Space.touch + Space.x4))]),
            );
          }
          if (hits.isEmpty) {
            return SliverToBoxAdapter(
              child: EmptyState(
                art: EmptyArt.search,
                title: query.trim().isEmpty ? 'Nothing here yet' : 'No match for “${query.trim()}”',
                message: 'Try a simpler word, or create it yourself.',
                action: FcButton.secondary(
                  label: 'Create “${query.trim().isEmpty ? 'food' : query.trim()}”',
                  icon: FcIcons.add,
                  expand: false,
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CustomFoodScreen(initialName: query))),
                ),
              ),
            );
          }
          return SliverPadding(
            padding: Insets.fromLTRB(Space.screen, Space.x3, Space.screen, 0),
            sliver: SliverToBoxAdapter(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: Insets.only(l: Space.x1, b: Space.x2),
                  child: Text('${hits.length} result${hits.length == 1 ? '' : 's'}', style: FcType.footnote.tint(context.fc.textSecondary)),
                ),
                _RowGroup(children: [
                  for (final (i, h) in hits.indexed) TourAnchor(target: TourTarget.logFirstResult, enabled: i == 0, child: FoodHitTile(hit: h, onTap: () => onTap(h))),
                ]),
              ]),
            ),
          );
        },
      );
}

/// Search / browse row: name, source, protein — kcal as the number on the right.
class FoodHitTile extends StatelessWidget {
  const FoodHitTile({required this.hit, required this.onTap, super.key});
  final FoodHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final p = hit.proteinPer100;
    final meta = [
      if (p != null) 'P ${p.toStringAsFixed(p < 10 ? 1 : 0)} g',
      ?hit.brand,
    ].join(' · ');
    return Material(
      color: c.surface1,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Space.touch + Space.x3),
          child: Padding(
            padding: Insets.hv(Space.x4, Space.x2 + 2),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(hit.name, style: FcType.body.tint(c.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Row(children: [
                    SourceBadge(source: hit.source, verified: hit.verified, recipe: hit.isRecipe, compact: true),
                    if (meta.isNotEmpty) ...[
                      Gap.h4,
                      Flexible(child: Text(meta, style: FcType.footnote.tabular.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ],
                  ]),
                ]),
              ),
              Gap.h12,
              if (hit.kcalPer100 != null)
                Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
                  Text('${hit.kcalPer100!.round()}', style: FcType.headline.tabular.tint(c.textPrimary)),
                  Text('kcal/100 g', style: FcType.caption.tint(c.textTertiary)),
                ]),
            ]),
          ),
        ),
      ),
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
    final c = context.fc;
    void push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    return Padding(
      padding: Insets.fromLTRB(Space.screen, Space.x6, Space.screen, Space.x4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _ActionTile(icon: FcIcons.paste, label: 'Paste capture', sub: 'Log a meal from your AI assistant', onTap: () => unawaited(PasteFlow.fromClipboard(context, ref))),
        Gap.v8,
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _ActionTile(icon: FcIcons.quickAdd, label: 'Quick add', onTap: () => unawaited(showQuickAddSheet(context, ref, slot: target.slot, day: target.day)))),
          Gap.h8,
          Expanded(child: _ActionTile(icon: FcIcons.add, label: 'Create food', onTap: () => push(const CustomFoodScreen()))),
          Gap.h8,
          Expanded(child: _ActionTile(icon: FcIcons.recipe, label: 'New recipe', onTap: () => push(const RecipeComposerScreen()))),
        ]),
        Gap.v32,
        FutureBuilder(
          future: Future.wait([foods.recentFoods(), foods.frequentFoods(limit: 8)]),
          builder: (context, snap) {
            if (!snap.hasData) return const Skeleton();
            final recent = snap.data![0];
            final frequent = snap.data![1];
            if (recent.isEmpty) {
              return const EmptyState(
                art: EmptyArt.plate,
                title: 'Your foods will live here',
                message: 'Search 369 verified foods above. Recents show up after a few logs.',
                compact: true,
              );
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SectionHeader('Recent'),
              Wrap(spacing: Space.x2, runSpacing: Space.x2, children: [
                for (final h in recent) _RecentChip(label: h.name, onTap: () => onTap(h)),
              ]),
              if (frequent.isNotEmpty) ...[
                Gap.v32,
                const SectionHeader('Frequent'),
                _RowGroup(children: [for (final h in frequent) FoodHitTile(hit: h, onTap: () => onTap(h))]),
              ],
            ]);
          },
        ),
        FutureBuilder(
          future: foods.templates(),
          builder: (context, snap) {
            final ts = snap.data ?? const [];
            if (ts.isEmpty) return const SizedBox.shrink();
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Gap.v32,
              TourAnchor(
                target: TourTarget.logTemplates,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SectionHeader('Meal templates'),
              _RowGroup(children: [
                for (final tp in ts)
                  _ListRow(
                    icon: FcIcons.template,
                    title: tp.template.name,
                    sub: '${tp.items.length} items · ${Fmt.kcal(tp.items.fold<double>(0, (a, i) => a + ((jsonDecode(i.nutrientsJson ?? '{}') as Map<String, dynamic>)[NutrientKeys.energy] as num? ?? 0)))}',
                    onLongPress: () async {
                      await foods.deleteTemplate(tp.template.id);
                      ref.read(appActionsProvider).changed();
                    },
                    trailing: FcIconButton(
                      icon: FcIcons.logTemplate,
                      label: 'Log template',
                      color: c.textSecondary,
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
                        Haptics.success();
                        if (context.mounted) showToast(context, 'Logged ${tp.template.name}', icon: FcIcons.check);
                      },
                    ),
                  ),
              ]),
                ]),
              ),
            ]);
          },
        ),
        FutureBuilder(
          future: foods.listRecipes(),
          builder: (context, snap) {
            final rs = snap.data ?? const [];
            if (rs.isEmpty) return const SizedBox.shrink();
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Gap.v32,
              const SectionHeader('Recipes'),
              _RowGroup(children: [
                for (final r in rs)
                  _ListRow(
                    icon: FcIcons.recipe,
                    title: r.recipe.name,
                    sub: '${(r.per100[NutrientKeys.energy] ?? 0).round()} kcal/100 g${r.recipe.servings != null ? ' · ${r.recipe.servings!.toStringAsFixed(0)} servings' : ''}',
                    onTap: () => onTap(FoodHit(id: r.recipe.id, name: r.recipe.name, source: 'recipe', verified: false, kcalPer100: r.per100[NutrientKeys.energy], proteinPer100: r.per100[NutrientKeys.protein], isRecipe: true)),
                    trailing: FcIconButton(
                      icon: FcIcons.edit,
                      label: 'Edit recipe',
                      color: c.textSecondary,
                      onPressed: () => push(RecipeComposerScreen(recipeId: r.recipe.id)),
                    ),
                  ),
              ]),
            ]);
          },
        ),
      ]),
    );
  }
}

/// Quiet tonal action tile; the wide variant (with [sub]) leads the row.
class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.onTap, this.sub});
  final IconData icon;
  final String label;
  final String? sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final wide = sub != null;
    return FcCard(
      onTap: onTap,
      semanticLabel: label,
      padding: wide ? Insets.hv(Space.x4, Space.x3) : Insets.hv(Space.x2, Space.x3),
      child: wide
          ? Row(children: [
              Container(
                width: Space.touch - Space.x1,
                height: Space.touch - Space.x1,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.surface2, borderRadius: Radii.chipR),
                child: Icon(icon, size: Sizes.icon, color: c.textPrimary),
              ),
              Gap.h12,
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(label, style: FcType.headline.tint(c.textPrimary)),
                  Text(sub!, style: FcType.footnote.tint(c.textSecondary), maxLines: 2),
                ]),
              ),
              Icon(FcIcons.chevron, size: Sizes.iconSmall, color: c.textTertiary),
            ])
          : Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: Sizes.icon, color: c.textSecondary),
              Gap.v8,
              Text(label, style: FcType.footnote.semibold.tint(c.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
            ]),
    );
  }
}

class _RecentChip extends StatelessWidget {
  const _RecentChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Add $label',
      scale: 0.95,
      child: Container(
        constraints: const BoxConstraints(minHeight: Space.touch - Space.x1),
        padding: Insets.hv(Space.x3 + 2, Space.x2),
        decoration: BoxDecoration(color: c.surface2, borderRadius: Radii.pillR),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(FcIcons.add, size: Sizes.iconSmall - 2, color: c.textTertiary),
          Gap.h4,
          Flexible(child: Text(label, style: FcType.subhead.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({required this.icon, required this.title, required this.sub, this.trailing, this.onTap, this.onLongPress});
  final IconData icon;
  final String title;
  final String sub;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Material(
      color: c.surface1,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: Insets.fromLTRB(Space.x4, Space.x2, Space.x1, Space.x2),
          child: Row(children: [
            Icon(icon, size: Sizes.icon - 2, color: c.textSecondary),
            Gap.h12,
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(title, style: FcType.body.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(sub, style: FcType.footnote.tabular.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
            ?trailing,
          ]),
        ),
      ),
    );
  }
}

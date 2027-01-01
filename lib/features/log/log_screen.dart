import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart' hide SourceBadge;
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/capture/capture_prompt.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
import 'package:forkcast/features/foods/custom_food_screen.dart';
import 'package:forkcast/features/foods/food_badges.dart';
import 'package:forkcast/features/foods/recipe_composer_screen.dart';
import 'package:forkcast/features/log/add_food_sheet.dart';
import 'package:forkcast/features/log/log_actions.dart';
import 'package:forkcast/features/photo/food_photo_screen.dart';
import 'package:forkcast/features/today/entry_sheets.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the food finder for a day and meal, ready to type.
Future<void> openLog(BuildContext context, LogTarget target, {bool focus = true}) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LogScreen(target: target, focus: focus), fullscreenDialog: true));

/// Everything the finder shows before typing.
typedef _Shelf = ({UsualMeal? usual, List<FoodHit> now, List<({MealTemplate template, List<MealTemplateItem> items})> meals, List<RecipeDetail> recipes, List<LogEntry> logged});

class LogScreen extends ConsumerStatefulWidget {
  const LogScreen({required this.target, super.key, this.focus = true});
  final LogTarget target;
  final bool focus;
  @override
  ConsumerState<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends ConsumerState<LogScreen> {
  final _query = TextEditingController();
  late LogTarget _target = widget.target;
  bool _choosing = false;
  FoodFilter _filter = FoodFilter.all;
  List<FoodHit>? _hits;
  _Shelf? _shelf;
  List<FoodHit> _starters = const [];
  int _turn = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  bool get _browsing => _query.text.trim().isEmpty && _filter == FoodFilter.all;

  /// Every keystroke searches; only the newest answer is shown.
  Future<void> _search() async {
    final turn = ++_turn;
    if (_browsing) {
      setState(() => _hits = null);
      return;
    }
    final hits = await ref.read(foodRepoProvider).search(_query.text, filter: _filter, now: _when);
    if (mounted && turn == _turn) setState(() => _hits = hits);
  }

  /// The time habits are ranked for: now, or the meal's usual time.
  DateTime get _when {
    final now = ref.read(clockProvider)();
    return sameDay(_target.day, now) && MealSlot.fromTime(now) == _target.slot ? now : atMinute(dayOf(now), _target.slot.defaultMinuteOfDay);
  }

  Future<void> _load() async {
    final foods = ref.read(foodRepoProvider);
    final logs = ref.read(logRepoProvider);
    final t = _target;
    final logged = [for (final e in await logs.forDay(t.day)) if (e.mealSlot == t.slot) e];
    final shelf = (
      usual: logged.isEmpty ? await logs.usualMeal(t.slot, t.day) : null,
      now: [for (final h in await foods.search('', limit: 14, now: _when)) if (h.uses > 0) h],
      meals: await foods.templates(),
      recipes: await foods.listRecipes(),
      logged: logged,
    );
    final starters = shelf.now.isEmpty ? await foods.starters(t.slot) : const <FoodHit>[];
    if (mounted && t == _target) {
      setState(() {
        _shelf = shelf;
        _starters = starters;
      });
    }
  }

  void _retarget(LogTarget t) {
    setState(() => _target = t);
    unawaited(_load());
    unawaited(_search());
  }

  Future<void> _open(FoodHit hit) async {
    FocusScope.of(context).unfocus();
    final added = await showAddFoodSheet(context, hit: hit, day: _target.day, slot: _target.slot);
    if ((added ?? false) && mounted) {
      _query.clear();
      unawaited(_search());
    }
  }

  /// One tap: the same amount as last time.
  Future<void> _addAgain(FoodHit h) async {
    final g = h.lastGrams!;
    final actions = LogActions(ref, context);
    final per100 = await ref.read(foodRepoProvider).per100(h.id);
    await actions.add([
      LogDraft(name: h.name, slot: _target.slot, eatenAt: actions.timeFor(_target.day, _target.slot), day: _target.day, grams: g, nutrients: NutrientMath.scalePer100(per100, g), foodId: h.id),
    ], message: 'Added ${Fmt.grams(g)} ${h.name}');
  }

  Future<void> _addMeal(({MealTemplate template, List<MealTemplateItem> items}) m) {
    final actions = LogActions(ref, context);
    final at = actions.timeFor(_target.day, _target.slot);
    return actions.add([
      for (final i in m.items)
        LogDraft(name: i.name, slot: _target.slot, eatenAt: at, day: _target.day, grams: i.grams, nutrients: decodeNutrients(i.nutrientsJson ?? '{}'), foodId: i.foodId, recipeId: i.recipeId),
    ], message: 'Added ${m.template.name}');
  }

  void _push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  static String _filterLabel(FoodFilter f) => switch (f) {
        FoodFilter.all => 'All',
        FoodFilter.verified => 'Verified',
        FoodFilter.mine => 'My foods',
        FoodFilter.tempo => 'Tempo',
        FoodFilter.recipes => 'Recipes',
      };

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    ref.listen(dataVersionProvider, (_, _) {
      unawaited(_load());
      unawaited(_search());
    });
    final now = ref.read(clockProvider)();
    final today = dayOf(now);
    final dayLabel = sameDay(_target.day, today)
        ? 'today'
        : sameDay(_target.day, addDays(today, -1))
            ? 'yesterday'
            : sameDay(_target.day, addDays(today, 1))
                ? 'tomorrow'
                : Fmt.shortDay(_target.day);
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.8);
    final hits = _hits;
    final shelf = _shelf;
    final logged = shelf?.logged ?? const <LogEntry>[];
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: Insets.fromLTRB(Space.x2, Space.x1, Space.screen, Space.x1),
            child: Row(children: [
              FcIconButton(icon: FcIcons.close, label: 'Close', onPressed: () => Navigator.of(context).maybePop()),
              Expanded(
                child: Pressable(
                  onTap: () => setState(() => _choosing = !_choosing),
                  semanticLabel: 'Adding to ${_target.slot.label}, $dayLabel. Change',
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: Space.touch),
                    child: Row(children: [
                      Flexible(child: Text('${_target.slot.label} $dayLabel', style: FcType.title2.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      Gap.h4,
                      AnimatedRotation(turns: _choosing ? .5 : 0, duration: Motion.base, child: Icon(FcIcons.down, size: Sizes.iconSmall + 2, color: c.textSecondary)),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
          AnimatedSize(
            duration: Motion.of(context, Motion.base),
            curve: Motion.emphasized,
            alignment: Alignment.topCenter,
            child: !_choosing
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: Insets.fromLTRB(Space.screen, 0, Space.screen, Space.x3),
                    child: Column(children: [
                      DateStrip(days: [for (var i = 5; i >= -1; i--) addDays(today, -i)], selected: _target.day, today: today, onSelect: (d) => _retarget(LogTarget(d, _target.slot)), weekday: Fmt.weekday),
                      Gap.v12,
                      FcSegmented<MealSlot>(values: MealSlot.values, selected: _target.slot, label: (s) => s.label, onChanged: (s) => _retarget(LogTarget(_target.day, s))),
                    ]),
                  ),
          ),
          Padding(
            padding: Insets.h(Space.screen),
            child: TourAnchor(
              target: TourTarget.logSearch,
              child: FcSearchField(
                fieldKey: const Key('food-search'),
                controller: _query,
                autofocus: widget.focus && !TourScope.active(context),
                hint: 'Search foods and recipes',
                onChanged: (_) => unawaited(_search()),
                onSubmitted: (_) {
                  final h = _hits;
                  if (h != null && h.isNotEmpty) unawaited(_open(h.first));
                },
              ),
            ),
          ),
          Gap.v8,
          TourAnchor(
            target: TourTarget.logFilters,
            child: SizedBox(
              height: Space.touch * scale,
              child: ListView(scrollDirection: Axis.horizontal, padding: Insets.h(Space.screen), children: [
                for (final f in FoodFilter.values)
                  Padding(
                    padding: Insets.only(r: Space.x2),
                    child: FcChoiceChip(
                      label: _filterLabel(f),
                      selected: _filter == f,
                      onTap: () {
                        _filter = f;
                        unawaited(_search());
                        setState(() {});
                      },
                    ),
                  ),
              ]),
            ),
          ),
          Expanded(
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              scrollCacheExtent: FcBuildAhead.of(context) ? const ScrollCacheExtent.pixels(FcBuildAhead.extent) : null,
              slivers: [
                if (LogActions.isLateFor(addDays(today, -1), now) && sameDay(_target.day, today))
                  _pad(
                    _LateNight(
                      day: addDays(today, -1),
                      onYesterday: () => _retarget(LogTarget(addDays(today, -1), _target.slot)),
                    ),
                  ),
                if (!_browsing) ...[
                  if (_filter == FoodFilter.tempo && _query.text.trim().isEmpty)
                    _pad(_TempoIntro(empty: hits?.isEmpty ?? true, onPaste: () => unawaited(PasteFlow.fromClipboard(context, ref, target: _target, tempo: true)))),
                  // Always there in My foods; an empty list offers it in its own note.
                  if (_filter == FoodFilter.mine && (hits?.isNotEmpty ?? false))
                    _pad(FcButton.secondary(
                      key: const Key('my-foods-create'),
                      label: 'Create food',
                      icon: FcIcons.add,
                      onPressed: () => _push(CustomFoodScreen(initialName: _query.text.trim())),
                    )),
                  if (hits == null)
                    const SliverToBoxAdapter()
                  else if (hits.isEmpty && _filter == FoodFilter.tempo && _query.text.trim().isEmpty)
                    const SliverToBoxAdapter()
                  else if (hits.isEmpty)
                    SliverToBoxAdapter(child: _NoMatch(query: _query.text.trim(), onCreate: () => _push(CustomFoodScreen(initialName: _query.text.trim()))))
                  else
                    SliverPadding(
                      padding: Insets.fromLTRB(Space.screen, Space.x2, Space.screen, Space.x6),
                      sliver: SliverList.builder(
                        itemCount: hits.length,
                        itemBuilder: (_, i) => TourAnchor(
                          target: TourTarget.logFirstResult,
                          enabled: i == 0,
                          child: FoodHitTile(hit: hits[i], now: now, onTap: () => unawaited(_open(hits[i])), onAdd: hits[i].lastGrams == null ? null : () => unawaited(_addAgain(hits[i]))),
                        ),
                      ),
                    ),
                ] else if (shelf != null) ...[
                  _pad(_Ways(
                    onPhoto: () => unawaited(logFromPhoto(context, ref, _target)),
                    onPaste: () => unawaited(PasteFlow.fromClipboard(context, ref, target: _target)),
                    onQuick: () => unawaited(showQuickAddSheet(context, ref, slot: _target.slot, day: _target.day)),
                    onFood: () => _push(const CustomFoodScreen()),
                    onRecipe: () => _push(const RecipeComposerScreen()),
                  )),
                  if (shelf.usual case final u?)
                    _pad(_Usual(meal: u, slot: _target.slot, onAdd: () => unawaited(LogActions(ref, context).logUsual(u, _target.slot, _target.day)))),
                  if (shelf.now.isNotEmpty) ...[
                    _pad(SectionHeader('Often around now', padding: Insets.only(t: Space.x4))),
                    SliverPadding(
                      padding: Insets.screen,
                      sliver: SliverList.list(children: [
                        for (final h in shelf.now)
                          FoodHitTile(hit: h, now: now, onTap: () => unawaited(_open(h)), onAdd: h.lastGrams == null ? null : () => unawaited(_addAgain(h))),
                      ]),
                    ),
                  ] else if (_starters.isNotEmpty) ...[
                    _pad(SectionHeader('Common for ${_target.slot == MealSlot.snack ? 'a snack' : _target.slot.label.toLowerCase()}', padding: Insets.only(t: Space.x4))),
                    SliverPadding(
                      padding: Insets.screen,
                      sliver: SliverList.list(children: [for (final h in _starters) FoodHitTile(hit: h, onTap: () => unawaited(_open(h)))]),
                    ),
                  ],
                  if (shelf.meals.isNotEmpty)
                    _pad(TourAnchor(
                      target: TourTarget.logTemplates,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const SectionHeader('Your meals'),
                        for (final m in shelf.meals) _MealRow(meal: m, onAdd: () => unawaited(_addMeal(m)), onDelete: () => unawaited(_deleteMeal(m))),
                      ]),
                    )),
                  if (shelf.recipes.isNotEmpty)
                    _pad(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      const SectionHeader('Recipes'),
                      for (final r in shelf.recipes)
                        FoodHitTile(
                          hit: FoodHit(id: r.recipe.id, name: r.recipe.name, source: 'recipe', verified: false, kcalPer100: r.per100[NutrientKeys.energy], proteinPer100: r.per100[NutrientKeys.protein], isRecipe: true),
                          onTap: () => unawaited(_open(FoodHit(id: r.recipe.id, name: r.recipe.name, source: 'recipe', verified: false, kcalPer100: r.per100[NutrientKeys.energy], proteinPer100: r.per100[NutrientKeys.protein], isRecipe: true))),
                          onEdit: () => _push(RecipeComposerScreen(recipeId: r.recipe.id)),
                        ),
                    ])),
                ],
                const SliverToBoxAdapter(child: Gap.v40),
              ],
            ),
          ),
          AnimatedSize(
            duration: Motion.of(context, Motion.base),
            curve: Motion.emphasized,
            child: logged.isEmpty ? const SizedBox(width: double.infinity) : _Tray(entries: logged, slot: _target.slot),
          ),
        ]),
      ),
    );
  }

  Widget _pad(Widget child) => SliverPadding(padding: Insets.fromLTRB(Space.screen, Space.x3, Space.screen, 0), sliver: SliverToBoxAdapter(child: child));

  Future<void> _deleteMeal(({MealTemplate template, List<MealTemplateItem> items}) m) async {
    final foods = ref.read(foodRepoProvider);
    final app = ref.read(appActionsProvider);
    final toast = Toaster.of(context);
    await foods.deleteTemplate(m.template.id);
    app.changed();
    toast.show('Deleted ${m.template.name}', icon: FcIcons.delete, action: 'Undo', onAction: () => unawaited(foods.restoreTemplate(m.template, m.items).then((_) => app.changed())));
  }
}

/// After midnight: does this belong to the evening before?
class _LateNight extends StatelessWidget {
  const _LateNight({required this.day, required this.onYesterday});
  final DateTime day;
  final VoidCallback onYesterday;
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(FcIcons.moon, size: Sizes.icon, color: context.fc.textSecondary),
        Gap.h12,
        Expanded(child: Text('Past midnight. Still part of ${Fmt.weekdayLong(day)}?', style: FcType.subhead.tint(context.fc.textPrimary))),
        FcButton.secondary(label: 'Yes', size: FcButtonSize.small, expand: false, onPressed: onYesterday),
      ]);
}

/// What Tempo is, and the two steps to fill it.
class _TempoIntro extends StatefulWidget {
  const _TempoIntro({required this.empty, required this.onPaste});
  final bool empty;
  final VoidCallback onPaste;
  @override
  State<_TempoIntro> createState() => _TempoIntroState();
}

class _TempoIntroState extends State<_TempoIntro> {
  bool _copied = false;

  Future<void> _copy() async {
    // The tour's practice copy never touches the real clipboard.
    if (!TourScope.active(context)) await Clipboard.setData(const ClipboardData(text: tempoPrompt));
    Haptics.success();
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Here for a day', style: FcType.title1.tint(c.textPrimary)),
      Gap.v4,
      Text(
        _copied
            ? 'Copied. Send it to your AI chat with one photo of your food, then come back with the answer.'
            : 'For food you won’t have again soon. Take a photo, let your AI chat read it, and it stays here for 24 hours. What you log stays in your diary.',
        style: FcType.body.tint(c.textSecondary),
      ),
      Gap.v16,
      FcButton(key: const Key('tempo-copy'), label: _copied ? 'Copy it again' : 'Copy photo prompt', icon: _copied ? FcIcons.check : FcIcons.copy, onPressed: () => unawaited(_copy())),
      Gap.v8,
      FcButton.secondary(key: const Key('tempo-paste'), label: 'Paste the answer', icon: FcIcons.paste, onPressed: widget.onPaste),
      if (!widget.empty) Gap.v12,
    ]);
  }
}

/// The other ways in, side by side.
class _Ways extends StatelessWidget {
  const _Ways({required this.onPhoto, required this.onPaste, required this.onQuick, required this.onFood, required this.onRecipe});
  final VoidCallback onPhoto;
  final VoidCallback onPaste;
  final VoidCallback onQuick;
  final VoidCallback onFood;
  final VoidCallback onRecipe;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    Widget way(IconData icon, String label, VoidCallback onTap, {Key? key}) => Expanded(
          child: Pressable(
            key: key,
            onTap: onTap,
            semanticLabel: label,
            child: Padding(
              padding: Insets.v(Space.x2),
              child: Column(children: [
                Container(width: Space.x12, height: Space.x12, decoration: BoxDecoration(color: c.surface2, shape: BoxShape.circle), child: Icon(icon, size: Sizes.icon + 2, color: c.textPrimary)),
                Gap.v8,
                // "AI chat" stays together when the label wraps.
                Text(label.replaceAll('AI chat', 'AI\u00A0chat'), style: FcType.footnote.semibold.tint(c.textPrimary), textAlign: TextAlign.center, maxLines: 2),
              ]),
            ),
          ),
        );
    return TourAnchor(
      target: TourTarget.logWays,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        way(FcIcons.camera, 'Photo', onPhoto),
        way(FcIcons.paste, 'Paste from AI chat', onPaste, key: const Key('log-paste')),
        way(FcIcons.quickAdd, 'Quick calories', onQuick),
        way(FcIcons.add, 'New food', onFood),
        way(FcIcons.recipe, 'New recipe', onRecipe),
      ]),
    );
  }
}

/// The meal this person usually has now: one tap.
class _Usual extends ConsumerWidget {
  const _Usual({required this.meal, required this.slot, required this.onAdd});
  final UsualMeal meal;
  final MealSlot slot;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final names = meal.entries.map((e) => e.name.split(',').first).join(', ');
    return FcCard(
      child: Row(children: [
        SizedBox(
          width: Space.x10 + Space.x4 * (meal.entries.length.clamp(1, 3) - 1) + Space.x1,
          height: Space.touch,
          child: Stack(children: [
            for (final (i, e) in meal.entries.take(3).indexed) Positioned(left: i * Space.x4, child: FoodGlyph(ref.foodIcons.of(e.name, foodId: e.foodId))),
          ]),
        ),
        Gap.h12,
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Your usual ${slot.label.toLowerCase()}', style: FcType.headline.tint(c.textPrimary)),
            Text('$names · ${Fmt.kcal(meal.kcal)}', style: FcType.footnote.tint(c.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
          ]),
        ),
        Gap.h8,
        FcButton(label: 'Add', size: FcButtonSize.small, expand: false, onPressed: onAdd),
      ]),
    );
  }
}

/// A food in a list: what it looks like, its name, and either the amount you
/// had last time (one tap to repeat) or its energy per 100 g.
class FoodHitTile extends ConsumerWidget {
  const FoodHitTile({required this.hit, required this.onTap, super.key, this.onAdd, this.onEdit, this.now});
  final FoodHit hit;

  /// Needed to say how long a Tempo food has left.
  final DateTime? now;
  final VoidCallback onTap;
  final VoidCallback? onAdd;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final kcal = hit.kcalPer100;
    final last = hit.lastGrams;
    final left = now == null ? null : hit.leavesAt?.difference(now!);
    final meta = [
      if (left != null) '${left.inHours > 0 ? '${left.inHours} h' : '${left.inMinutes} min'} left',
      if (kcal == null) 'calories unknown' else if (last != null) '${Fmt.grams(last)} · ${Fmt.kcal(kcal * last / 100)}' else '${kcal.round()} kcal per 100 g',
      ?hit.brand,
    ].join(' · ');
    return Row(children: [
      Expanded(
        child: Pressable(
          onTap: onTap,
          scale: .985,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Space.x12 + Space.x3),
            child: Row(children: [
              ExcludeSemantics(child: FoodGlyph(ref.foodIcons.of(hit.name, foodId: hit.isRecipe ? null : hit.id, group: hit.isRecipe ? 'recipe' : hit.group), size: Space.x12)),
              Gap.h12,
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(hit.name, style: FcType.body.tint(c.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                  Row(children: [
                    SourceBadge(source: hit.source, verified: hit.verified, recipe: hit.isRecipe, compact: true),
                    Gap.h4,
                    Flexible(child: Text(meta, style: FcType.footnote.tabular.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
      if (onEdit != null) FcIconButton(icon: FcIcons.edit, label: 'Edit ${hit.name}', color: c.textSecondary, onPressed: onEdit),
      if (onAdd != null) FcIconButton(icon: FcIcons.add, label: 'Add ${Fmt.grams(last!)} ${hit.name}', color: c.accent, onPressed: onAdd),
    ]);
  }
}

class _MealRow extends ConsumerWidget {
  const _MealRow({required this.meal, required this.onAdd, required this.onDelete});
  final ({MealTemplate template, List<MealTemplateItem> items}) meal;
  final VoidCallback onAdd;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final kcal = meal.items.fold<double>(0, (a, i) => a + (decodeNutrients(i.nutrientsJson ?? '{}')[NutrientKeys.energy] ?? 0));
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Space.x12 + Space.x3),
      child: Row(children: [
        FoodGlyph(meal.items.isEmpty ? FoodLook.of(meal.template.name) : ref.foodIcons.of(meal.items.first.name, foodId: meal.items.first.foodId), size: Space.x12),
        Gap.h12,
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(meal.template.name, style: FcType.body.tint(c.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
            Text('${plural(meal.items.length, 'food')} · ${Fmt.kcal(kcal)}', style: FcType.footnote.tabular.tint(c.textSecondary)),
          ]),
        ),
        FcIconButton(icon: FcIcons.delete, label: 'Delete ${meal.template.name}', color: c.textSecondary, onPressed: onDelete),
        FcIconButton(icon: FcIcons.add, label: 'Add ${meal.template.name}', color: c.accent, onPressed: onAdd),
      ]),
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.query, required this.onCreate});
  final String query;
  final VoidCallback onCreate;
  @override
  Widget build(BuildContext context) => EmptyState(
        art: EmptyArt.search,
        title: query.isEmpty ? 'Nothing here yet' : 'No “$query” yet',
        message: query.isEmpty ? 'Foods you create or save will show up here.' : 'Try fewer letters, or add it once and it’s yours.',
        action: FcButton.secondary(label: query.isEmpty ? 'Create food' : 'Create “$query”', icon: FcIcons.add, expand: false, onPressed: onCreate),
      );
}

/// What is in this meal so far. Appears with the first food.
class _Tray extends StatelessWidget {
  const _Tray({required this.entries, required this.slot});
  final List<LogEntry> entries;
  final MealSlot slot;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final kcal = entries.fold<double>(0, (a, e) => a + e.kcal);
    return DecoratedBox(
      decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.sheetTop),
      child: SafeArea(
        top: false,
        minimum: Insets.only(b: Space.x3),
        child: Padding(
          padding: Insets.fromLTRB(Space.screen, Space.x3, Space.screen, 0),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                CountUp(kcal, suffix: ' kcal', style: FcType.headline.tint(c.textPrimary)),
                Text('${plural(entries.length, 'food')} in ${slot.label.toLowerCase()}', style: FcType.footnote.tint(c.textSecondary)),
              ]),
            ),
            FcButton(label: 'Done', size: FcButtonSize.small, expand: false, onPressed: () => Navigator.of(context).maybePop()),
          ]),
        ),
      ),
    );
  }
}

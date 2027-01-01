import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/photo/dish_guess.dart';
import 'package:forkcast/features/foods/custom_food_screen.dart';
import 'package:forkcast/features/log/add_food_sheet.dart';
import 'package:forkcast/features/log/amount_editor.dart';
import 'package:forkcast/features/log/log_actions.dart';
import 'package:forkcast/features/log/log_screen.dart' show FoodHitTile;
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

/// Camera or library → photo → what it could be → amount.
Future<void> logFromPhoto(BuildContext context, WidgetRef ref, LogTarget target) async {
  if (TourScope.active(context)) return showToast(context, 'Photos work outside the tour', icon: FcIcons.camera);
  final photo = await takePhoto(context, ref, title: 'Photo of your food', subtitle: 'One food or several next to each other. The photo stays on your phone and isn’t kept.');
  if (photo == null || !context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FoodPhotoScreen(photo: photo, target: target), fullscreenDialog: true));
}

/// Asks for the camera or the library, then for one photo. Null when there is none.
Future<Uint8List?> takePhoto(BuildContext context, WidgetRef ref, {required String title, required String subtitle, double side = 1024}) async {
  final toast = Toaster.of(context);
  final camera = await showFcSheet<bool>(context, builder: (_) => _SourceSheet(title, subtitle));
  if (camera == null) return null;
  try {
    return await ref.read(photoSourceProvider).take(camera: camera, side: side);
  } on PlatformException catch (e) {
    toast.show(
      e.code.contains('denied') ? 'Allow ${camera ? 'the camera' : 'photos'} for Forkcast in your phone’s settings' : 'That didn’t open. You can choose a photo instead.',
      icon: FcIcons.camera,
    );
    return null;
  }
}

class _SourceSheet extends StatelessWidget {
  const _SourceSheet(this.title, this.subtitle);
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => SheetScaffold(
        title: title,
        subtitle: subtitle,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          FcButton(key: const Key('photo-camera'), label: 'Take a photo', icon: FcIcons.camera, onPressed: () => Navigator.pop(context, true)),
          Gap.v8,
          FcButton.secondary(key: const Key('photo-library'), label: 'Choose a photo', onPressed: () => Navigator.pop(context, false)),
        ]),
      );
}

/// A dish the photo could show, with the food its nutrition comes from.
typedef _Option = ({DishGuess guess, FoodHit food});

class FoodPhotoScreen extends ConsumerStatefulWidget {
  const FoodPhotoScreen({required this.photo, required this.target, super.key});
  final Uint8List photo;
  final LogTarget target;
  @override
  ConsumerState<FoodPhotoScreen> createState() => _FoodPhotoScreenState();
}

/// One of several foods in the photo, with the amount to log.
class _Item {
  _Item(this.options, this.area);
  final List<_Option> options;

  /// Null for a food the user added.
  final PhotoArea? area;
  bool on = true;
  late FoodHit food;
  double grams = 100;
  NutrientMap per100 = const {};
  List<PortionOption> portions = const [];

  double? get kcal => NutrientMath.scalePer100(per100, grams)[NutrientKeys.energy];

  Future<bool> choose(FoodRepository foods, FoodHit hit) async {
    final a = await loadAmounts(foods, hit);
    if (a == null) return false;
    food = hit;
    per100 = a.per100;
    portions = a.portions;
    grams = a.grams;
    return true;
  }
}

class _FoodPhotoScreenState extends ConsumerState<FoodPhotoScreen> {
  final _query = TextEditingController();
  final _focus = FocusNode();
  List<_Option>? _options;

  /// Filled when the photo shows several foods.
  final _items = <_Item>[];
  ui.Image? _picture;
  late MealSlot _slot = widget.target.slot;
  bool _done = false;
  List<FoodHit>? _hits;
  int _turn = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_recognize());
  }

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    _picture?.dispose();
    super.dispose();
  }

  Future<void> _recognize() async {
    final foods = ref.read(foodRepoProvider);
    var options = const <_Option>[];
    final items = <_Item>[];
    ui.Image? picture;
    try {
      final spots = await ref.read(dishRecognizerProvider).recognize(widget.photo);
      for (final spot in spots) {
        options = [
          for (final g in spot.guesses)
            if (await foods.bySourceRef(g.label.foodRef) case final food?) (guess: g, food: food),
        ];
        if (spots.length == 1 || options.isEmpty) continue;
        final item = _Item(options, spot.area);
        if (await item.choose(foods, _named(options.first))) items.add(item);
      }
      if (items.length > 1) picture = await decodeImageFromList(widget.photo);
    } on Object catch (e) {
      // Typing what it is always works.
      debugPrint('Photo not recognized: $e');
    }
    if (!mounted) return picture?.dispose();
    setState(() {
      _options = options;
      if (items.length > 1) _items.addAll(items);
      _picture = picture;
    });
  }

  FoodHit _named(_Option o) => o.food.named(o.guess.label.name);

  Future<void> _search() async {
    final turn = ++_turn;
    final q = _query.text.trim();
    final hits = q.isEmpty ? null : await ref.read(foodRepoProvider).search(q, now: ref.read(clockProvider)());
    if (mounted && turn == _turn) setState(() => _hits = hits);
  }

  Future<void> _open(FoodHit hit) async {
    _focus.unfocus();
    if (_items.isNotEmpty) {
      // One more food for the list.
      final item = _Item(const [], null);
      if (!await item.choose(ref.read(foodRepoProvider), hit) || !mounted) return;
      _query.clear();
      setState(() {
        _hits = null;
        _items.add(item);
      });
      return _edit(item);
    }
    final added = await showAddFoodSheet(context, hit: hit, day: widget.target.day, slot: widget.target.slot);
    if ((added ?? false) && mounted) Navigator.pop(context);
  }

  Future<void> _edit(_Item item) async {
    await showFcSheet<void>(context, builder: (_) => _ItemSheet(item: item, named: _named));
    if (mounted) setState(() => item.on = item.grams > 0);
  }

  Future<void> _addAll() async {
    final chosen = [for (final i in _items) if (i.on && i.grams > 0) i];
    if (chosen.isEmpty || _done) return;
    setState(() => _done = true);
    final actions = LogActions(ref, context);
    final at = actions.timeFor(widget.target.day, _slot);
    await actions.add([
      for (final i in chosen)
        LogDraft(
          name: i.food.name,
          slot: _slot,
          eatenAt: at,
          day: widget.target.day,
          grams: i.grams,
          nutrients: NutrientMath.scalePer100(i.per100, i.grams),
          foodId: i.food.isRecipe ? null : i.food.id,
          recipeId: i.food.isRecipe ? i.food.id : null,
        ),
    ], message: 'Added ${plural(chosen.length, 'food')} to ${_slot.label.toLowerCase()}');
    if (!mounted) return;
    await Future<void>.delayed(Motion.of(context, Motion.base));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final options = _options;
    final several = _items.isNotEmpty;
    final chosen = _items.where((i) => i.on && i.grams > 0).length;
    final hits = _hits;
    final sure = options != null && options.isNotEmpty && options.first.guess.confidence >= PhotoIndex.sure;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: Insets.fromLTRB(Space.screen, Space.x1, Space.screen, Space.x10),
          children: [
            Row(children: [
              Transform.translate(
                offset: const Offset(-Space.x3, 0),
                child: Semantics(container: true, child: FcIconButton(icon: FcIcons.close, label: 'Close', onPressed: () => Navigator.of(context).maybePop())),
              ),
            ]),
            if (hits == null) ...[
              ClipRRect(
                borderRadius: Radii.cardR,
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.memory(widget.photo, fit: BoxFit.cover, semanticLabel: 'Your photo', errorBuilder: (_, _, _) => ColoredBox(color: c.surface2)),
                ),
              ),
              Gap.v16,
            ],
            Text(
              options == null
                  ? 'Looking…'
                  : several
                  ? '${_items.length} foods'
                  : options.isEmpty
                      ? 'What is it?'
                      : sure
                          ? 'Is it one of these?'
                          : 'Not sure about this one',
              style: FcType.title2.tint(c.textPrimary),
            ),
            Gap.v4,
            Text(several ? 'Tap one to correct it or set the amount.' : 'Pick the food, then set the amount.', style: FcType.subhead.tint(c.textSecondary)),
            Gap.v12,
            if (several && hits == null) ...[
              for (final i in _items)
                _ItemTile(
                  item: i,
                  picture: _picture,
                  onTap: () => unawaited(_edit(i)),
                  onToggle: () => setState(() => i.on = !i.on),
                ),
              Gap.v12,
            ],
            FcSearchField(fieldKey: const Key('photo-search'), controller: _query, focusNode: _focus, hint: several ? 'Add a food it missed' : 'Or type what it is', onChanged: (_) => unawaited(_search())),
            Gap.v8,
            if (hits != null) ...[
              for (final h in hits) FoodHitTile(hit: h, onTap: () => unawaited(_open(h))),
              if (hits.isEmpty) ...[
                Gap.v8,
                Text('No “${_query.text.trim()}” yet. Try a simpler name, or create it.', style: FcType.body.tint(c.textSecondary)),
              ],
              Gap.v12,
              FcButton.secondary(
                key: const Key('photo-create'),
                label: 'Create “${_query.text.trim()}”',
                icon: FcIcons.add,
                onPressed: () => unawaited(Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => CustomFoodScreen(initialName: _query.text.trim())))
                    .then((_) => _search())),
              ),
            ] else if (options == null)
              const Skeleton(height: Space.x20 * 3)
            else if (several) ...[
              Gap.v8,
              FcSegmented<MealSlot>(values: MealSlot.values, selected: _slot, label: (s) => s.label, onChanged: (s) => setState(() => _slot = s)),
              Gap.v16,
              FcButton(
                key: const Key('photo-add-all'),
                label: 'Add ${plural(chosen, 'food')} to ${_slot.label.toLowerCase()}',
                done: _done,
                onPressed: chosen == 0 ? null : _addAll,
              ),
            ] else
              for (final o in options)
                _OptionTile(option: o, onTap: () => unawaited(_open(_named(o)))),
          ],
        ),
      ),
    );
  }
}

/// The part of the photo a food was found in.
class _Crop extends StatelessWidget {
  const _Crop(this.picture, this.area);
  final ui.Image picture;
  final PhotoArea area;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: Radii.chipR,
        child: CustomPaint(size: const Size.square(Space.x12), painter: _CropPainter(picture, area)),
      );
}

class _CropPainter extends CustomPainter {
  const _CropPainter(this.picture, this.area);
  final ui.Image picture;
  final PhotoArea area;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
        picture,
        Rect.fromLTRB(area.left * picture.width, area.top * picture.height, area.right * picture.width, area.bottom * picture.height),
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.medium,
      );

  @override
  bool shouldRepaint(_CropPainter old) => old.picture != picture || old.area != area;
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({required this.item, required this.picture, required this.onTap, required this.onToggle});
  final _Item item;
  final ui.Image? picture;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final food = item.food;
    final area = item.area;
    final unsure = item.options.isNotEmpty && item.options.first.guess.confidence < PhotoIndex.sure && food.name == item.options.first.guess.label.name;
    final kcal = item.kcal;
    final meta = [Fmt.grams(item.grams), if (kcal != null) '${kcal.round()} kcal', if (unsure) 'not sure'].join(' · ');
    return Row(children: [
      Semantics(
        container: true,
        enabled: true,
        checked: item.on,
        label: 'Include ${food.name}',
        onTap: onToggle,
        excludeSemantics: true,
        child: Pressable(
          key: ValueKey('photo-tick-${food.name}'),
          onTap: onToggle,
          child: SizedBox.square(
            dimension: Space.touch,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: Sizes.icon,
                height: Sizes.icon,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: item.on ? c.accent : null,
                  border: item.on ? null : Border.all(color: c.textSecondary, width: 1.5),
                ),
                child: item.on ? Icon(FcIcons.check, size: Sizes.icon * .6, color: c.onAccent) : null,
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: Pressable(
          onTap: onTap,
          scale: .985,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Space.x12 + Space.x4),
            child: Opacity(
              opacity: item.on ? 1 : .5,
              child: Row(children: [
                ExcludeSemantics(
                  child: picture != null && area != null ? _Crop(picture!, area) : FoodGlyph(ref.foodIcons.of(food.name, foodId: food.isRecipe ? null : food.id, group: food.group), size: Space.x12),
                ),
                Gap.h12,
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(food.name, style: FcType.body.tint(c.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text(meta, style: FcType.footnote.tabular.tint(c.textSecondary)),
                  ]),
                ),
                Icon(FcIcons.chevron, size: Sizes.icon, color: c.textSecondary),
              ]),
            ),
          ),
        ),
      ),
    ]);
  }
}

/// Corrects one of several foods and sets its amount.
class _ItemSheet extends ConsumerStatefulWidget {
  const _ItemSheet({required this.item, required this.named});
  final _Item item;
  final FoodHit Function(_Option) named;
  @override
  ConsumerState<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends ConsumerState<_ItemSheet> {
  final _query = TextEditingController();
  List<FoodHit>? _hits;
  int _turn = 0;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final turn = ++_turn;
    final q = _query.text.trim();
    final hits = q.isEmpty ? null : await ref.read(foodRepoProvider).search(q, now: ref.read(clockProvider)());
    if (mounted && turn == _turn) setState(() => _hits = hits);
  }

  Future<void> _choose(FoodHit hit) async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!await widget.item.choose(ref.read(foodRepoProvider), hit) || !mounted) return;
    _query.clear();
    _turn++;
    setState(() => _hits = null);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final item = widget.item;
    final hits = _hits;
    return SheetScaffold(
      title: item.food.name,
      footer: FcButton(key: const Key('photo-item-done'), label: 'Done', onPressed: () => Navigator.pop(context)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (item.options.length > 1) ...[
          Text('Could also be', style: FcType.footnote.tint(c.textSecondary)),
          Gap.v4,
          Wrap(spacing: Space.x2, children: [
            for (final o in item.options)
              if (o.guess.label.name != item.food.name) FcChoiceChip(label: o.guess.label.name, selected: false, onTap: () => unawaited(_choose(widget.named(o)))),
          ]),
          Gap.v8,
        ],
        FcSearchField(fieldKey: const Key('photo-item-search'), controller: _query, hint: 'Something else', onChanged: (_) => unawaited(_search())),
        Gap.v16,
        if (hits != null) ...[
          for (final h in hits) FoodHitTile(hit: h, onTap: () => unawaited(_choose(h))),
          if (hits.isEmpty) Text('No “${_query.text.trim()}” yet. Try a simpler name.', style: FcType.body.tint(c.textSecondary)),
        ] else
          AmountEditor(
            key: ValueKey((item.food.id, item.food.name)),
            grams: item.grams,
            onChanged: (g) => setState(() => item.grams = g),
            nutrients: NutrientMath.scalePer100(item.per100, item.grams),
            portions: item.portions,
            dash: ref.watch(dashboardProvider).value,
            art: ref.foodIcons.of(item.food.name, foodId: item.food.isRecipe ? null : item.food.id, group: item.food.group),
          ),
      ]),
    );
  }
}

class _OptionTile extends ConsumerWidget {
  const _OptionTile({required this.option, required this.onTap});
  final _Option option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final label = option.guess.label;
    final food = option.food;
    final kcal = food.kcalPer100;
    final meta = [
      if (label.standIn) 'Closest match: ${food.name}' else if (food.name != label.name) food.name,
      if (kcal != null) '${kcal.round()} kcal per 100 g',
    ].join(' · ');
    return Pressable(
      onTap: onTap,
      scale: .985,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Space.x12 + Space.x3),
        child: Row(children: [
          ExcludeSemantics(child: FoodGlyph(ref.foodIcons.of(food.name, foodId: food.id, group: food.group), size: Space.x12)),
          Gap.h12,
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(label.name, style: FcType.body.tint(c.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
              Text(meta, style: FcType.footnote.tabular.tint(c.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
            ]),
          ),
          Icon(FcIcons.chevron, size: Sizes.icon, color: c.textSecondary),
        ]),
      ),
    );
  }
}

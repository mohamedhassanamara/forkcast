import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/domain/photo/dish_guess.dart';
import 'package:forkcast/features/foods/custom_food_screen.dart';
import 'package:forkcast/features/log/add_food_sheet.dart';
import 'package:forkcast/features/log/log_screen.dart' show FoodHitTile;
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

/// Camera or library → photo → what it could be → amount.
Future<void> logFromPhoto(BuildContext context, WidgetRef ref, LogTarget target) async {
  if (TourScope.active(context)) return showToast(context, 'Photos work outside the tour', icon: FcIcons.camera);
  final camera = await showFcSheet<bool>(context, builder: (_) => const _SourceSheet());
  if (camera == null || !context.mounted) return;
  final photo = await _take(context, ref, camera: camera);
  if (photo == null || !context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FoodPhotoScreen(photo: photo, target: target), fullscreenDialog: true));
}

Future<Uint8List?> _take(BuildContext context, WidgetRef ref, {required bool camera}) async {
  final toast = Toaster.of(context);
  try {
    return await ref.read(photoSourceProvider).take(camera: camera);
  } on PlatformException catch (e) {
    toast.show(
      e.code.contains('denied') ? 'Allow ${camera ? 'the camera' : 'photos'} for Forkcast in your phone’s settings' : 'That didn’t open. You can choose a photo instead.',
      icon: FcIcons.camera,
    );
    return null;
  }
}

class _SourceSheet extends StatelessWidget {
  const _SourceSheet();
  @override
  Widget build(BuildContext context) => SheetScaffold(
        title: 'Photo of your food',
        subtitle: 'One food at a time works best. The photo stays on your phone and isn’t kept.',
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

class _FoodPhotoScreenState extends ConsumerState<FoodPhotoScreen> {
  /// Below this the first guess is more often wrong than right.
  static const _sure = .35;

  final _query = TextEditingController();
  final _focus = FocusNode();
  List<_Option>? _options;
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
    super.dispose();
  }

  Future<void> _recognize() async {
    final foods = ref.read(foodRepoProvider);
    var options = const <_Option>[];
    try {
      final guesses = await ref.read(dishRecognizerProvider).recognize(widget.photo);
      options = [
        for (final g in guesses)
          if (await foods.bySourceRef(g.label.foodRef) case final food?) (guess: g, food: food),
      ];
    } on Object catch (e) {
      // Typing what it is always works.
      debugPrint('Photo not recognized: $e');
    }
    if (mounted) setState(() => _options = options);
  }

  Future<void> _search() async {
    final turn = ++_turn;
    final q = _query.text.trim();
    final hits = q.isEmpty ? null : await ref.read(foodRepoProvider).search(q, now: ref.read(clockProvider)());
    if (mounted && turn == _turn) setState(() => _hits = hits);
  }

  Future<void> _open(FoodHit hit) async {
    _focus.unfocus();
    final added = await showAddFoodSheet(context, hit: hit, day: widget.target.day, slot: widget.target.slot);
    if ((added ?? false) && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final options = _options;
    final hits = _hits;
    final sure = options != null && options.isNotEmpty && options.first.guess.confidence >= _sure;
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
                  : options.isEmpty
                      ? 'What is it?'
                      : sure
                          ? 'Is it one of these?'
                          : 'Not sure about this one',
              style: FcType.title2.tint(c.textPrimary),
            ),
            Gap.v4,
            Text('Pick the food, then set the amount.', style: FcType.subhead.tint(c.textSecondary)),
            Gap.v12,
            FcSearchField(fieldKey: const Key('photo-search'), controller: _query, focusNode: _focus, hint: 'Or type what it is', onChanged: (_) => unawaited(_search())),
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
            else
              for (final o in options)
                _OptionTile(option: o, onTap: () => unawaited(_open(o.food.named(o.guess.label.name)))),
          ],
        ),
      ),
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

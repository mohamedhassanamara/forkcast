import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/features/log/log_screen.dart' show FoodHitTile;
import 'package:material_ui/material_ui.dart';

/// Choose one food: for an ingredient, or to replace an estimate.
Future<FoodHit?> pickFood(BuildContext context, {String query = '', String hint = 'Search foods', bool recipes = false, int? excludeRecipe}) =>
    showFcSheet<FoodHit>(context, builder: (_) => _FoodPicker(query: query, hint: hint, recipes: recipes, excludeRecipe: excludeRecipe));

class _FoodPicker extends ConsumerStatefulWidget {
  const _FoodPicker({required this.query, required this.hint, required this.recipes, required this.excludeRecipe});
  final String query;
  final String hint;
  final bool recipes;
  final int? excludeRecipe;
  @override
  ConsumerState<_FoodPicker> createState() => _FoodPickerState();
}

class _FoodPickerState extends ConsumerState<_FoodPicker> {
  late final _q = TextEditingController(text: widget.query);
  List<FoodHit>? _hits;
  int _turn = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_search());
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final turn = ++_turn;
    final hits = await ref.read(foodRepoProvider).search(_q.text, now: ref.read(clockProvider)());
    if (mounted && turn == _turn) setState(() => _hits = [for (final h in hits) if (!h.isRecipe || (widget.recipes && h.id != widget.excludeRecipe)) h]);
  }

  @override
  Widget build(BuildContext context) {
    final hits = _hits;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final h = MediaQuery.sizeOf(context).height;
    return Padding(
      padding: Insets.only(b: inset),
      child: SizedBox(
        height: math.min(h * .8, h - inset - Space.x20 - Space.x8),
        child: Column(children: [
          Padding(
            padding: Insets.fromLTRB(Space.screen, 0, Space.screen, Space.x2),
            child: FcSearchField(fieldKey: const Key('pick-food'), controller: _q, autofocus: true, hint: widget.hint, onChanged: (_) => unawaited(_search())),
          ),
          Expanded(
            child: hits == null
                ? const SizedBox.shrink()
                : hits.isEmpty
                    ? const EmptyState(art: EmptyArt.search, title: 'No match', message: 'Try fewer letters.', compact: true)
                    : ListView.builder(padding: Insets.h(Space.screen), itemCount: hits.length, itemBuilder: (_, i) => FoodHitTile(hit: hits[i], onTap: () => Navigator.pop(context, hits[i]))),
          ),
        ]),
      ),
    );
  }
}

import 'dart:async';

import 'package:forkcast/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// The food's icon in its form. Tap to pick another one.
class FoodIconButton extends StatelessWidget {
  const FoodIconButton({required this.name, required this.picked, required this.onChanged, super.key});
  final String name;

  /// Null while the icon follows [name].
  final FoodArt? picked;
  final ValueChanged<FoodArt?> onChanged;

  Future<void> _pick(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final r = await showFcSheet<({FoodArt? art})>(context, builder: (_) => _IconSheet(guess: FoodArt.of(name), picked: picked));
    if (r != null) onChanged(r.art);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final art = picked ?? FoodArt.of(name);
    return Pressable(
      key: const Key('food-icon'),
      semanticLabel: 'Icon: ${art.label}. Change',
      onTap: () => unawaited(_pick(context)),
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          width: Space.x14 + Space.x2,
          height: Space.x14 + Space.x2,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.chipR, boxShadow: Elevation.soft(c.shadow)),
          child: AnimatedSwitcher(duration: Motion.reduced(context) ? Duration.zero : Motion.base, child: FoodGlyph(art, key: ValueKey(art), size: Space.x12)),
        ),
        Positioned(
          right: -Space.x1,
          bottom: -Space.x1,
          child: Container(
            padding: Insets.all(Space.x1),
            decoration: BoxDecoration(color: c.surface1, shape: BoxShape.circle, border: Border.all(color: c.border)),
            child: Icon(FcIcons.edit, size: Space.x3, color: c.textSecondary),
          ),
        ),
      ]),
    );
  }
}

class _IconSheet extends StatelessWidget {
  const _IconSheet({required this.guess, required this.picked});
  final FoodArt guess;
  final FoodArt? picked;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    Widget option({required Key key, required bool selected, required String label, required FoodArt? value, required Widget child}) => Semantics(
          button: true,
          selected: selected,
          child: Pressable(
            key: key,
            semanticLabel: label,
            onTap: () => Navigator.pop(context, (art: value)),
            child: Container(
              padding: Insets.all(Space.x2),
              decoration: BoxDecoration(
                color: selected ? c.surface2 : null,
                borderRadius: Radii.chipR,
                border: Border.all(color: selected ? c.accent : c.border, width: selected ? 2 : Elevation.hairline),
              ),
              child: child,
            ),
          ),
        );
    return SheetScaffold(
      title: 'Choose an icon',
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        option(
          key: const Key('icon-auto'),
          selected: picked == null,
          label: 'Automatic, from the name: ${guess.label}',
          value: null,
          child: Row(children: [
            FoodGlyph(guess, size: Space.x12),
            Gap.h12,
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Automatic', style: FcType.headline.tint(c.textPrimary)),
                Text('Follows the food’s name', style: FcType.footnote.tint(c.textSecondary)),
              ]),
            ),
          ]),
        ),
        Gap.v16,
        LayoutBuilder(builder: (context, box) {
          // Fewer, wider columns when the text is large.
          final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
          final columns = (box.maxWidth / (Space.x20 * scale)).floor().clamp(2, 8);
          final width = ((box.maxWidth - Space.x2 * (columns - 1)) / columns).floorToDouble();
          return Wrap(spacing: Space.x2, runSpacing: Space.x2, children: [
            for (final a in FoodArt.values)
              SizedBox(
                width: width,
                child: option(
                  key: Key('icon-${a.name}'),
                  selected: picked == a,
                  label: a.label,
                  value: a,
                  child: Column(children: [
                    FoodGlyph(a, size: Space.x12),
                    Gap.v4,
                    Text(a.label, style: FcType.footnote.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ]),
                ),
              ),
          ]);
        }),
      ]),
    );
  }
}

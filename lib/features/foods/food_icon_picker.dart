import 'dart:async';

import 'package:forkcast/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// The food's icon in its form. Tap to pick another one.
class FoodIconButton extends StatelessWidget {
  const FoodIconButton({required this.name, required this.picked, required this.onChanged, super.key});
  final String name;

  /// Null while the icon follows [name].
  final FoodLook? picked;
  final ValueChanged<FoodLook?> onChanged;

  void _pick(BuildContext context) {
    FocusScope.of(context).unfocus();
    unawaited(showFcSheet<void>(context, builder: (_) => _IconSheet(name: name, picked: picked, onChanged: onChanged)));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final art = picked ?? FoodLook.of(name);
    return Pressable(
      key: const Key('food-icon'),
      semanticLabel: 'Icon: ${art.label}. Change',
      onTap: () => _pick(context),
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

/// Every choice applies at once. Icons with one colour close the sheet; the
/// others stay to be coloured.
class _IconSheet extends StatefulWidget {
  const _IconSheet({required this.name, required this.picked, required this.onChanged});
  final String name;
  final FoodLook? picked;
  final ValueChanged<FoodLook?> onChanged;
  @override
  State<_IconSheet> createState() => _IconSheetState();
}

class _IconSheetState extends State<_IconSheet> {
  late FoodLook? _picked = widget.picked;

  void _choose(FoodLook? look, {bool stay = false}) {
    widget.onChanged(look);
    if (!stay && (look == null || look.art.tints.isEmpty)) return Navigator.pop(context);
    setState(() => _picked = look);
  }

  Widget _colours(FoodLook look) {
    final c = context.fc;
    final art = look.art;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        FoodGlyph(look, size: Space.x14),
        Gap.h12,
        Expanded(
          child: SizedBox(
            height: Space.touch,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final t in [null, ...art.tints])
                Semantics(
                  button: true,
                  selected: look.tint == t,
                  child: Pressable(
                    key: Key('tint-${t?.name ?? 'own'}'),
                    semanticLabel: t?.label ?? art.ownTint?.label ?? 'Mixed',
                    onTap: () => _choose(art.tinted(t), stay: true),
                    child: Container(
                      width: Space.touch,
                      height: Space.touch,
                      padding: Insets.all(Space.x1),
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: look.tint == t ? c.accent : Colors.transparent, width: 2)),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: c.border),
                          color: (t ?? art.ownTint)?.base,
                          gradient: t == null && art.ownTint == null ? const SweepGradient(colors: [FoodInk.pink, FoodInk.cream, FoodInk.cocoa, FoodInk.pink]) : null,
                        ),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ]),
      Gap.v12,
      FcButton(key: const Key('icon-done'), label: 'Done', onPressed: () => Navigator.pop(context)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final guess = FoodLook.of(widget.name);
    final shown = _picked ?? guess;
    Widget option({required Key key, required bool selected, required String label, required FoodLook? value, required Widget child}) => Semantics(
          button: true,
          selected: selected,
          child: Pressable(
            key: key,
            semanticLabel: label,
            onTap: () => _choose(value),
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
    // Each icon in the colour it would get: the picked one, or the name's.
    FoodLook look(FoodArt a) => _picked?.art == a ? _picked! : a.tinted(FoodTint.guess(widget.name, a));
    return SheetScaffold(
      title: 'Choose an icon',
      footer: shown.art.tints.isEmpty ? null : _colours(shown),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        option(
          key: const Key('icon-auto'),
          selected: _picked == null,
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
        LayoutBuilder(builder: (context, box) {
          // Fewer, wider columns when the text is large.
          final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
          final columns = (box.maxWidth / (Space.x20 * scale)).floor().clamp(2, 8);
          final width = ((box.maxWidth - Space.x2 * (columns - 1)) / columns).floorToDouble();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final (title, icons) in FoodArt.sections) ...[
              Gap.v16,
              Semantics(header: true, child: Text(title, style: FcType.headline.tint(c.textPrimary))),
              Gap.v8,
              Wrap(spacing: Space.x2, runSpacing: Space.x2, children: [
                for (final a in icons)
                  SizedBox(
                    width: width,
                    child: option(
                      key: Key('icon-${a.name}'),
                      selected: _picked?.art == a,
                      label: a.label,
                      value: look(a),
                      child: Column(children: [
                        FoodGlyph(look(a), size: Space.x12),
                        Gap.v4,
                        FittedBox(fit: BoxFit.scaleDown, child: Text(a.label, style: FcType.footnote.tint(c.textSecondary), maxLines: 1)),
                      ]),
                    ),
                  ),
              ]),
            ],
          ]);
        }),
      ]),
    );
  }
}

import 'package:forkcast/core/design/art/fig.dart';
import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/components/buttons.dart';
import 'package:forkcast/core/design/components/empty_state.dart';
import 'package:forkcast/core/design/icons.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:forkcast/core/design/typography.dart';
import 'package:material_ui/material_ui.dart';

/// Guided-tour pieces: the dimmed scrim with a cutout, the step card, and the
/// "tour mode" banner.
abstract final class TourMetrics {
  /// How much of the scrim token the dim uses: enough to focus, light enough
  /// that the screen behind stays recognisable.
  static const scrimStrength = 0.66;

  /// The tallest spotlight, as a share of the screen.
  static const maxHoleFraction = 0.42;

  /// Space between the highlighted widget and the cutout's edge.
  static const double holePadding = Space.x2;
  static const double holeRadius = Radii.card;

  /// Widest the step card gets (it is narrower on small phones).
  static const double cardMaxWidth = Space.x10 * 10;

  /// Gap between the cutout and the card.
  static const double cardGap = Space.x3;
}

/// Full-screen dim with a rounded cutout around [hole].
///
/// Absorbs every tap outside the cutout. Taps inside it reach the app when
/// [passThrough] is true (the user must operate the highlighted control).
class SpotlightScrim extends LeafRenderObjectWidget {
  const SpotlightScrim({required this.hole, required this.passThrough, super.key, this.visibility = 1});

  /// In the scrim's own coordinates; null dims everything.
  final Rect? hole;
  final bool passThrough;

  /// 0–1: fades the dim (and the ring) in and out.
  final double visibility;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderSpotlight(hole, passThrough, visibility, context.fc);

  @override
  void updateRenderObject(BuildContext context, RenderSpotlight renderObject) => renderObject
    ..hole = hole
    ..passThrough = passThrough
    ..visibility = visibility
    ..colors = context.fc;
}

class RenderSpotlight extends RenderBox {
  RenderSpotlight(this._hole, this.passThrough, this._visibility, this._colors);

  Rect? _hole;
  Rect? get hole => _hole;
  set hole(Rect? v) {
    if (v == _hole) return;
    _hole = v;
    markNeedsPaint();
  }

  bool passThrough;

  double _visibility;
  double get visibility => _visibility;
  set visibility(double v) {
    if (v == _visibility) return;
    _visibility = v;
    markNeedsPaint();
  }

  ForkcastColors _colors;
  ForkcastColors get colors => _colors;
  set colors(ForkcastColors v) {
    if (v == _colors) return;
    _colors = v;
    markNeedsPaint();
  }

  RRect? get _rrect {
    final h = _hole;
    if (h == null) return null;
    return RRect.fromRectAndRadius(h.inflate(TourMetrics.holePadding), const Radius.circular(TourMetrics.holeRadius));
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool hitTestSelf(Offset position) {
    final r = _rrect;
    if (passThrough && r != null && r.contains(position)) return false;
    return true;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_visibility <= 0) return;
    final canvas = context.canvas;
    final all = offset & size;
    final r = _rrect?.shift(offset);
    final dim = Paint()..color = _colors.scrim.withValues(alpha: _colors.scrim.a * TourMetrics.scrimStrength * _visibility);
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(all);
    if (r != null) path.addRRect(r);
    canvas.drawPath(path, dim);
    if (r != null) {
      canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _colors.accent.withValues(alpha: _visibility),
      );
    }
  }
}

/// Progress as dots plus "4 / 12".
class TourProgress extends StatelessWidget {
  const TourProgress({required this.index, required this.total, required this.label, required this.semanticLabel, super.key});
  final int index;
  final int total;
  final String label;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    // Long tours: dots for a window around the current step, so the row stays short.
    const window = 6;
    final start = (index - window ~/ 2).clamp(0, (total - window).clamp(0, total));
    final end = (start + window).clamp(0, total);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = start; i < end; i++)
          AnimatedContainer(
            duration: Motion.fast,
            margin: Insets.only(r: Space.x1),
            width: i == index ? Space.x3 : Space.x1 + 2,
            height: Space.x1 + 2,
            decoration: BoxDecoration(color: i == index ? c.accent : (i < index ? c.textTertiary : c.border), borderRadius: Radii.pillR),
          ),
        Gap.h4,
        Text(label, style: FcType.caption.tabular.tint(c.textSecondary)),
      ]),
    );
  }
}

/// The step card: progress, title, body, and Back / Next / Skip.
class TourCard extends StatelessWidget {
  const TourCard({
    required this.title,
    required this.body,
    required this.progress,
    required this.skipLabel,
    required this.onSkip,
    super.key,
    this.art,
    this.hint,
    this.backLabel,
    this.onBack,
    this.primaryLabel,
    this.primaryIcon,
    this.onPrimary,
  });

  final String title;
  final String body;
  final Widget progress;
  final EmptyArt? art;

  /// Shown when the user moves the step on themselves ("Do it on screen…").
  final String? hint;
  final String skipLabel;
  final VoidCallback onSkip;
  final String? backLabel;
  final VoidCallback? onBack;
  final String? primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface1,
        borderRadius: Radii.cardR,
        border: Border.all(color: c.border),
        boxShadow: Elevation.soft(c.shadow),
      ),
      child: Padding(
        padding: Insets.fromLTRB(Space.x4, Space.x2, Space.x2, Space.x3),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: progress),
            FcButton.tertiary(label: skipLabel, onPressed: onSkip),
          ]),
          Padding(
            padding: Insets.only(r: Space.x2),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (art != null) ...[
                Gap.v4,
                ExcludeSemantics(child: art == EmptyArt.fig ? const FigView(mood: FigMood.curious, size: Space.x10 * 2) : SizedBox.square(dimension: Space.x10 + Space.x8, child: CustomPaint(painter: EmptyArtPainter(art!, c)))),
                Gap.v8,
              ],
              Semantics(header: true, child: Text(title, style: FcType.title2.tint(c.textPrimary))),
              Gap.v4,
              Text(body, style: FcType.callout.tint(c.textSecondary)),
              if (hint != null) ...[
                Gap.v8,
                Row(children: [
                  Icon(FcIcons.sparkle, size: Sizes.iconSmall, color: c.accent),
                  Gap.h8,
                  Expanded(child: Text(hint!, style: FcType.footnote.semibold.tint(c.accent))),
                ]),
              ],
            ]),
          ),
          if (onBack != null || onPrimary != null) ...[
            Gap.v12,
            Padding(
              padding: Insets.only(r: Space.x2),
              child: Row(
                children: [
                  if (onBack != null) FcButton.tertiary(label: backLabel ?? '', icon: FcIcons.back, onPressed: onBack),
                  if (onPrimary != null)
                    Expanded(
                      // Hug the label at the right (buttons fill their width by
                      // default); still shrinks and ellipsises at large text sizes.
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: IntrinsicWidth(child: FcButton(label: primaryLabel ?? '', icon: primaryIcon, size: FcButtonSize.small, expand: false, onPressed: onPrimary)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

/// Thin, persistent "tour mode" strip shown above a practice copy of the app.
class TourBanner extends StatelessWidget {
  const TourBanner({required this.label, super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Semantics(
      container: true,
      liveRegion: true,
      // The soft tint is translucent: lay it on the page colour, not on black.
      child: ColoredBox(
        color: c.bg,
        child: ColoredBox(
        color: c.soft(c.verified),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: Insets.hv(Space.screen, Space.x1 + 2),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(FcIcons.shield, size: Sizes.iconSmall, color: c.verified),
              Gap.h8,
              Flexible(child: Text(label, style: FcType.footnote.semibold.tint(c.textPrimary), textAlign: TextAlign.center)),
            ]),
          ),
        ),
        ),
      ),
    );
  }
}

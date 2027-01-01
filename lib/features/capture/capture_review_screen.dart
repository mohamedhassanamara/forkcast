import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/services/capture_service.dart';
import 'package:forkcast/domain/capture/capture_models.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/features/foods/food_picker.dart';
import 'package:forkcast/features/log/amount_editor.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/features/tour/tour_content.dart';
import 'package:forkcast/features/tour/tour_entry.dart';
import 'package:material_ui/material_ui.dart';

/// A pasted meal, set on the plate food by food. Nothing is stored until Save.
class CaptureReviewScreen extends ConsumerStatefulWidget {
  const CaptureReviewScreen({required this.batchId, required this.result, required this.items, super.key, this.tempo = false});

  /// Foods stay findable for 24 hours unless kept for good.
  final bool tempo;
  final int batchId;
  final CaptureResult result;
  final List<ReviewItem> items;

  @override
  ConsumerState<CaptureReviewScreen> createState() => _CaptureReviewScreenState();
}

class _CaptureReviewScreenState extends ConsumerState<CaptureReviewScreen> {
  /// How many foods have landed so far.
  int _served = 0;
  Timer? _serve;
  bool _saving = false;
  bool _done = false;
  ReviewItem? _open;

  List<ReviewItem> get _items => widget.items;
  static bool needsGrams(ReviewItem i) => (i.logIt || i.saveAsFood) && (i.grams ?? 0) <= 0;
  bool get _blocked => _items.any(needsGrams);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_served > 0 || _serve != null) return;
    if (Motion.reduced(context)) {
      _served = _items.length;
      return;
    }
    _serve = Timer.periodic(Motion.serve, (t) {
      if (!mounted || _served >= _items.length) return t.cancel();
      setState(() => _served++);
      Haptics.light();
      Sounds.play(Sfx.plate, volume: .7);
    });
  }

  @override
  void dispose() {
    _serve?.cancel();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final service = ref.read(captureServiceProvider);
    final logs = ref.read(logRepoProvider);
    final app = ref.read(appActionsProvider);
    final r = await service.save(widget.batchId, _items, tempo: widget.tempo);
    app.changed();
    Haptics.success();
    Sounds.play(Sfx.chime);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _done = true;
    });
    await Future<void>.delayed(Motion.of(context, Motion.base));
    if (!mounted) return;
    final toast = Toaster.of(context);
    Navigator.of(context).pop();
    toast.show(
      [if (r.logged > 0) 'Added ${plural(r.logged, 'food')}', if (r.foodsCreated > 0) 'saved ${plural(r.foodsCreated, 'new food')}', if (r.tempo > 0) 'in Tempo for 24 hours'].join(', '),
      icon: FcIcons.check,
      action: r.ids.isEmpty ? null : 'Undo',
      onAction: () => unawaited(logs.deleteAll(r.ids).then((_) => app.changed())),
    );
  }

  Future<void> _discard() async {
    await ref.read(captureServiceProvider).setBatchResult(widget.batchId, 'discarded');
    if (mounted) Navigator.pop(context);
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final served = _items.take(_served).toList();
    final on = [for (final i in served) if (i.logIt && (i.grams ?? 0) > 0) i];
    final totals = NutrientTotals.of(on.map((i) => i.nutrients));
    final logging = _items.where((i) => i.logIt).length;
    final saving = _items.where((i) => i.saveAsFood).length;
    final attention = _items.where(_Food.attention).length;
    final slots = {for (final i in _items) if (i.logIt) i.slot};
    // Foods that are not in the database yet, offered to be kept.
    final fresh = [for (final i in _items) if (i.logIt && !i.useVerified && i.per100 != null) i];
    final global = [for (final i in widget.result.issues) if (i.itemIndex == null && i.level != IssueLevel.info) i];
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_done && !_saving) unawaited(ref.read(captureServiceProvider).setBatchResult(widget.batchId, 'discarded'));
      },
      child: Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: Insets.h(Space.x2),
              child: Row(children: [
                FcIconButton(icon: FcIcons.close, label: 'Discard this meal', onPressed: () => unawaited(_discard())),
                const Spacer(),
                const TourHelpButton(TourHelpTopic.captureReview),
              ]),
            ),
            Expanded(
              child: ListView(padding: Insets.fromLTRB(Space.screen, 0, Space.screen, Space.x10), children: [
                Center(
                  child: PlateView(
                    items: [for (final i in on) PlateItem(id: identityHashCode(i), art: ref.foodIcons.of(i.name, foodId: i.useVerified ? i.match?.id : null), weight: i.nutrients[NutrientKeys.energy] ?? 0)],
                    progress: _items.isEmpty ? 0 : _served / _items.length,
                    size: math.min(Sizes.plate - Space.x10, MediaQuery.sizeOf(context).width - Space.x20),
                    semanticLabel: 'Plate with ${plural(on.length, 'food')}',
                  ),
                ),
                Gap.v12,
                Center(child: CountUp(totals.get(NutrientKeys.energy), duration: Motion.slow, style: FcType.hero.tint(c.textPrimary))),
                Text(
                  'kcal · ${totals.get(NutrientKeys.protein).round()} g protein · ${totals.get(NutrientKeys.carbs).round()} g carbs · ${totals.get(NutrientKeys.fat).round()} g fat',
                  textAlign: TextAlign.center,
                  style: FcType.subhead.tabular.tint(c.textSecondary),
                ),
                Gap.v12,
                Text(
                  attention == 0 ? 'Looks good. Save when you’re ready.' : '${plural(attention, 'food')} worth a look.',
                  textAlign: TextAlign.center,
                  style: FcType.headline.tint(attention == 0 ? c.win : c.warning),
                ),
                for (final i in global) Padding(padding: Insets.only(t: Space.x3), child: WarningChip(i.message)),
                Gap.v20,
                if (logging > 0 && slots.length == 1)
                  FcSegmented<MealSlot>(
                    values: MealSlot.values,
                    selected: slots.first,
                    label: (s) => s.label,
                    onChanged: (s) => setState(() {
                      for (final i in _items) {
                        i.slot = s;
                      }
                    }),
                  ),
                Gap.v8,
                for (final i in served)
                  RiseIn(
                    key: ObjectKey(i),
                    child: _Food(
                      item: i,
                      open: _open == i,
                      slotShown: slots.length > 1,
                      onToggle: () => setState(() => _open = _open == i ? null : i),
                      onChanged: _changed,
                      firstMatch: _items.where((x) => x.match != null).firstOrNull == i,
                    ),
                  ),
                if (fresh.isNotEmpty) ...[
                  Gap.v16,
                  TourAnchor(
                    target: TourTarget.reviewSaveFood,
                    child: MergeSemantics(
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${fresh.length == 1 ? 'Keep this food' : 'Keep these ${fresh.length} foods'}${widget.tempo ? ' for good' : ''}', style: FcType.headline.tint(c.textPrimary)),
                            Text(widget.tempo ? 'Otherwise ${fresh.length == 1 ? 'it leaves' : 'they leave'} Tempo in 24 hours. What you log stays in your diary.' : 'So you can find them by name next time.', style: FcType.footnote.tint(c.textSecondary)),
                          ]),
                        ),
                        Switch(
                          value: fresh.every((i) => i.saveAsFood),
                          onChanged: (v) => setState(() {
                            for (final i in fresh) {
                              i.saveAsFood = v;
                            }
                          }),
                        ),
                      ]),
                    ),
                  ),
                ],
              ]),
            ),
          ]),
        ),
        bottomNavigationBar: StickyActionBar(
          child: TourAnchor(
            target: TourTarget.reviewSave,
            child: FcButton(
              key: const Key('capture-save'),
              loading: _saving,
              done: _done,
              onPressed: _saving || _blocked || (logging == 0 && saving == 0) ? null : () => unawaited(_save()),
              label: _blocked
                  ? 'Add the missing weight first'
                  : logging > 0
                      ? 'Add to ${slots.length == 1 ? slots.first.label.toLowerCase() : 'my day'}'
                      : 'Save ${plural(saving, 'food')}',
            ),
          ),
        ),
      ),
    );
  }
}

/// One food of the capture. Quiet when it is fine; says what is unclear when
/// it is not; opens into an editor.
class _Food extends ConsumerWidget {
  const _Food({required this.item, required this.open, required this.onToggle, required this.onChanged, required this.slotShown, required this.firstMatch});
  final ReviewItem item;
  final bool open;
  final bool slotShown;
  final bool firstMatch;
  final VoidCallback onToggle;
  final VoidCallback onChanged;

  static List<CaptureIssue> issues(ReviewItem i) => [
        for (final x in i.source.issues)
          if (x.level != IssueLevel.info && x.code != IssueCode.lowConfidence && x.code != IssueCode.missingGrams && !(i.useVerified && x.code == IssueCode.atwaterMismatch)) x,
      ];
  static bool rough(ReviewItem i) => (i.source.confidence ?? 1) < .5;
  static bool attention(ReviewItem i) => (i.logIt || i.saveAsFood) && (_CaptureReviewScreenState.needsGrams(i) || issues(i).isNotEmpty || rough(i));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final it = item;
    final n = it.nutrients;
    final g = it.grams ?? 0;
    final active = it.logIt || it.saveAsFood;
    final missing = _CaptureReviewScreenState.needsGrams(it);
    final fix = it.correction;
    final measure = it.source.householdMeasure ?? (it.source.quantity == null ? null : '${_qty(it.source.quantity!)} ${it.source.unit ?? ''}'.trim());
    final suggest = fix?.gramsRatio != null && it.source.grams != null && (it.grams ?? 0) == it.source.grams ? (it.source.grams! * fix!.gramsRatio! / 5).round() * 5.0 : null;
    return AnimatedOpacity(
      duration: Motion.base,
      opacity: active ? 1 : .5,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Pressable(
          onTap: onToggle,
          scale: .985,
          semanticLabel: '${it.name}, ${missing ? 'weight missing' : '${Fmt.grams(g)}, ${Fmt.kcal(n[NutrientKeys.energy] ?? 0)}'}. ${open ? 'Close' : 'Edit'}',
          child: Padding(
            padding: Insets.v(Space.x2),
            child: Row(children: [
              FoodGlyph(ref.foodIcons.of(it.name, foodId: it.useVerified ? it.match?.id : null), size: Space.x12),
              Gap.h12,
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(it.name, style: FcType.headline.tint(c.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(
                    [if (missing) 'weight missing' else Fmt.grams(g), if (measure != null && measure != Fmt.grams(g)) measure, if (slotShown) it.slot.label, if (!it.logIt && it.saveAsFood) 'saved, not eaten', if (!it.logIt && !it.saveAsFood) 'left out'].join(' · '),
                    style: FcType.footnote.tabular.tint(missing ? c.warning : c.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ]),
              ),
              Gap.h8,
              CountUp(n[NutrientKeys.energy] ?? 0, duration: Motion.base, style: FcType.title2.tint(c.textPrimary)),
              Gap.h4,
              AnimatedRotation(turns: open ? .5 : 0, duration: Motion.base, child: Icon(FcIcons.down, size: Sizes.iconSmall, color: c.textTertiary)),
            ]),
          ),
        ),
        // What is unclear, in one line each.
        if (active) ...[
          if (missing && !open) _Line(icon: FcIcons.warning, color: c.warning, text: 'How much was it?', action: 'Set weight', onTap: onToggle),
          for (final (i, x) in issues(it).indexed) TourAnchor(target: TourTarget.reviewWarning, enabled: i == 0, child: _Line(icon: FcIcons.warning, color: c.warning, text: x.message, action: open ? null : 'Check', onTap: onToggle)),
          if (rough(it))
            TourAnchor(
              target: TourTarget.reviewConfidence,
              child: _Line(icon: FcIcons.ai, color: c.ai, text: 'The AI wasn’t sure about this one (${Fmt.pct(it.source.confidence!)}).', action: open ? null : 'Check', onTap: onToggle),
            ),
          if (suggest != null && suggest > 0)
            _Line(icon: FcIcons.undo, color: c.textSecondary, text: 'Last time you changed this amount.', action: 'Use ${suggest.round()} g', onTap: () {
              it.grams = suggest;
              onChanged();
            }),
          if (it.match != null)
            TourAnchor(target: TourTarget.reviewMatch, enabled: firstMatch, child: _Swap(item: it, remembered: fix?.foodId != null && fix!.foodId == it.match!.id, onChanged: onChanged)),
        ],
        AnimatedSize(
          duration: Motion.of(context, Motion.base),
          curve: Motion.emphasized,
          alignment: Alignment.topCenter,
          child: open ? _Editor(item: it, onChanged: onChanged) : const SizedBox(width: double.infinity),
        ),
      ]),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.color, required this.text, this.action, this.onTap});
  final IconData icon;
  final Color color;
  final String text;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Padding(
      padding: Insets.only(l: Space.x2),
      child: Row(children: [
        Icon(icon, size: Sizes.icon - 2, color: color),
        Gap.h12,
        Expanded(child: Padding(padding: Insets.v(Space.x2), child: Text(text, style: FcType.subhead.tint(c.textPrimary)))),
        if (action != null) FcButton.tertiary(label: action!, onPressed: onTap),
      ]),
    );
  }
}

/// Estimate or verified food: one switch, and what it changes.
class _Swap extends StatelessWidget {
  const _Swap({required this.item, required this.remembered, required this.onChanged});
  final ReviewItem item;
  final bool remembered;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final m = item.match!;
    final g = item.grams ?? item.source.grams ?? 100;
    final ai = item.source.portionFor(g);
    final ver = NutrientMath.scalePer100(m.per100, g);
    final from = item.useVerified ? ver : ai;
    final to = item.useVerified ? ai : ver;
    String delta(String key, String unit) {
      final a = from[key];
      final b = to[key];
      if (a == null || b == null || a.round() == b.round()) return '';
      return '${a.round()} → ${b.round()} $unit';
    }

    final known = [for (final k in ver.entries) if (k.value != null) k.key].length - [for (final k in ai.entries) if (k.value != null) k.key].length;
    return Padding(
      padding: Insets.only(l: Space.x2),
      child: Row(children: [
        Icon(FcIcons.verified, size: Sizes.icon - 2, color: item.useVerified ? c.verified : c.textSecondary),
        Gap.h12,
        Expanded(
          child: Padding(
            padding: Insets.v(Space.x2),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.useVerified ? (remembered ? 'Like last time: ${m.name}' : 'Using ${m.name}') : 'Verified: ${m.name}', style: FcType.subhead.tint(c.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
              if (!item.useVerified)
                Text(
                  [delta(NutrientKeys.energy, 'kcal'), delta(NutrientKeys.protein, 'g protein'), if (known > 0) '$known more nutrients known'].where((s) => s.isNotEmpty).join(' · '),
                  style: FcType.footnote.tabular.tint(c.textSecondary),
                ),
            ]),
          ),
        ),
        FcButton.tertiary(
          label: item.useVerified ? 'Undo' : 'Swap',
          onPressed: () {
            Haptics.light();
            Sounds.play(Sfx.tick);
            item.useVerified = !item.useVerified;
            onChanged();
          },
        ),
      ]),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({required this.item, required this.onChanged});
  final ReviewItem item;
  final VoidCallback onChanged;
  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late final _name = TextEditingController(text: widget.item.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final hit = await pickFood(context, query: widget.item.source.name, hint: 'Find the right food');
    if (hit == null) return;
    final d = await ref.read(foodRepoProvider).detail(hit.id);
    if (d == null || !mounted) return;
    widget.item
      ..match = (id: hit.id, name: d.food.name, per100: d.per100, score: 1)
      ..useVerified = true;
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final it = widget.item;
    final c = context.fc;
    return Container(
      margin: Insets.only(b: Space.x4),
      padding: Insets.all(Space.x4),
      decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.cardR),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'Name'),
          onChanged: (v) {
            it.name = v.trim().isEmpty ? it.source.name : v.trim();
            widget.onChanged();
          },
        ),
        Gap.v16,
        AmountEditor(
          grams: it.grams ?? 0,
          nutrients: it.nutrients,
          onChanged: (g) {
            it.grams = g <= 0 ? null : g;
            widget.onChanged();
          },
        ),
        if (it.source.assumptions != null) ...[Gap.v8, Text('The AI assumed: ${it.source.assumptions}', style: FcType.footnote.tint(c.textSecondary))],
        Gap.v12,
        FcSegmented<MealSlot>(
          values: MealSlot.values,
          selected: it.slot,
          label: (s) => s.label,
          onChanged: (s) {
            it.slot = s;
            widget.onChanged();
          },
        ),
        Gap.v8,
        Wrap(alignment: WrapAlignment.spaceBetween, children: [
          FcButton.tertiary(label: 'Choose another food', icon: FcIcons.search, onPressed: () => unawaited(_pick())),
          FcButton.tertiary(
            label: it.logIt ? 'Leave out' : 'Put back',
            icon: it.logIt ? FcIcons.close : FcIcons.add,
            onPressed: () {
              it.logIt = !it.logIt;
              widget.onChanged();
            },
          ),
        ]),
      ]),
    );
  }
}

String _qty(double q) => q == q.roundToDouble() ? q.round().toString() : q.toStringAsFixed(1);

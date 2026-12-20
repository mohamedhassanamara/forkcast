import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/services/capture_service.dart';
import 'package:forkcast/domain/capture/capture_models.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/features/tour/tour_content.dart';
import 'package:forkcast/features/tour/tour_entry.dart';
import 'package:material_ui/material_ui.dart';

/// Review parsed AI items before anything is saved.
class CaptureReviewScreen extends ConsumerStatefulWidget {
  const CaptureReviewScreen({required this.batchId, required this.result, required this.items, super.key});
  final int batchId;
  final CaptureResult result;
  final List<ReviewItem> items;

  @override
  ConsumerState<CaptureReviewScreen> createState() => _CaptureReviewScreenState();
}

class _CaptureReviewScreenState extends ConsumerState<CaptureReviewScreen> {
  bool _saving = false;
  bool _done = false;

  List<ReviewItem> get _items => widget.items;
  bool get _missingGrams => _items.any((i) => (i.logIt || i.saveAsFood) && (i.grams ?? 0) <= 0);

  NutrientTotals get _totals => NutrientTotals.of(_items.where((i) => i.logIt && (i.grams ?? 0) > 0).map((i) => i.nutrients));

  Future<void> _save() async {
    setState(() => _saving = true);
    final r = await ref.read(captureServiceProvider).save(widget.batchId, _items);
    ref.read(appActionsProvider).changed();
    if (!mounted) return;
    Haptics.success();
    setState(() {
      _saving = false;
      _done = true;
    });
    await Future<void>.delayed(Motion.of(context, Motion.slow));
    if (!mounted) return;
    final nav = Navigator.of(context);
    nav.pop();
    showToast(
      nav.context,
      [
        if (r.logged > 0) 'Logged ${r.logged} item${r.logged == 1 ? '' : 's'}',
        if (r.foodsCreated > 0) 'saved ${r.foodsCreated} food${r.foodsCreated == 1 ? '' : 's'}',
      ].join(' · '),
      icon: FcIcons.check,
    );
  }

  Future<void> _discard() async {
    await ref.read(captureServiceProvider).setBatchResult(widget.batchId, 'discarded');
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final globalIssues = widget.result.issues.where((i) => i.itemIndex == null).toList();
    final totals = _totals;
    final logging = _items.where((i) => i.logIt).length;
    final saving = _items.where((i) => i.saveAsFood).length;
    final warnCount = widget.result.allIssues.where((i) => i.level != IssueLevel.info).length;
    final n = _items.length;
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: Space.touch + Space.x3,
        leading: Padding(padding: Insets.only(l: Space.x1), child: FcIconButton(icon: FcIcons.close, label: 'Discard', onPressed: _discard)),
        title: const Text('Review capture'),
        actions: const [TourHelpButton(TourHelpTopic.captureReview), Gap.h4],
      ),
      body: ListView(
        padding: Insets.fromLTRB(Space.screen, Space.x2, Space.screen, Space.x10),
        children: [
          // Calm summary: what's about to happen.
          Text('$n item${n == 1 ? '' : 's'} · ${warnCount == 0 ? 'no warnings' : '$warnCount warning${warnCount == 1 ? '' : 's'}'}', style: FcType.subhead.tint(c.textSecondary)),
          Gap.v4,
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            CountUp(totals.get(NutrientKeys.energy), style: FcType.display.tint(c.textPrimary)),
            Gap.h8,
            Padding(padding: Insets.only(b: Space.x1 + 2), child: Text('kcal', style: FcType.body.tint(c.textSecondary))),
          ]),
          Gap.v8,
          _MacroLine(n: {for (final k in [NutrientKeys.protein, NutrientKeys.carbs, NutrientKeys.fat]) k: totals.get(k)}),
          if (globalIssues.isNotEmpty) ...[
            Gap.v16,
            for (final i in globalIssues) Padding(padding: Insets.only(b: Space.x2), child: _Issue(i)),
          ],
          Gap.v24,
          for (var idx = 0; idx < _items.length; idx++) ...[
            _Stagger(index: idx, child: _ItemCard(key: ValueKey(idx), item: _items[idx], onChanged: () => setState(() {}))),
            Gap.v12,
          ],
        ],
      ),
      bottomNavigationBar: StickyActionBar(
        child: TourAnchor(
          target: TourTarget.reviewSave,
          child: FcButton(
          key: const Key('capture-save'),
          loading: _saving,
          done: _done,
          onPressed: _saving || _missingGrams || (logging == 0 && saving == 0) ? null : _save,
          label: _missingGrams
              ? 'Enter grams for highlighted items'
              : logging > 0
                  ? 'Log $logging item${logging == 1 ? '' : 's'} · ${CountUp.format(totals.get(NutrientKeys.energy), 0)} kcal${saving > 0 ? ' · save $saving' : ''}'
                  : 'Save $saving food${saving == 1 ? '' : 's'}',
        ),
        ),
      ),
    );
  }
}

/// Fades and lifts each card in turn (fade only under Reduce Motion).
class _Stagger extends StatefulWidget {
  const _Stagger({required this.index, required this.child});
  final int index;
  final Widget child;
  @override
  State<_Stagger> createState() => _StaggerState();
}

class _StaggerState extends State<_Stagger> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.slow + Motion.stagger * (widget.index + 1));

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    final start = 1 - Motion.slow.inMilliseconds / _c.duration!.inMilliseconds;
    final a = CurvedAnimation(parent: _c, curve: Interval(start, 1, curve: Motion.emphasized));
    return AnimatedBuilder(
      animation: a,
      builder: (_, child) => Opacity(
        opacity: a.value,
        child: reduced ? child : Transform.translate(offset: Offset(0, Space.x6 * (1 - a.value)), child: child),
      ),
      child: widget.child,
    );
  }
}

class _MacroLine extends StatelessWidget {
  const _MacroLine({required this.n});
  final Map<String, double?> n;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    Widget m(String label, String key, Color color) => Padding(
          padding: Insets.only(r: Space.x4),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: Space.x2, height: Space.x2, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            Gap.h4,
            Text('$label ', style: FcType.footnote.tint(c.textSecondary)),
            Text(Fmt.nutrient(key, n[key]), style: FcType.footnote.semibold.tabular.tint(c.textPrimary)),
          ]),
        );
    return Wrap(runSpacing: Space.x1, children: [
      m('Protein', NutrientKeys.protein, c.protein),
      m('Carbs', NutrientKeys.carbs, c.carbs),
      m('Fat', NutrientKeys.fat, c.fat),
    ]);
  }
}

class _Issue extends StatelessWidget {
  const _Issue(this.issue);
  final CaptureIssue issue;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    if (issue.level != IssueLevel.info) return WarningChip(issue.message);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(FcIcons.info, size: Sizes.iconSmall, color: c.textTertiary),
      Gap.h8,
      Expanded(child: Text(issue.message, style: FcType.footnote.tint(c.textSecondary))),
    ]);
  }
}

class _ItemCard extends StatefulWidget {
  const _ItemCard({required this.item, required this.onChanged, super.key});
  final ReviewItem item;
  final VoidCallback onChanged;

  @override
  State<_ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<_ItemCard> {
  late final _name = TextEditingController(text: widget.item.name);
  late final _grams = TextEditingController(text: widget.item.grams == null ? '' : widget.item.grams!.round().toString());

  @override
  void dispose() {
    _name.dispose();
    _grams.dispose();
    super.dispose();
  }

  ReviewItem get it => widget.item;

  void _changed() {
    widget.onChanged();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final n = it.nutrients;
    final missing = (it.grams ?? 0) <= 0;
    final conf = it.source.confidence;
    final measure = [if (it.source.quantity != null) '${_qty(it.source.quantity!)} ${it.source.unit ?? ''}'.trim(), ?it.source.householdMeasure].join(' · ');
    final active = it.logIt || it.saveAsFood;
    return AnimatedOpacity(
      duration: Motion.base,
      opacity: active ? 1 : 0.55,
      child: FcCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: TextField(
                controller: _name,
                style: FcType.headline.tint(c.textPrimary),
                maxLines: null,
                decoration: InputDecoration(
                  filled: false,
                  isDense: true,
                  contentPadding: Insets.v(Space.x1),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: 'Name',
                ),
                onChanged: (v) => it.name = v.trim().isEmpty ? it.source.name : v.trim(),
              ),
            ),
            if (conf != null) ...[
              Gap.h8,
              Padding(padding: Insets.only(t: Space.x1), child: TourAnchor(target: TourTarget.reviewConfidence, enabled: conf < 0.5, child: ConfidenceBadge(conf))),
            ],
          ]),
          if (measure.isNotEmpty) Text(measure, style: FcType.footnote.tint(c.textTertiary)),
          Gap.v12,
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                  Text(CountUp.format(n[NutrientKeys.energy] ?? 0, 0), style: FcType.title2.tabular.tint(c.textPrimary)),
                  Gap.h4,
                  Text('kcal', style: FcType.footnote.tint(c.textSecondary)),
                ]),
                Text(
                  'P ${(n[NutrientKeys.protein] ?? 0).round()} · C ${(n[NutrientKeys.carbs] ?? 0).round()} · F ${(n[NutrientKeys.fat] ?? 0).round()} g',
                  style: FcType.footnote.tabular.tint(c.textSecondary),
                ),
              ]),
            ),
            SizedBox(
              width: Space.x10 * 2 + Space.x5,
              child: TextField(
                controller: _grams,
                textAlign: TextAlign.end,
                style: FcType.headline.tabular.tint(c.textPrimary),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: '— g',
                  suffixText: 'g',
                  enabledBorder: missing ? OutlineInputBorder(borderRadius: Radii.chipR, borderSide: BorderSide(color: c.loss, width: 1.5)) : null,
                ),
                onChanged: (v) {
                  it.grams = double.tryParse(v.replaceAll(',', '.'));
                  _changed();
                },
              ),
            ),
          ]),
          if (it.source.assumptions != null) ...[
            Gap.v8,
            Text('Assumed: ${it.source.assumptions}', style: FcType.footnote.tint(c.textTertiary)),
          ],
          if (it.source.issues.isNotEmpty) ...[
            Gap.v12,
            for (final i in it.source.issues)
              Padding(
                padding: Insets.only(b: Space.x2),
                child: TourAnchor(target: TourTarget.reviewWarning, enabled: i.code == IssueCode.atwaterMismatch, child: _Issue(i)),
              ),
          ],
          if (it.match != null) ...[Gap.v12, TourAnchor(target: TourTarget.reviewMatch, child: _MatchDiff(item: it, onChanged: _changed))],
          Gap.v12,
          Divider(height: Elevation.hairline, color: c.border),
          Gap.v4,
          // IntrinsicWidth: FcChoiceChip centres its label and would otherwise fill the Wrap's width.
          Wrap(spacing: Space.x2, runSpacing: Space.x2, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Padding(padding: Insets.only(r: Space.x4), child: _SlotMenu(slot: it.slot, onChanged: (s) => setState(() => it.slot = s))),
            IntrinsicWidth(
              child: FcChoiceChip(label: 'Log', icon: it.logIt ? FcIcons.check : null, selected: it.logIt, onTap: () {
                it.logIt = !it.logIt;
                _changed();
              }),
            ),
            TourAnchor(
              target: TourTarget.reviewSaveFood,
              child: IntrinsicWidth(
              child: FcChoiceChip(label: 'Save as food', icon: it.saveAsFood ? FcIcons.check : null, selected: it.saveAsFood, onTap: () {
                it.saveAsFood = !it.saveAsFood;
                _changed();
              }),
            ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _SlotMenu extends StatelessWidget {
  const _SlotMenu({required this.slot, required this.onChanged});
  final MealSlot slot;
  final ValueChanged<MealSlot> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return PopupMenuButton<MealSlot>(
      tooltip: 'Meal',
      initialValue: slot,
      onSelected: onChanged,
      itemBuilder: (_) => [for (final s in MealSlot.values) PopupMenuItem(value: s, child: Text(s.label))],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Space.touch),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(slot.label, style: FcType.subhead.semibold.tint(c.textPrimary)),
          Gap.h4,
          Icon(FcIcons.down, size: Sizes.iconSmall, color: c.textSecondary),
        ]),
      ),
    );
  }
}

/// AI values vs the matched verified food, side by side.
class _MatchDiff extends StatelessWidget {
  const _MatchDiff({required this.item, required this.onChanged});
  final ReviewItem item;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final m = item.match!;
    final g = item.grams ?? item.source.grams ?? 100;
    final ai = item.source.portionFor(g);
    final ver = NutrientMath.scalePer100(m.per100, g);
    const keys = [NutrientKeys.energy, NutrientKeys.protein, NutrientKeys.carbs, NutrientKeys.fat, NutrientKeys.fiber];
    Widget column(String title, IconData icon, Color hue, NutrientMap values, bool selected) => Expanded(
          child: AnimatedContainer(
            duration: Motion.base,
            padding: Insets.all(Space.x3),
            decoration: BoxDecoration(
              color: selected ? c.surface2 : Colors.transparent,
              borderRadius: Radii.chipR,
              border: Border.all(color: selected ? hue.withValues(alpha: 0.6) : Colors.transparent),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(icon, size: Sizes.iconSmall - 2, color: hue),
                Gap.h4,
                Flexible(child: Text(title, style: FcType.footnote.semibold.tint(selected ? c.textPrimary : c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ]),
              Gap.v8,
              for (final k in keys)
                Padding(
                  padding: Insets.v(2),
                  child: Row(children: [
                    Expanded(child: Text(NutrientCatalog.byKey[k]!.shortName, style: FcType.caption.tint(c.textTertiary), maxLines: 1)),
                    Text(k == NutrientKeys.energy ? CountUp.format(values[k] ?? 0, 0) : Fmt.nutrient(k, values[k]), style: FcType.footnote.tabular.copyWith(fontWeight: selected ? FontWeight.w600 : FontWeight.w400).tint(selected ? c.textPrimary : c.textSecondary)),
                  ]),
                ),
            ]),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Divider(height: Elevation.hairline, color: c.border),
        Gap.v8,
        Padding(
          padding: Insets.only(b: Space.x1),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Use verified values?', style: FcType.subhead.semibold.tint(c.textPrimary)),
                Text(m.name, style: FcType.footnote.tint(c.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
              ]),
            ),
            Switch.adaptive(
              value: item.useVerified,
              onChanged: (v) {
                Haptics.tap();
                item.useVerified = v;
                onChanged();
              },
            ),
          ]),
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          column('AI estimate', FcIcons.ai, c.ai, ai, !item.useVerified),
          Gap.h8,
          column('Verified', FcIcons.verified, c.verified, ver, item.useVerified),
        ]),
      ]);
  }
}

String _qty(double q) => q == q.roundToDouble() ? q.round().toString() : q.toStringAsFixed(1);

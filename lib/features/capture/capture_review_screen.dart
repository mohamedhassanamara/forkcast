import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/data/services/capture_service.dart';
import 'package:forkcast/domain/capture/capture_models.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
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

  List<ReviewItem> get _items => widget.items;
  bool get _missingGrams => _items.any((i) => (i.logIt || i.saveAsFood) && (i.grams ?? 0) <= 0);

  NutrientTotals get _totals => NutrientTotals.of(_items.where((i) => i.logIt && (i.grams ?? 0) > 0).map((i) => i.nutrients));

  Future<void> _save() async {
    setState(() => _saving = true);
    final r = await ref.read(captureServiceProvider).save(widget.batchId, _items);
    ref.read(appActionsProvider).changed();
    if (!mounted) return;
    unawaited(HapticFeedback.mediumImpact());
    Navigator.pop(context);
    showSnack(context, [
      if (r.logged > 0) 'Logged ${r.logged} item${r.logged == 1 ? '' : 's'}',
      if (r.foodsCreated > 0) 'saved ${r.foodsCreated} food${r.foodsCreated == 1 ? '' : 's'}',
    ].join(' · '));
  }

  Future<void> _discard() async {
    await ref.read(captureServiceProvider).setBatchResult(widget.batchId, 'discarded');
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final globalIssues = widget.result.issues.where((i) => i.itemIndex == null).toList();
    final totals = _totals;
    final logging = _items.where((i) => i.logIt).length;
    final saving = _items.where((i) => i.saveAsFood).length;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close), tooltip: 'Discard', onPressed: _discard),
        title: Text('Review ${_items.length} item${_items.length == 1 ? '' : 's'}'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 140),
        children: [
          for (final i in globalIssues) _IssueRow(i),
          for (var idx = 0; idx < _items.length; idx++) ...[
            _ItemCard(key: ValueKey(idx), item: _items[idx], onChanged: () => setState(() {})),
            const SizedBox(height: 12),
          ],
        ],
      ),
      bottomSheet: Material(
        color: t.colorScheme.surfaceContainerLow,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                Expanded(child: StatTile(label: 'Logging', value: Fmt.kcal(totals.get(NutrientKeys.energy)))),
                _MacroMini('P', totals.get(NutrientKeys.protein), FcColors.protein),
                _MacroMini('C', totals.get(NutrientKeys.carbs), FcColors.carbs),
                _MacroMini('F', totals.get(NutrientKeys.fat), FcColors.fat),
              ]),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('capture-save'),
                  onPressed: _saving || _missingGrams || (logging == 0 && saving == 0) ? null : _save,
                  child: Text(_missingGrams
                      ? 'Enter grams for highlighted items'
                      : logging > 0
                          ? 'Log $logging item${logging == 1 ? '' : 's'}${saving > 0 ? ' · save $saving' : ''}'
                          : 'Save $saving food${saving == 1 ? '' : 's'}'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _MacroMini extends StatelessWidget {
  const _MacroMini(this.label, this.g, this.color);
  final String label;
  final double g;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 14),
        child: Column(children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w800)),
          Text('${g.round()} g'),
        ]),
      );
}

class _IssueRow extends StatelessWidget {
  const _IssueRow(this.issue);
  final CaptureIssue issue;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final (icon, color) = switch (issue.level) {
      IssueLevel.error => (Icons.error_outline, t.colorScheme.error),
      IssueLevel.warning => (Icons.warning_amber, FcColors.gold),
      IssueLevel.info => (Icons.info_outline, t.colorScheme.onSurfaceVariant),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(issue.message, style: t.textTheme.bodySmall?.copyWith(color: color))),
      ]),
    );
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

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final n = it.nutrients;
    final missing = (it.grams ?? 0) <= 0;
    final conf = it.source.confidence;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Name', isDense: true),
                onChanged: (v) => it.name = v.trim().isEmpty ? it.source.name : v.trim(),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 96,
              child: TextField(
                controller: _grams,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Grams',
                  isDense: true,
                  suffixText: 'g',
                  enabledBorder: missing ? OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: t.colorScheme.error, width: 2)) : null,
                ),
                onChanged: (v) {
                  it.grams = double.tryParse(v.replaceAll(',', '.'));
                  widget.onChanged();
                  setState(() {});
                },
              ),
            ),
          ]),
          if (it.source.householdMeasure != null || it.source.quantity != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                [if (it.source.quantity != null) '${_qty(it.source.quantity!)} ${it.source.unit ?? ''}'.trim(), ?it.source.householdMeasure].join(' · '),
                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
              ),
            ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 6, children: [
            Pill(Fmt.kcal(n[NutrientKeys.energy] ?? 0), icon: Icons.local_fire_department),
            Pill('P ${(n[NutrientKeys.protein] ?? 0).round()} g', color: FcColors.protein),
            Pill('C ${(n[NutrientKeys.carbs] ?? 0).round()} g', color: FcColors.carbs),
            Pill('F ${(n[NutrientKeys.fat] ?? 0).round()} g', color: FcColors.fat),
            if (conf != null) Pill('${(conf * 100).round()}% sure', color: conf < 0.5 ? t.colorScheme.error : t.colorScheme.secondary, icon: Icons.psychology_alt),
          ]),
          if (it.source.assumptions != null) ...[
            const SizedBox(height: 8),
            Text('Assumed: ${it.source.assumptions}', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ],
          if (it.source.issues.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final i in it.source.issues) _IssueRow(i),
          ],
          if (it.match != null) _MatchDiff(item: it, onChanged: () {
            widget.onChanged();
            setState(() {});
          }),
          const Divider(height: 20),
          Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            DropdownButton<MealSlot>(
              value: it.slot,
              underline: const SizedBox.shrink(),
              items: [for (final s in MealSlot.values) DropdownMenuItem(value: s, child: Text(s.label))],
              onChanged: (s) => setState(() => it.slot = s ?? it.slot),
            ),
            _Toggle(label: 'Log', value: it.logIt, onChanged: (v) {
              it.logIt = v;
              widget.onChanged();
              setState(() {});
            }),
            _Toggle(label: 'Save as food', value: it.saveAsFood, onChanged: (v) {
              it.saveAsFood = v;
              widget.onChanged();
              setState(() {});
            }),
          ]),
        ]),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.label, required this.value, required this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => FilterChip(label: Text(label), selected: value, onSelected: onChanged);
}

/// AI values vs the matched verified food.
class _MatchDiff extends StatelessWidget {
  const _MatchDiff({required this.item, required this.onChanged});
  final ReviewItem item;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final m = item.match!;
    final g = item.grams ?? item.source.grams ?? 100;
    final ai = item.source.portionFor(g);
    final ver = NutrientMath.scalePer100(m.per100, g);
    const keys = [NutrientKeys.energy, NutrientKeys.protein, NutrientKeys.carbs, NutrientKeys.fat, NutrientKeys.fiber];
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: t.colorScheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.verified, size: 18, color: FcColors.win),
          const SizedBox(width: 6),
          Expanded(child: Text('Verified match: ${m.name}', style: t.textTheme.labelLarge)),
          Switch(value: item.useVerified, onChanged: (v) {
            item.useVerified = v;
            onChanged();
          }),
        ]),
        Table(
          columnWidths: const {0: FlexColumnWidth(1.4)},
          children: [
            TableRow(children: [
              const SizedBox.shrink(),
              Text('AI', style: t.textTheme.labelSmall),
              Text('Verified', style: t.textTheme.labelSmall),
            ]),
            for (final k in keys)
              TableRow(children: [
                Text(NutrientCatalog.byKey[k]!.shortName, style: t.textTheme.bodySmall),
                Text(Fmt.nutrient(k, ai[k]), style: t.textTheme.bodySmall?.copyWith(fontWeight: item.useVerified ? null : FontWeight.w700)),
                Text(Fmt.nutrient(k, ver[k]), style: t.textTheme.bodySmall?.copyWith(fontWeight: item.useVerified ? FontWeight.w700 : null)),
              ]),
          ],
        ),
      ]),
    );
  }
}

String _qty(double q) => q == q.roundToDouble() ? q.round().toString() : q.toStringAsFixed(1);

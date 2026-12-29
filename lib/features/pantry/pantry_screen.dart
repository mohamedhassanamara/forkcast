import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/supplement_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/gap_fixer.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/domain/nutrients/nutrient_math.dart';
import 'package:forkcast/domain/nutrients/nutrient_targets.dart';
import 'package:forkcast/features/log/log_actions.dart';
import 'package:forkcast/features/pantry/supplements.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

/// One jar's state today.
enum JarState { low, filling, covered, unknown }

class JarView {
  const JarView(this.nutrient, this.value, this.target, this.known, this.tier, this.color);
  final Nutrient nutrient;
  final double value;
  final double target;

  /// Share of today's foods that reported it; 1 when a supplement gave some,
  /// so a jar just filled never reads as unknown.
  final double known;
  final int tier;
  final Color color;

  double get ratio => target <= 0 ? 0 : value / target;
  JarState get state => ratio >= 1
      ? JarState.covered
      : known < NutrientJar.unknownBelow
          ? JarState.unknown
          : ratio < .5
              ? JarState.low
              : JarState.filling;

  static List<JarView> all(Dashboard d, ForkcastColors c) {
    final list = NutrientCatalog.codex.where((n) => (d.nutrientTargets[n.key]?.value ?? 0) > 0).toList();
    final minerals = [for (final n in list) if (n.category == NutrientCategory.mineral) n];
    final vitamins = [for (final n in list) if (n.category == NutrientCategory.vitamin) n];
    Color hue(Nutrient n) {
      final m = minerals.indexOf(n);
      if (m >= 0) return c.mineral(m, minerals.length);
      final v = vitamins.indexOf(n);
      return v >= 0 ? c.vitamin(v, vitamins.length) : c.fiber;
    }

    final t = d.summary.totals;
    return [for (final n in list) JarView(n, t.get(n.key), d.nutrientTargets[n.key]!.value, t.fromSupplements(n.key) ? 1 : t.completeness(n.key), d.game.codexTier(n.key).index, hue(n))]
      ..sort((a, b) => a.ratio.compareTo(b.ratio));
  }
}

/// Logs a suggested food in one tap, with undo.
Future<void> addSuggestion(BuildContext context, WidgetRef ref, GapSuggestion s, DateTime day) async {
  final actions = LogActions(ref, context);
  final slot = MealSlot.fromTime(ref.read(clockProvider)());
  final per100 = await ref.read(foodRepoProvider).per100(s.foodId);
  await actions.add([
    LogDraft(name: s.name, slot: slot, eatenAt: actions.timeFor(day, slot), day: day, grams: s.grams, nutrients: NutrientMath.scalePer100(per100, s.grams), foodId: s.foodId),
  ], message: 'Added ${s.grams.round()} g ${s.name.split(',').first.toLowerCase()}');
}

/// Today: the emptiest jars, one tap from the whole pantry.
class JarShelfPreview extends ConsumerWidget {
  const JarShelfPreview({required this.dash, super.key});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final jars = JarView.all(dash, c);
    final empty = dash.summary.entries.isEmpty;
    final low = [for (final j in jars) if (j.state != JarState.unknown && j.state != JarState.covered) j].take(4).toList();
    final covered = jars.where((j) => j.state == JarState.covered).length;
    final show = low.isEmpty ? jars.take(4).toList() : low;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Pressable(
        onTap: () => ref.read(tabProvider.notifier).go(AppTab.pantry),
        semanticLabel: 'Open the pantry. $covered of ${jars.length} jars full today',
        child: SizedBox(
          height: Space.touch,
          child: Row(children: [
            Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(empty ? 'Your pantry' : covered == jars.length ? 'Every jar is full' : 'Emptiest jars', style: FcType.title2.tint(c.textPrimary), maxLines: 1))),
            Text(empty ? 'Open' : '$covered of ${jars.length} full', style: FcType.subhead.tint(c.textSecondary)),
            Gap.h4,
            Icon(FcIcons.chevron, size: Sizes.iconSmall, color: c.textTertiary),
          ]),
        ),
      ),
      Gap.v8,
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final (i, j) in show.indexed)
          Expanded(child: TourAnchor(target: TourTarget.todayMicroChip, enabled: i == 0, child: JarTile(jar: j, onTap: () => unawaited(showJarSheet(context, j.nutrient.key))))),
      ]),
      if (!dash.dayClosed && dash.gaps.isNotEmpty) ...[Gap.v12, _Fillers(dash: dash)],
    ]);
  }
}

/// Foods that fill the two emptiest jars, logged with one tap at any hour.
class _Fillers extends ConsumerWidget {
  const _Fillers({required this.dash});
  final Dashboard dash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seen = <int>{};
    final picks = [
      for (final g in dash.gaps.take(2))
        for (final s in g.suggestions.take(3))
          if (seen.add(s.foodId)) s,
    ];
    return SizedBox(
      height: Space.touch * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.8),
      child: ListView(scrollDirection: Axis.horizontal, clipBehavior: Clip.none, children: [
        for (final s in picks)
          Padding(
            padding: Insets.only(r: Space.x2),
            child: FcChoiceChip(
              label: 'Add ${s.grams.round()} g ${s.name.split(',').first.toLowerCase()}',
              icon: FcIcons.add,
              selected: false,
              onTap: () => unawaited(addSuggestion(context, ref, s, dash.today)),
            ),
          ),
      ]),
    );
  }
}

/// A jar with its name and share. Its state is also written, never only drawn.
class JarTile extends StatelessWidget {
  const JarTile({required this.jar, required this.onTap, super.key, this.width = 62});
  final JarView jar;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final j = jar;
    final unknown = j.state == JarState.unknown;
    return Pressable(
      onTap: onTap,
      scale: .94,
      semanticLabel: '${j.nutrient.name}: ${unknown ? 'not known, most foods today did not list it' : '${Fmt.pct(j.ratio)} of today’s target'}',
      child: Padding(
        padding: Insets.v(Space.x1),
        child: Column(children: [
          NutrientJar(color: j.color, ratio: j.ratio, known: j.known, tier: j.tier, width: width),
          Gap.v8,
          Text(j.nutrient.shortName, style: FcType.footnote.semibold.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(unknown ? 'unknown' : Fmt.pct(j.ratio), style: FcType.footnote.tabular.tint(c.textSecondary), maxLines: 1),
        ]),
      ),
    );
  }
}

/// Every nutrient as a jar on a shelf. Low ones stand in front.
class PantryScreen extends ConsumerWidget {
  const PantryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final d = ref.watch(dashboardProvider).value;
    if (d == null) return const LargeTitlePage(title: 'Pantry', showBack: false, slivers: []);
    final jars = JarView.all(d, c);
    List<JarView> by(JarState s) => [for (final j in jars) if (j.state == s) j];
    final low = by(JarState.low);
    final covered = by(JarState.covered);
    final empty = d.summary.entries.isEmpty;
    final lead = empty
        ? 'Every food you log fills these jars. Come back after your first meal.'
        : low.isEmpty
            ? 'Nothing is running low today.'
            : low.length == 1
                ? '${low.first.nutrient.name} is the one running low.'
                : '${low[0].nutrient.name} and ${low[1].nutrient.name} are lowest. Tap a jar to see what fills it.';
    final groups = [
      if (empty) ...[
        ('From supplements', '', [for (final j in jars) if (j.value > 0) j]),
        ('All jars', '', [for (final j in jars) if (j.value <= 0) j]),
      ] else ...[
        ('Running low', 'under half of today’s target', low),
        ('Filling up', 'on the way', by(JarState.filling)),
        ('Full', 'target reached', covered),
        ('Unknown', 'most foods today didn’t list these, so they aren’t counted as zero', by(JarState.unknown)),
      ],
    ];
    final shown = groups.where((g) => g.$3.isNotEmpty).toList();
    var order = 0;
    return LargeTitlePage(
      title: 'Pantry',
      showBack: false,
      actions: [TourAnchor(target: TourTarget.pantryTable, child: FcIconButton(icon: FcIcons.chart, label: 'All nutrients as numbers', onPressed: () => unawaited(showNutrientTable(context, d))))],
      slivers: [
        SliverPadding(
          padding: Insets.fromLTRB(Space.screen, 0, Space.screen, 0),
          sliver: SliverToBoxAdapter(child: Text(lead, style: FcType.body.tint(c.textSecondary))),
        ),
        SliverPadding(
          padding: Insets.fromLTRB(Space.screen, Space.x4, Space.screen, 0),
          sliver: SliverToBoxAdapter(child: SupplementStrip(dash: d)),
        ),
        for (final (title, sub, list) in shown)
            SliverPadding(
              padding: Insets.fromLTRB(Space.screen, Space.x8, Space.screen, 0),
              sliver: SliverToBoxAdapter(
                child: TourAnchor(
                  target: TourTarget.pantryShelf,
                  enabled: title == shown.first.$1,
                  child: RiseIn(order: order++, child: _Shelf(title: title, sub: sub, jars: list)),
                ),
              ),
            ),
      ],
    );
  }
}

class _Shelf extends StatelessWidget {
  const _Shelf({required this.title, required this.sub, required this.jars});
  final String title;
  final String sub;
  final List<JarView> jars;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(header: true, child: Text('$title  ${jars.length}', style: FcType.title2.tint(c.textPrimary))),
      if (sub.isNotEmpty) Text(sub, style: FcType.footnote.tint(c.textSecondary)),
      Gap.v12,
      LayoutBuilder(builder: (context, box) {
        final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
        final cols = math.max(2, box.maxWidth ~/ (large ? 130 : 82));
        final w = box.maxWidth / cols;
        return Column(children: [
          for (var r = 0; r < jars.length; r += cols) ...[
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final j in jars.skip(r).take(cols)) SizedBox(width: w, child: JarTile(jar: j, onTap: () => unawaited(showJarSheet(context, j.nutrient.key)))),
            ]),
            Gap.v12,
          ],
        ]);
      }),
    ]);
  }
}

/// What filled this jar today, and what would fill it further.
Future<void> showJarSheet(BuildContext context, String key) => showFcSheet<void>(context, builder: (_) => _JarSheet(nutrientKey: key));

class _JarSheet extends ConsumerStatefulWidget {
  const _JarSheet({required this.nutrientKey});
  final String nutrientKey;
  @override
  ConsumerState<_JarSheet> createState() => _JarSheetState();
}

class _JarSheetState extends ConsumerState<_JarSheet> {
  List<GapSuggestion>? _foods;
  final Set<int> _added = {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final d = await ref.read(dashboardProvider.future);
    if (d == null) return;
    final target = d.nutrientTargets[widget.nutrientKey]?.value ?? 0;
    final foods = await ref.read(engineServiceProvider).gapFoods(d.today);
    // Even a full jar shows sources: worth knowing for tomorrow.
    final missing = math.max(target * .5, target - d.summary.totals.get(widget.nutrientKey));
    if (mounted) setState(() => _foods = GapFixer.foodsFor(widget.nutrientKey, missing: missing, foods: foods, limit: 5));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final d = ref.watch(dashboardProvider).value;
    if (d == null) return const SizedBox.shrink();
    final j = JarView.all(d, c).where((x) => x.nutrient.key == widget.nutrientKey).firstOrNull;
    if (j == null) return const SizedBox.shrink();
    final sources = [
      for (final e in d.summary.entries)
        if ((e.nutrients[widget.nutrientKey] ?? 0) > 0) (e.name, e.nutrients[widget.nutrientKey]!, ref.foodIcons.of(e.name, foodId: e.foodId)),
      for (final s in d.summary.supplements)
        if ((s.nutrients[widget.nutrientKey] ?? 0) > 0) (s.name, s.nutrients[widget.nutrientKey]!, null),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    final silent = d.summary.entries.where((e) => e.nutrients[widget.nutrientKey] == null).length;
    final days = d.game.codexDays[widget.nutrientKey] ?? 0;
    return SheetScaffold(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          NutrientJar(color: j.color, ratio: j.ratio, known: j.known, tier: j.tier, width: Sizes.badge - Space.x2),
          Gap.h20,
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Semantics(header: true, child: Text(j.nutrient.name, style: FcType.title1.tint(c.textPrimary))),
              Text(
                j.value == 0 && silent > 0 ? 'Not known yet today' : '${Fmt.nutrient(widget.nutrientKey, j.value)} of ${Fmt.nutrient(widget.nutrientKey, j.target)}',
                style: FcType.headline.tabular.tint(c.textSecondary),
              ),
              if (days > 0) Text('Filled on ${plural(days, 'day')}', style: FcType.footnote.tint(c.textSecondary)),
            ]),
          ),
        ]),
        if (silent > 0) ...[
          Gap.v12,
          Text('${plural(silent, 'food')} today didn’t list ${j.nutrient.name}, so the real amount may be higher.', style: FcType.subhead.tint(c.textSecondary)),
        ],
        if (sources.isNotEmpty) ...[
          Gap.v24,
          Text('From today', style: FcType.headline.tint(c.textPrimary)),
          for (final (name, v, art) in sources.take(4))
            Padding(
              padding: Insets.only(t: Space.x2),
              child: Row(children: [
                if (art == null) SizedBox(width: Space.x8, child: Icon(FcIcons.pill, size: Sizes.icon, color: c.textSecondary)) else FoodGlyph(art, size: Space.x8),
                Gap.h12,
                Expanded(child: Text(name, style: FcType.subhead.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                Text(Fmt.nutrient(widget.nutrientKey, v), style: FcType.subhead.semibold.tabular.tint(c.textPrimary)),
              ]),
            ),
        ],
        Gap.v24,
        Text(j.state == JarState.covered ? 'Good sources' : 'What fills it', style: FcType.headline.tint(c.textPrimary)),
        Gap.v4,
        if (_foods == null)
          const Skeleton()
        else
          for (final s in _foods!)
            Padding(
              padding: Insets.v(Space.x1),
              child: Row(children: [
                FoodGlyph(FoodLook.of(s.name)),
                Gap.h12,
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.name, style: FcType.body.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('${s.grams.round()} g · +${Fmt.nutrient(widget.nutrientKey, s.amount)} · ${s.kcal.round()} kcal', style: FcType.footnote.tabular.tint(c.textSecondary)),
                  ]),
                ),
                FcIconButton(
                  icon: _added.contains(s.foodId) ? FcIcons.check : FcIcons.add,
                  label: 'Add ${s.grams.round()} g ${s.name}',
                  filled: true,
                  onPressed: () {
                    setState(() => _added.add(s.foodId));
                    unawaited(addSuggestion(context, ref, s, d.today));
                  },
                ),
              ]),
            ),
        Gap.v24,
        JarSupplements(dash: d, nutrientKey: widget.nutrientKey),
      ]),
    );
  }
}

/// Every nutrient as numbers, for those who want them.
Future<void> showNutrientTable(BuildContext context, Dashboard dash) => showFcSheet<void>(
      context,
      builder: (context) {
        final c = context.fc;
        final totals = dash.summary.totals;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.8,
          maxChildSize: 0.95,
          builder: (_, controller) => ListView(controller: controller, padding: Insets.sheet, children: [
            Text('All nutrients today', style: FcType.title2.tint(c.textPrimary)),
            Gap.v4,
            Text('A dash means no food reported it. That is not the same as zero.', style: FcType.subhead.tint(c.textSecondary)),
            for (final cat in NutrientCategory.values)
              if (NutrientCatalog.all.any((x) => x.category == cat)) ...[
                Gap.v24,
                Text(_cat(cat), style: FcType.headline.tint(c.textPrimary)),
                for (final n in NutrientCatalog.all.where((x) => x.category == cat))
                  _Row(
                    nutrient: n,
                    value: totals.isKnown(n.key) ? totals.get(n.key) : null,
                    coverage: totals.completeness(n.key),
                    target: dash.nutrientTargets[n.key],
                    overLimit: dash.nutrientTargets[n.key]?.exceedsUl(totals) ?? false,
                  ),
              ],
          ]),
        );
      },
    );

String _cat(NutrientCategory c) => switch (c) {
      NutrientCategory.energy => 'Energy',
      NutrientCategory.macro => 'Macronutrients',
      NutrientCategory.mineral => 'Minerals',
      NutrientCategory.vitamin => 'Vitamins',
      NutrientCategory.other => 'Other',
    };

class _Row extends StatelessWidget {
  const _Row({required this.nutrient, required this.value, required this.coverage, required this.target, required this.overLimit});
  final Nutrient nutrient;
  final double? value;
  final double coverage;
  final NutrientTarget? target;
  final bool overLimit;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final v = value;
    final t = target?.value;
    final limit = nutrient.targetType == TargetType.limit;
    final r = t == null || t == 0 || v == null ? null : v / t;
    return Padding(
      padding: Insets.v(Space.x2),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(nutrient.name, style: FcType.subhead.tint(c.textPrimary))),
          Text(Fmt.nutrient(nutrient.key, v), style: FcType.subhead.semibold.tabular.tint(v == null ? c.textSecondary : c.textPrimary)),
          if (t != null) Text(' / ${Fmt.nutrient(nutrient.key, t)}${limit ? ' max' : ''}', style: FcType.footnote.tabular.tint(c.textSecondary)),
        ]),
        if (r != null) ...[Gap.v4, FcProgressBar(value: r, height: Space.x1, color: limit && r > 1 ? c.loss : r >= 1 ? c.win : c.textSecondary)],
        if (coverage < 1 && v != null) Text('${Fmt.pct(coverage)} of foods reported this', style: FcType.footnote.tint(c.textSecondary)),
        if (overLimit) Text('Above ${upperLimitText(target!)}', style: FcType.footnote.tint(c.warning)),
      ]),
    );
  }
}

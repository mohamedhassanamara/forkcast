import 'dart:async';

import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/game/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Debug only (Developer → Design gallery): every design-system component in
/// every state, under a Light/Dark switch, for visual QA.
class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({super.key});
  @override
  State<DesignGalleryScreen> createState() => _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends State<DesignGalleryScreen> {
  Brightness? _mode;
  String _seg = 'Day';
  DateTime _day = DateTime(2026, 12, 20);

  @override
  Widget build(BuildContext context) {
    final mode = _mode ?? Theme.of(context).brightness;
    return Theme(
      data: mode == Brightness.dark ? FcTheme.dark() : FcTheme.light(),
      child: Builder(builder: (context) {
        final c = context.fc;
        return FcDetailPage(
          title: 'Design gallery',
          body: ListView(
            padding: Insets.screenList,
            children: [
              Gap.v16,
              FcSegmented<Brightness>(
                values: const [Brightness.light, Brightness.dark],
                selected: mode,
                label: (b) => b == Brightness.light ? 'Light' : 'Dark',
                onChanged: (b) => setState(() => _mode = b),
              ),
              _section('Buttons'),
              for (final kind in FcButtonKind.values) ...[
                _label(c, kind.name),
                Wrap(spacing: Space.x2, runSpacing: Space.x2, children: [
                  FcButton(label: 'Normal', kind: kind, expand: false, onPressed: () {}),
                  FcButton(label: 'Disabled', kind: kind, expand: false, onPressed: null),
                  FcButton(label: 'Loading', kind: kind, expand: false, loading: true, onPressed: () {}),
                  FcButton(label: 'Done', kind: kind, expand: false, done: true, onPressed: () {}),
                ]),
                Gap.v8,
              ],
              _label(c, 'small · icon buttons'),
              Wrap(spacing: Space.x2, runSpacing: Space.x2, crossAxisAlignment: WrapCrossAlignment.center, children: [
                FcButton(label: 'Small', size: FcButtonSize.small, icon: FcIcons.add, expand: false, onPressed: () {}),
                FcIconButton(icon: FcIcons.edit, label: 'Edit', onPressed: () {}),
                FcIconButton(icon: FcIcons.add, label: 'Add', filled: true, onPressed: () {}),
              ]),
              _section('Metric ring'),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                for (final (v, label) in [(1200.0, 'Under'), (2000.0, 'At'), (2400.0, 'Over')])
                  Column(children: [
                    MetricRing(value: v, target: 2000, size: Space.x10 * 2 + Space.x5, stroke: Space.x2 + 2, center: Text(Fmt.number(v), style: FcType.footnote.semibold.tabular.tint(c.textPrimary))),
                    Gap.v4,
                    Text(label, style: FcType.caption.tint(c.textSecondary)),
                  ]),
              ]),
              _section('Macro bars'),
              MacroBar(label: 'Protein', value: 96, target: 150, color: c.protein),
              Gap.v12,
              MacroBar(label: 'Fat', value: 84, target: 65, color: c.fat),
              Gap.v12,
              MacroBar(label: 'Sodium', value: 2900, target: 2300, color: c.warning, unit: 'mg', limit: true),
              Gap.v12,
              const HpBar(hp: 62, max: 100),
              _section('Nutrient chips'),
              Wrap(spacing: Space.x4, runSpacing: Space.x3, children: [
                NutrientChip(label: 'Iron', ratio: 1.1, color: c.mineral(0, 6)),
                NutrientChip(label: 'Mg', ratio: 0.62, color: c.mineral(2, 6)),
                NutrientChip(label: 'Vit C', ratio: 0.4, color: c.vitamin(1, 6), completeness: 0.5),
                NutrientChip(label: 'B12', ratio: 0.9, color: c.vitamin(4, 6), completeness: 0.8),
              ]),
              _section('Meal sections'),
              MealSection(title: 'Breakfast', entries: const [], onAdd: () {}),
              Gap.v12,
              MealSection(
                title: 'Lunch',
                onAdd: () {},
                entries: [
                  MealEntryView(id: 1, name: 'Grilled chicken breast', meta: '150 g', kcal: 248, origin: FoodOrigin.verified, onDelete: () {}),
                  MealEntryView(id: 2, name: 'Brown rice, cooked', meta: '180 g', kcal: 222, origin: FoodOrigin.ai, onDelete: () {}),
                  const MealEntryView(id: 3, name: 'Morning walk', meta: 'From Health', kcal: 0, origin: FoodOrigin.health, deletable: false),
                ],
              ),
              _section('Quest cards'),
              for (final s in QuestCardState.values) ...[
                QuestCard(
                  title: '15-minute walk',
                  subtitle: s.name,
                  xp: 40,
                  state: s,
                  icon: FcIcons.walk,
                  window: s == QuestCardState.active || s == QuestCardState.upcoming ? '13:30–13:45' : null,
                  comeback: s == QuestCardState.failed,
                  onDone: s == QuestCardState.active ? () {} : null,
                ),
                Gap.v8,
              ],
              _section('Match badges'),
              Wrap(spacing: Space.x2, runSpacing: Space.x2, children: [
                for (final r in MatchResult.values) MatchBadge(r),
                for (final r in [MatchResult.win, MatchResult.draw, MatchResult.loss]) MatchBadge(r, live: true),
                const MatchBadge(MatchResult.win, large: true),
              ]),
              Gap.v12,
              const RecordPills(w: 4, d: 2, l: 1),
              _section('Rank badges'),
              for (var t = 0; t < RankTier.values.length; t++)
                Padding(
                  padding: Insets.only(b: Space.x2),
                  child: Row(children: [
                    SizedBox(width: Space.x10 * 2, child: Text(RankTier.values[t].label, style: FcType.subhead.tint(c.textPrimary))),
                    for (var d = 3; d >= 1; d--) ...[
                      RankBadge(tier: t, division: d, label: '${RankTier.values[t].label} $d', size: Space.x10 + Space.x4),
                      Gap.h8,
                    ],
                  ]),
                ),
              _section('Codex cards'),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: Space.x2,
                crossAxisSpacing: Space.x2,
                childAspectRatio: 1.4,
                children: [
                  for (var t = 0; t < 4; t++) CodexCard(label: ['Iron', 'Magnesium', 'Vitamin C', 'Fiber'][t], tier: t, days: [0, 4, 12, 30][t], nextAt: [3, 7, 14, 30][t], onTap: () {}),
                ],
              ),
              _section('Stat tiles · tags · badges'),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Expanded(child: StatTile(label: 'Rate', value: '−0.42', sub: 'kg / week')),
                Expanded(child: StatTile(label: 'Streak', value: '12', sub: 'days', color: c.win, icon: FcIcons.streak)),
                const Expanded(child: StatTile(label: 'TDEE', value: '2,480', sub: '± 150', large: true)),
              ]),
              Gap.v12,
              Wrap(spacing: Space.x2, runSpacing: Space.x2, children: [
                for (final o in FoodOrigin.values) SourceBadge(o),
                FcTag('Tag', color: c.accent),
                FcTag('Filled', color: c.win, filled: true, icon: FcIcons.check),
                const WarningChip('Sodium high'),
                const ConfidenceBadge(0.3),
                const ConfidenceBadge(0.6),
                const ConfidenceBadge(0.9),
              ]),
              _section('Section header'),
              SectionHeader('Today', trailing: '3 of 5', action: 'See all', onAction: () {}),
              _section('Segmented · chips · date strip'),
              FcSegmented<String>(values: const ['Day', 'Week', 'Month'], selected: _seg, label: (s) => s, onChanged: (s) => setState(() => _seg = s)),
              Gap.v12,
              Wrap(spacing: Space.x2, children: [
                FcChoiceChip(label: 'Selected', selected: true, onTap: () {}),
                FcChoiceChip(label: 'Unselected', selected: false, icon: FcIcons.star, onTap: () {}),
              ]),
              Gap.v12,
              DateStrip(
                days: [for (var i = 6; i >= 0; i--) DateTime(2026, 12, 20 - i)],
                selected: _day,
                today: DateTime(2026, 12, 20),
                onSelect: (d) => setState(() => _day = d),
              ),
              _section('Rows & groups'),
              FcGroup(header: 'Group', footer: 'Footer text explains the group.', children: [
                FcRow(icon: FcIcons.person, iconColor: c.protein, title: 'With icon and value', value: 'On', onTap: () {}),
                FcRow(title: 'Subtitle', subtitle: 'Secondary line', onTap: () {}),
                FcRow(icon: FcIcons.delete, title: 'Destructive', destructive: true, chevron: false, onTap: () {}),
              ]),
              _section('Sheets, toasts, skeleton'),
              Row(children: [
                Expanded(
                  child: FcButton.secondary(
                    label: 'Open sheet',
                    onPressed: () => unawaited(showFcSheet<void>(
                      context,
                      builder: (_) => SheetScaffold(
                        title: 'Sheet title',
                        subtitle: 'Subtitle',
                        footer: FcButton(label: 'Primary action', onPressed: () => Navigator.pop(context)),
                        child: Padding(padding: Insets.sheet, child: Text('Sheet content', style: FcType.body.tint(c.textPrimary))),
                      ),
                    )),
                  ),
                ),
                Gap.h8,
                Expanded(child: FcButton.secondary(label: 'Show toast', onPressed: () => showToast(context, 'Logged banana', action: 'Undo', onAction: () {}, icon: FcIcons.check))),
              ]),
              Gap.v12,
              const Skeleton(height: Space.x10 + Space.x4),
              Gap.v8,
              const Skeleton(height: Space.x4, width: Space.x10 * 4),
              _section('Empty states'),
              for (final a in EmptyArt.values) ...[
                FcCard(child: EmptyState(art: a, title: a.name, message: 'Short, friendly message for ${a.name}.', compact: true)),
                Gap.v8,
              ],
              Gap.v32,
            ],
          ),
        );
      }),
    );
  }

  Widget _section(String title) => Padding(padding: Insets.only(t: Space.x8), child: SectionHeader(title));

  Widget _label(ForkcastColors c, String text) => Padding(
        padding: Insets.only(b: Space.x2),
        child: Text(text, style: FcType.caption.semibold.tint(c.textTertiary)),
      );
}

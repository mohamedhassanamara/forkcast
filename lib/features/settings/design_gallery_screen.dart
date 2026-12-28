import 'dart:async';

import 'package:forkcast/core/design/design.dart';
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
  double _grams = 150;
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
              _section('The plate'),
              Wrap(alignment: WrapAlignment.spaceAround, spacing: Space.x4, runSpacing: Space.x4, children: [
                for (final (n, p, o) in [(0, 0.0, 0.0), (3, .45, 0.0), (7, 1.0, 0.0), (9, 1.0, .25)])
                  PlateView(items: [for (var i = 0; i < n; i++) PlateItem(id: i, art: FoodArt.values[i * 3], weight: 300.0 - i * 20)], progress: p, overBy: o, size: Space.x20 * 1.8),
              ]),
              Gap.v16,
              MacroTrio(items: [
                (label: 'Protein', value: 96, target: 150, color: c.protein),
                (label: 'Carbs', value: 120, target: 210, color: c.carbs),
                (label: 'Fat', value: 70, target: 65, color: c.fat),
              ]),
              _section('Every food'),
              Wrap(spacing: Space.x2, runSpacing: Space.x2, children: [for (final a in FoodArt.values) FoodGlyph(a, size: Space.x12)]),
              _section('Jars'),
              Wrap(spacing: Space.x4, runSpacing: Space.x4, children: [
                NutrientJar(color: c.mineral(0, 6), ratio: 0),
                NutrientJar(color: c.mineral(1, 6), ratio: .4, tier: 1),
                NutrientJar(color: c.vitamin(1, 6), ratio: .8, tier: 2),
                NutrientJar(color: c.vitamin(3, 6), ratio: 1.1, tier: 3),
                NutrientJar(color: c.vitamin(4, 6), ratio: .3, known: .2),
              ]),
              _section('Fig'),
              Wrap(spacing: Space.x3, runSpacing: Space.x3, children: [
                for (final m in FigMood.values) Column(mainAxisSize: MainAxisSize.min, children: [FigView(mood: m), Text(m.name, style: FcType.caption.tint(c.textSecondary))]),
                for (final o in FigOutfit.values) FigView(outfit: o),
              ]),
              Gap.v12,
              const FigSays(text: 'Good colors on that plate.', mood: FigMood.happy),
              _section('The Plateau and the lid'),
              const Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                BossView(hp: 1, size: Space.x20 * 1.2),
                BossView(hp: .3, size: Space.x20 * 1.2),
                ClocheView(),
              ]),
              Gap.v12,
              const HpBar(hp: 62, max: 100),
              _section('Portion'),
              PortionDial(value: _grams, onChanged: (v) => setState(() => _grams = v)),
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
              _section('Rank medals'),
              Wrap(spacing: Space.x3, runSpacing: Space.x3, children: [
                for (var t = 0; t < RankTier.values.length; t++) RankMedal(tier: t, division: 2, label: RankTier.values[t].label, size: Space.x20 * 1.2, frame: MedalFrame.values[t % MedalFrame.values.length]),
              ]),
              _section('Tags and badges'),
              Wrap(spacing: Space.x2, runSpacing: Space.x2, children: [
                for (final o in FoodOrigin.values) SourceBadge(o),
                FcTag('Tag', color: c.accent),
                FcTag('Filled', color: c.win, filled: true, icon: FcIcons.check),
                const WarningChip('Sodium high'),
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

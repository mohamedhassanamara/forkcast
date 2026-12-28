import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/app/ui_prefs.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/quest_generator.dart';
import 'package:forkcast/domain/game/game_engine.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/game/celebrations.dart';
import 'package:forkcast/features/game/quest_tile.dart';
import 'package:forkcast/features/game/season_board.dart';
import 'package:forkcast/features/game/shop_screen.dart';
import 'package:forkcast/features/pantry/pantry_screen.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/features/tour/tour_content.dart';
import 'package:forkcast/features/tour/tour_entry.dart';
import 'package:material_ui/material_ui.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});
  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  bool _celebrating = false;

  /// A rank earned while the app was closed is celebrated on the first visit.
  Future<void> _checkRankUp(Dashboard d) async {
    if (_celebrating || TourScope.active(context)) return;
    _celebrating = true;
    try {
      final db = ref.read(dbProvider);
      final row = await (db.select(db.rankStates)..where((r) => r.id.equals(1))).getSingleOrNull();
      final idx = d.game.rank.divisionIndex;
      if (row == null || row.lastSeenDivision == idx) return;
      await markRankSeenIn(db, d.game.rank);
      if (row.lastSeenDivision < idx && mounted) await celebrate(context, [RankMoment(d.game.rank)]);
    } finally {
      _celebrating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final dash = ref.watch(dashboardProvider).value;
    final prefs = ref.watch(uiPrefsProvider);
    if (dash == null) {
      return const LargeTitlePage(title: 'Game', showBack: false, slivers: [SliverToBoxAdapter(child: _GameSkeleton())]);
    }
    final g = dash.game;
    if (ref.watch(tabProvider) == AppTab.game && !_celebrating) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_checkRankUp(dash));
      });
    }
    final started = g.seasonRecords.isNotEmpty;
    final boss = g.activeBoss;
    final beaten = g.bosses.where((b) => b.defeated).lastOrNull;
    final done = dash.quests.where((q) => q.status == QuestStatus.done).length;
    final season = g.seasonRecords[g.seasonIndex(dash.today)];
    Widget section(Widget child, {double top = Space.x12}) => SliverPadding(padding: Insets.fromLTRB(Space.screen, top, Space.screen, 0), sliver: SliverToBoxAdapter(child: child));
    return LargeTitlePage(
      title: 'Game',
      showBack: false,
      actions: [
        if (g.coinsEarned > 0)
          Pressable(
            key: const Key('open-shop'),
            semanticLabel: 'Shop, ${dash.coins} coins',
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ShopScreen())),
            child: ExcludeSemantics(
              child: Container(
                height: Space.touch,
                padding: Insets.h(Space.x3),
                decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.pillR),
                child: CoinCount(dash.coins),
              ),
            ),
          ),
        const TourHelpButton(TourHelpTopic.game),
      ],
      slivers: [
        section(TourAnchor(target: TourTarget.gameRank, child: _RankHero(game: g, frame: prefs.frame)), top: 0),
        section(
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // A Wrap, so large text moves the record under the title.
            Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.end, spacing: Space.x3, children: [
              Semantics(header: true, child: Text('Season ${g.seasonIndex(dash.today) + 1}', style: FcType.title1.tint(c.textPrimary))),
              if (season != null)
                Text(
                  [if (season.w > 0) plural(season.w, 'win'), if (season.d > 0) plural(season.d, 'draw'), if (season.l > 0) '${season.l} lost'].join(' · '),
                  style: FcType.subhead.tabular.tint(c.textSecondary),
                ),
            ]),
            if (!started) ...[Gap.v4, Text('Each day you close becomes a stone on this path.', style: FcType.subhead.tint(c.textSecondary))],
            if (boss != null) ...[
              Gap.v12,
              TourAnchor(target: TourTarget.gameBoss, child: _BossLine(boss: boss)),
            ],
            Gap.v8,
            SeasonBoard(dash: dash, outfit: prefs.outfit, showFig: prefs.companion),
            if (boss == null && beaten != null)
              TourAnchor(
                target: TourTarget.gameBoss,
                child: Padding(
                  padding: Insets.only(t: Space.x4),
                  child: Row(children: [
                    const BossView(hp: 0, size: Space.x20, defeated: true),
                    Gap.h16,
                    Expanded(child: Text('Plateau broken on ${Fmt.shortDay(beaten.defeatedOn!)}. +${BossState.defeatXp} XP.', style: FcType.body.tint(c.textPrimary))),
                  ]),
                ),
              ),
          ]),
        ),
        section(TourAnchor(target: TourTarget.gameStreaks, child: _Streak(game: g))),
        if (dash.quests.isNotEmpty)
          section(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SectionHeader('Quests today', trailing: '$done of ${dash.quests.length} done', padding: Insets.none),
            for (final q in dash.quests) QuestTile(quest: q),
          ])),
        if (g.codexDays.isNotEmpty) section(TourAnchor(target: TourTarget.gameCodex, child: _Codex(game: g))),
        if (g.unlocked.isNotEmpty) section(TourAnchor(target: TourTarget.gameAchievements, child: _Achievements(game: g))),
        section(
          Text(
            'Forkcast scores days, not your body. You win by eating enough of the right things, moving and logging honestly. Never by eating as little as possible.',
            style: FcType.footnote.tint(c.textSecondary),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _GameSkeleton extends StatelessWidget {
  const _GameSkeleton();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: Insets.screen,
        child: Column(children: [
          Skeleton(height: Space.x20 * 2.5, width: Space.x20 * 2.5, radius: Radii.pill),
          Gap.v24,
          Skeleton(height: Space.x10),
          Gap.v16,
          Skeleton(height: Space.x20 * 3),
        ]),
      );
}

/// The medal you can turn, and how far the next one is.
class _RankHero extends StatelessWidget {
  const _RankHero({required this.game, required this.frame});
  final GameState game;
  final MedalFrame frame;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final r = game.rank;
    final last = r.divisionIndex >= Rank.divisions - 1;
    final next = last ? null : Rank(r.divisionFloor + r.divisionCost);
    final left = r.divisionCost - (r.points - r.divisionFloor);
    // A win is worth 25 points; quests only shorten this.
    final wins = (left / 25).ceil();
    return Column(children: [
      RankMedal(tier: r.tier.index, division: r.division, label: r.label, frame: frame, size: Space.x20 * 2.9, onTurn: () => Sounds.play(Sfx.tick, volume: .3)),
      Gap.v12,
      FittedBox(fit: BoxFit.scaleDown, child: Text(r.label, style: FcType.hero.tint(c.textPrimary), maxLines: 1)),
      Text(next == null ? 'The highest rank there is' : 'About ${plural(wins, 'win')} to ${next.label}', style: FcType.body.tint(c.textSecondary), textAlign: TextAlign.center),
      Gap.v16,
      Semantics(
        label: next == null ? 'Top rank reached' : '${r.points - r.divisionFloor} of ${r.divisionCost} points to ${next.label}',
        excludeSemantics: true,
        child: FcProgressBar(value: r.progress, height: Space.x3, color: c.accent),
      ),
      Gap.v8,
      Text('Level ${game.level} · ${Fmt.number(game.xp.toDouble())} XP', style: FcType.subhead.tabular.tint(c.textSecondary)),
    ]);
  }
}

class _BossLine extends StatelessWidget {
  const _BossLine({required this.boss});
  final BossState boss;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text('The Plateau blocks the way', style: FcType.headline.tint(c.textPrimary))),
        Text('${boss.hp} left', style: FcType.subhead.semibold.tabular.tint(c.textPrimary)),
      ]),
      Gap.v8,
      HpBar(hp: boss.hp, max: BossState.maxHp),
      Gap.v8,
      Text(
        'Your trend has stalled, which happens to everyone. A walk quest knocks off ${BossState.walkDamage}, a fully logged day ${BossState.completeDayDamage}. Once your trend moves again, it falls.',
        style: FcType.subhead.tint(c.textSecondary),
      ),
    ]);
  }
}

/// The logging streak, with the shields that protect it.
class _Streak extends StatelessWidget {
  const _Streak({required this.game});
  final GameState game;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final g = game;
    final next = Moment.streaks.where((n) => n > g.loggingStreak).firstOrNull;
    return MergeSemantics(
      child: Row(children: [
        CountUp(g.loggingStreak.toDouble(), style: FcType.hero.tint(c.textPrimary)),
        Gap.h16,
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(g.loggingStreak == 1 ? 'day logged in a row' : 'days logged in a row', style: FcType.headline.tint(c.textPrimary)),
            Text(
              [if (next != null) '${next - g.loggingStreak} more to $next', 'best ${g.bestLoggingStreak}', if (g.winStreak > 1) '${g.winStreak} wins running'].join(' · '),
              style: FcType.subhead.tabular.tint(c.textSecondary),
            ),
            Gap.v4,
            Semantics(
              label: '${plural(g.shields, 'shield')}. Each one saves the streak if you miss a day',
              excludeSemantics: true,
              child: Row(children: [
                for (var i = 0; i < GameEngine.maxShields; i++) Icon(FcIcons.shield, size: Sizes.icon, color: i < g.shields ? c.accent : c.border),
                Gap.h8,
                Flexible(child: Text(g.shields == 0 ? 'No shield yet' : 'Saves a missed day', style: FcType.footnote.tint(c.textSecondary))),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

/// The same jars as the Pantry, by how often they were filled: lids turn
/// bronze, silver and gold.
class _Codex extends StatelessWidget {
  const _Codex({required this.game});
  final GameState game;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final cards = NutrientCatalog.codex.toList()..sort((a, b) => (game.codexDays[b.key] ?? 0).compareTo(game.codexDays[a.key] ?? 0));
    final minerals = NutrientCatalog.codex.where((n) => n.category == NutrientCategory.mineral).toList();
    final vitamins = NutrientCatalog.codex.where((n) => n.category == NutrientCategory.vitamin).toList();
    Color hue(Nutrient n) => minerals.contains(n)
        ? c.mineral(minerals.indexOf(n), minerals.length)
        : vitamins.contains(n)
            ? c.vitamin(vitamins.indexOf(n), vitamins.length)
            : c.fiber;
    final gold = cards.where((n) => game.codexTier(n.key) == CodexTier.gold).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionHeader('Nutrient Codex', trailing: gold > 0 ? '$gold gold' : null, padding: Insets.none),
      Text('Fill a jar on ${Codex.bronzeDays} days for a bronze lid, ${Codex.silverDays} for silver, ${Codex.goldDays} for gold.', style: FcType.subhead.tint(c.textSecondary)),
      Gap.v16,
      LayoutBuilder(builder: (context, box) {
        final cols = math.max(2, box.maxWidth ~/ (MediaQuery.textScalerOf(context).scale(1) > 1.3 ? 130 : 82));
        final w = box.maxWidth / cols;
        return Wrap(runSpacing: Space.x4, children: [
          for (final n in cards)
            Builder(builder: (context) {
              final tier = game.codexTier(n.key);
              final days = game.codexDays[n.key] ?? 0;
              final next = switch (tier) { CodexTier.none => Codex.bronzeDays, CodexTier.bronze => Codex.silverDays, _ => Codex.goldDays };
              return SizedBox(
                width: w,
                child: Pressable(
                  scale: .94,
                  onTap: () => unawaited(showJarSheet(context, n.key)),
                  semanticLabel: '${n.name}: ${tier == CodexTier.none ? 'no lid yet' : '${tier.name} lid'}, filled on ${plural(days, 'day')}',
                  child: Column(children: [
                    NutrientJar(color: hue(n), ratio: tier == CodexTier.gold ? 1 : days / next, tier: tier.index, width: Space.x12 + Space.x2),
                    Gap.v8,
                    Text(n.shortName, style: FcType.footnote.semibold.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(tier == CodexTier.gold ? 'Gold' : '$days of $next', style: FcType.footnote.tabular.tint(c.textSecondary)),
                  ]),
                ),
              );
            }),
        ]);
      }),
    ]);
  }
}

IconData _achievementIcon(String id) => switch (id) {
      'first_log' => FcIcons.meal,
      'first_capture' => FcIcons.paste,
      'first_win' || 'win_streak_3' || 'week_of_wins' || 'season_winner' => FcIcons.game,
      'first_recipe' || 'recipes_10' => FcIcons.recipe,
      'custom_food' => FcIcons.edit,
      'template' => FcIcons.template,
      'streak_7' || 'streak_30' || 'streak_100' => FcIcons.flame,
      'comeback' => FcIcons.undo,
      'iron_gold' || 'codex_5_silver' || 'codex_all_gold' => FcIcons.medal,
      'boss' => FcIcons.boss,
      'walks_10' || 'walks_100' => FcIcons.walk,
      'weighins_30' => FcIcons.scale,
      'level_10' => FcIcons.up,
      'rank_chef' => FcIcons.crown,
      'protein_week' => FcIcons.protein,
      'fiber_10' => FcIcons.fiber,
      'closer' => FcIcons.check,
      _ => FcIcons.star,
    };

/// What has been earned, and the next few within reach. The rest stays quiet.
class _Achievements extends StatefulWidget {
  const _Achievements({required this.game});
  final GameState game;
  @override
  State<_Achievements> createState() => _AchievementsState();
}

class _AchievementsState extends State<_Achievements> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final game = widget.game;
    final earned = achievements.where((a) => game.unlocked.containsKey(a.id)).toList()..sort((a, b) => game.unlocked[b.id]!.compareTo(game.unlocked[a.id]!));
    final locked = achievements.where((a) => !game.unlocked.containsKey(a.id)).toList();
    final show = _all ? [...earned, ...locked] : earned.take(4).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionHeader('Achievements', trailing: '${earned.length} of ${achievements.length}', padding: Insets.none),
      Gap.v8,
      AnimatedSize(
        duration: Motion.of(context, Motion.slow),
        curve: Motion.emphasized,
        alignment: Alignment.topCenter,
        child: Column(children: [
          for (final a in show)
            Builder(builder: (context) {
              final on = game.unlocked[a.id];
              return MergeSemantics(
                child: Padding(
                  padding: Insets.v(Space.x2),
                  child: Row(children: [
                    CustomPaint(
                      painter: _SealPainter(on == null ? c.surface2 : c.accent),
                      child: SizedBox.square(
                        dimension: Space.x12,
                        child: Icon(on == null ? FcIcons.lock : _achievementIcon(a.id), size: Sizes.icon, color: on == null ? c.textSecondary : c.onAccent, semanticLabel: on == null ? 'Not earned yet' : 'Earned'),
                      ),
                    ),
                    Gap.h16,
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(a.title, style: FcType.headline.tint(c.textPrimary)),
                        Text(a.description, style: FcType.subhead.tint(c.textSecondary)),
                      ]),
                    ),
                  ]),
                ),
              );
            }),
        ]),
      ),
      if (achievements.length > 4) Align(alignment: Alignment.centerLeft, child: FcButton.tertiary(label: _all ? 'Show fewer' : 'Show all', onPressed: () => setState(() => _all = !_all))),
    ]);
  }
}

/// A scalloped seal, like wax or a pie crust.
class _SealPainter extends CustomPainter {
  _SealPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero);
    final r = size.width / 2;
    final p = Path();
    for (var i = 0; i <= 96; i++) {
      final a = i / 96 * math.pi * 2;
      final k = r * (.93 + .07 * math.cos(a * 12));
      final q = o + Offset(math.cos(a), math.sin(a)) * k;
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SealPainter old) => old.color != color;
}

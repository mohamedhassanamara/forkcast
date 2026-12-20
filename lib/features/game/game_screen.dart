import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/game/game_engine.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/game/quest_tile.dart';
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

  Future<void> _checkRankUp(Dashboard d) async {
    if (_celebrating || TourScope.active(context)) return;
    final db = ref.read(dbProvider);
    final row = await (db.select(db.rankStates)..where((r) => r.id.equals(1))).getSingleOrNull();
    final idx = d.game.rank.divisionIndex;
    if (row == null || row.lastSeenDivision >= idx || !mounted) {
      if (row != null && row.lastSeenDivision > idx) {
        await (db.update(db.rankStates)..where((r) => r.id.equals(1))).write(RankStatesCompanion(lastSeenDivision: Value(idx)));
      }
      return;
    }
    _celebrating = true;
    await showRankUp(context, d.game.rank);
    await (db.update(db.rankStates)..where((r) => r.id.equals(1))).write(RankStatesCompanion(lastSeenDivision: Value(idx)));
    _celebrating = false;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final dash = ref.watch(dashboardProvider).value;
    if (dash == null) {
      return const LargeTitlePage(title: 'Game', slivers: [SliverToBoxAdapter(child: _GameSkeleton())]);
    }
    final g = dash.game;
    if (ref.watch(tabProvider) == AppTab.game && !_celebrating) {
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_checkRankUp(dash)));
    }
    final season = g.seasonRecords[g.seasonIndex(dash.today)];
    final boss = g.activeBoss ?? (g.bosses.isNotEmpty ? g.bosses.last : null);
    Widget section(Widget child, {double top = Space.x8}) => SliverPadding(padding: Insets.fromLTRB(Space.screen, top, Space.screen, 0), sliver: SliverToBoxAdapter(child: child));
    return LargeTitlePage(
      title: 'Game',
      actions: const [TourHelpButton(TourHelpTopic.game)],
      slivers: [
        section(TourAnchor(target: TourTarget.gameRank, child: _RankHero(game: g)), top: Space.x2),
        section(TourAnchor(target: TourTarget.gameStreaks, child: _Streaks(game: g)), top: Space.x6),
        section(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionHeader('Season ${g.seasonIndex(dash.today) + 1}', trailing: '4-week season'),
          if (season == null)
            Text('Close a day to start the season record.', style: FcType.subhead.tint(c.textSecondary))
          else
            RecordPills(w: season.w, d: season.d, l: season.l),
        ])),
        if (boss != null) section(TourAnchor(target: TourTarget.gameBoss, child: _BossCard(boss: boss))),
        if (dash.quests.isNotEmpty)
          section(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SectionHeader('Today’s quests', trailing: '${dash.quests.where((q) => q.status.name == 'done').length} of ${dash.quests.length}'),
            FcCard(padding: Insets.hv(Space.x4, Space.x1), child: Column(children: [for (final q in dash.quests) QuestTile(quest: q)])),
          ])),
        section(TourAnchor(target: TourTarget.gameCodex, child: _Codex(game: g))),
        section(TourAnchor(target: TourTarget.gameAchievements, child: _Achievements(game: g))),
        section(
          Text(
            'Forkcast scores days, not your body. Wins come from fuelling well, moving, and logging honestly — never from eating as little as possible.',
            style: FcType.footnote.tint(c.textTertiary),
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
          Skeleton(height: Sizes.badge, width: Sizes.badge, radius: Radii.pill),
          Gap.v24,
          Skeleton(height: Space.x10),
          Gap.v16,
          Skeleton(height: Space.x10 * 2),
        ]),
      );
}

/// Shared tag so the badge can fly between screens.
const rankHeroTag = 'rank-badge';

class _RankHero extends StatelessWidget {
  const _RankHero({required this.game});
  final GameState game;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final r = game.rank;
    final last = r.divisionIndex >= Rank.divisions - 1;
    final next = last ? null : Rank(r.divisionFloor + r.divisionCost);
    return Column(children: [
      Hero(
        tag: rankHeroTag,
        child: RankBadge(tier: r.tier.index, division: r.division, label: r.label, size: Sizes.badge + Space.x6),
      ),
      Gap.v16,
      Text(r.label, style: FcType.title1.tint(c.textPrimary)),
      Gap.v4,
      Text('Level ${game.level} · ${Fmt.number(game.xp)} XP', style: FcType.subhead.tabular.tint(c.textSecondary)),
      Gap.v20,
      Semantics(
        label: next == null ? 'Top rank reached' : '${r.points - r.divisionFloor} of ${r.divisionCost} points to ${next.label}',
        excludeSemantics: true,
        child: Column(children: [
          FcProgressBar(value: r.progress, height: Sizes.barThick - 2),
          Gap.v8,
          Wrap(alignment: WrapAlignment.spaceBetween, spacing: Space.x3, runSpacing: Space.x1, children: [
            Text('${r.points - r.divisionFloor} / ${r.divisionCost} rank points', style: FcType.footnote.tabular.tint(c.textSecondary)),
            if (next != null) Text('Next: ${next.label}', style: FcType.footnote.tint(c.textTertiary)),
          ]),
        ]),
      ),
    ]);
  }
}

class _Streaks extends StatelessWidget {
  const _Streaks({required this.game});
  final GameState game;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final g = game;
    return FcCard(
      child: IntrinsicHeight(
        child: Row(children: [
          Expanded(child: StatTile(icon: FcIcons.streak, color: g.loggingStreak > 0 ? c.accent : null, label: 'Logging', value: '${g.loggingStreak}', sub: 'best ${g.bestLoggingStreak}')),
          VerticalDivider(color: c.border, width: Space.x6),
          Expanded(child: StatTile(icon: FcIcons.win, label: 'Wins', value: '${g.winStreak}', sub: 'best ${g.bestWinStreak}')),
          VerticalDivider(color: c.border, width: Space.x6),
          Expanded(child: StatTile(icon: FcIcons.shield, label: 'Shields', value: '${g.shields}/${GameEngine.maxShields}', sub: '${g.shieldsUsed} used')),
        ]),
      ),
    );
  }
}

class _BossCard extends StatelessWidget {
  const _BossCard({required this.boss});
  final BossState boss;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionHeader(boss.defeated ? 'Plateau Boss defeated' : 'Plateau Boss', trailing: 'since ${Fmt.shortDay(boss.startedOn)}'),
      FcCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: Space.touch,
              height: Space.touch,
              decoration: BoxDecoration(color: c.surface2, borderRadius: Radii.chipR),
              alignment: Alignment.center,
              child: Icon(boss.defeated ? FcIcons.crown : FcIcons.boss, color: c.textPrimary, size: Sizes.icon),
            ),
            Gap.h12,
            Expanded(
              child: boss.defeated
                  ? Text('Defeated ${Fmt.shortDay(boss.defeatedOn!)} · +${BossState.defeatXp} XP', style: FcType.headline.tint(c.textPrimary))
                  : Text.rich(TextSpan(children: [
                      TextSpan(text: '${boss.hp}', style: FcType.title2.tabular.tint(c.textPrimary)),
                      TextSpan(text: ' / ${BossState.maxHp} HP', style: FcType.subhead.tabular.tint(c.textTertiary)),
                    ])),
            ),
          ]),
          if (!boss.defeated) ...[
            Gap.v12,
            HpBar(hp: boss.hp, max: BossState.maxHp),
            Gap.v12,
            Text(
              'Your trend stalled despite good logging. Walks hit for ${BossState.walkDamage}, complete days for ${BossState.completeDayDamage}, '
              'and each week the trend moves again for ${BossState.trendMovingDamage}. It falls when the trend moves at half your planned rate.',
              style: FcType.footnote.tint(c.textSecondary),
            ),
          ],
        ]),
      ),
    ]);
  }
}

class _Codex extends StatelessWidget {
  const _Codex({required this.game});
  final GameState game;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final cards = NutrientCatalog.codex.toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionHeader('Nutrient Codex', trailing: '${cards.where((n) => game.codexTier(n.key) != CodexTier.none).length}/${cards.length}', padding: Insets.none),
      Gap.v4,
      Text('Hit a nutrient’s target on ${Codex.bronzeDays}, ${Codex.silverDays} and ${Codex.goldDays} days for bronze, silver and gold.', style: FcType.footnote.tint(c.textTertiary)),
      Gap.v12,
      LayoutBuilder(builder: (context, box) {
        final cols = MediaQuery.textScalerOf(context).scale(1) > 1.4 ? 3 : 4;
        final w = (box.maxWidth - Space.x2 * (cols - 1)) / cols;
        return Wrap(spacing: Space.x2, runSpacing: Space.x2, children: [
          for (final n in cards)
            SizedBox(
              width: w,
              child: Builder(builder: (context) {
                final tier = game.codexTier(n.key);
                final days = game.codexDays[n.key] ?? 0;
                final next = switch (tier) { CodexTier.none => Codex.bronzeDays, CodexTier.bronze => Codex.silverDays, CodexTier.silver || CodexTier.gold => Codex.goldDays };
                return CodexCard(label: n.shortName, tier: tier.index, days: days, nextAt: next);
              }),
            ),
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

class _Achievements extends StatelessWidget {
  const _Achievements({required this.game});
  final GameState game;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final unlocked = achievements.where((a) => game.unlocked.containsKey(a.id)).toList();
    final locked = achievements.where((a) => !game.unlocked.containsKey(a.id)).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionHeader('Achievements', trailing: '${unlocked.length}/${achievements.length}'),
      if (unlocked.isEmpty) const FcCard(child: EmptyState(art: EmptyArt.trophy, title: 'None yet', message: 'Close your first day to unlock the first one.', compact: true)) else const SizedBox.shrink(),
      if (unlocked.isEmpty) Gap.v12,
      FcGroup(children: [
        for (final a in [...unlocked, ...locked])
          FcRow(
            icon: game.unlocked.containsKey(a.id) ? _achievementIcon(a.id) : FcIcons.lock,
            iconColor: game.unlocked.containsKey(a.id) ? c.accent : c.textTertiary,
            title: a.title,
            subtitle: a.description,
            value: game.unlocked.containsKey(a.id) ? Fmt.shortDay(game.unlocked[a.id]!) : null,
          ),
      ]),
    ]);
  }
}

/// Full-screen rank-up: badge glow + particle burst, heavy haptic.
Future<void> showRankUp(BuildContext context, Rank rank) {
  Haptics.heavy();
  return Navigator.of(context).push(PageRouteBuilder<void>(
    opaque: false,
    barrierColor: context.fc.bg,
    transitionDuration: Motion.base,
    pageBuilder: (_, _, _) => RankUpScreen(rank: rank),
    transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
  ));
}

class RankUpScreen extends StatefulWidget {
  const RankUpScreen({required this.rank, super.key});
  final Rank rank;
  @override
  State<RankUpScreen> createState() => _RankUpScreenState();
}

class _RankUpScreenState extends State<RankUpScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: Motion.celebrate * 1.6);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Motion.reduced(context) ? _t.value = 1 : _t.forward();
    });
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final r = widget.rank;
    final colors = RankGradients.of(r.tier.index);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Padding(
          padding: Insets.all(Space.x6),
          child: Column(children: [
            const Spacer(),
            Semantics(
              liveRegion: true,
              label: 'Rank up. You reached ${r.label}',
              child: AnimatedBuilder(
                animation: _t,
                builder: (_, _) {
                  final s = Motion.spring.transform((_t.value / 0.5).clamp(0, 1));
                  final glow = (1 - ((_t.value - 0.35).abs() / 0.65)).clamp(0.0, 1.0);
                  return Stack(alignment: Alignment.center, children: [
                    ParticleBurst(color: colors.first, size: Sizes.ring + Space.x10 * 2),
                    Transform.scale(scale: 0.5 + 0.5 * s, child: Hero(tag: rankHeroTag, child: RankBadge(tier: r.tier.index, division: r.division, label: r.label, size: Sizes.ring * 0.7, glow: glow))),
                  ]);
                },
              ),
            ),
            Gap.v24,
            Text('Rank up', style: FcType.subhead.semibold.tint(c.textSecondary)),
            Gap.v4,
            Text(r.label, style: FcType.title1.copyWith(height: 1.1).tint(c.textPrimary), textAlign: TextAlign.center),
            Gap.v8,
            Text('Consistency pays. Keep fuelling well and the next division follows.', style: FcType.subhead.tint(c.textSecondary), textAlign: TextAlign.center),
            const Spacer(),
            FcButton(label: 'Let’s go', onPressed: () => Navigator.pop(context)),
          ]),
        ),
      ),
    );
  }
}

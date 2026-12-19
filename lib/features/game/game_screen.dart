import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/game/game_engine.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/game/quest_tile.dart';
import 'package:material_ui/material_ui.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});
  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  bool _celebrating = false;

  Future<void> _checkRankUp(Dashboard d) async {
    if (_celebrating) return;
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
    unawaited(HapticFeedback.heavyImpact());
    await showDialog<void>(context: context, builder: (_) => _RankUpDialog(rank: d.game.rank));
    await (db.update(db.rankStates)..where((r) => r.id.equals(1))).write(RankStatesCompanion(lastSeenDivision: Value(idx)));
    _celebrating = false;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final dash = ref.watch(dashboardProvider).value;
    if (dash == null) return const Scaffold(body: SafeArea(child: Padding(padding: EdgeInsets.all(16), child: LoadingBlock(height: 300))));
    final g = dash.game;
    if (ref.watch(tabProvider) == AppTab.game && !_celebrating) {
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_checkRankUp(dash)));
    }
    final season = g.seasonRecords[g.seasonIndex(dash.today)];
    final boss = g.activeBoss ?? (g.bosses.isNotEmpty ? g.bosses.last : null);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text('Game', style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            _RankCard(game: g),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _StatCard(icon: Icons.local_fire_department, color: FcColors.ember, label: 'Logging streak', value: '${g.loggingStreak}', sub: 'best ${g.bestLoggingStreak}')),
              const SizedBox(width: 8),
              Expanded(child: _StatCard(icon: Icons.emoji_events, color: FcColors.win, label: 'Win streak', value: '${g.winStreak}', sub: 'best ${g.bestWinStreak}')),
              const SizedBox(width: 8),
              Expanded(child: _StatCard(icon: Icons.shield, color: FcColors.info, label: 'Shields', value: '${g.shields}/${GameEngine.maxShields}', sub: '${g.shieldsUsed} used')),
            ]),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Season ${g.seasonIndex(dash.today) + 1}',
              icon: Icons.calendar_month,
              trailing: Text('4-week season', style: t.textTheme.labelSmall),
              child: season == null
                  ? Text('Close a day to start the season record.', style: t.textTheme.bodySmall)
                  : Row(children: [
                      Expanded(child: StatTile(label: 'Wins', value: '${season.w}', color: FcColors.win)),
                      Expanded(child: StatTile(label: 'Draws', value: '${season.d}', color: FcColors.draw)),
                      Expanded(child: StatTile(label: 'Losses', value: '${season.l}', color: FcColors.loss)),
                    ]),
            ),
            if (boss != null) ...[
              const SizedBox(height: 12),
              _BossCard(boss: boss),
            ],
            if (dash.quests.isNotEmpty) ...[
              const SizedBox(height: 12),
              SectionCard(title: 'Today’s quests', icon: Icons.flag_outlined, child: Column(children: [for (final q in dash.quests) QuestTile(quest: q)])),
            ],
            const SizedBox(height: 12),
            _Codex(game: g),
            const SizedBox(height: 12),
            _Achievements(game: g),
            const SizedBox(height: 12),
            Text(
              'Forkcast scores days, not your body. Wins come from fuelling well, moving, and logging honestly — never from eating as little as possible.',
              style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RankCard extends StatelessWidget {
  const _RankCard({required this.game});
  final GameState game;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final r = game.rank;
    final lp = Levels.progress(game.xp);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(colors: [FcColors.violet.withValues(alpha: 0.35), FcColors.ember.withValues(alpha: 0.18)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Row(children: [
        RankBadge(rank: r, size: 84),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.label, style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            Text('${r.points - r.divisionFloor}/${Rank.perDivision} rank points', style: t.textTheme.bodySmall),
            const SizedBox(height: 6),
            ThinBar(value: r.progress, color: FcColors.violet),
            const SizedBox(height: 12),
            Row(children: [
              Text('Level ${game.level}', style: t.textTheme.titleSmall),
              const Spacer(),
              Text('${Fmt.number(game.xp)} XP', style: t.textTheme.labelMedium?.copyWith(color: FcColors.gold)),
            ]),
            const SizedBox(height: 6),
            ThinBar(value: lp, color: FcColors.gold),
          ]),
        ),
      ]),
    );
  }
}

/// Hexagonal rank badge, colored by tier with division pips.
class RankBadge extends StatelessWidget {
  const RankBadge({required this.rank, super.key, this.size = 64});
  final Rank rank;
  final double size;

  static const tierColors = [Color(0xFF7BC67E), Color(0xFFB5895A), Color(0xFFC0C7D1), Color(0xFFF2B84B), Color(0xFF9B8CFF), Color(0xFFFF7A45)];

  @override
  Widget build(BuildContext context) {
    final c = tierColors[rank.tier.index];
    return Semantics(
      label: 'Rank ${rank.label}',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _HexPainter(c),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(rank.tier.label[0], style: TextStyle(fontSize: size * 0.34, fontWeight: FontWeight.w900, color: Colors.black.withValues(alpha: 0.8))),
              Text(rank.divisionLabel, style: TextStyle(fontSize: size * 0.16, fontWeight: FontWeight.w800, color: Colors.black.withValues(alpha: 0.7))),
            ]),
          ),
        ),
      ),
    );
  }
}

class _HexPainter extends CustomPainter {
  _HexPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final a = math.pi / 6 + i * math.pi / 3;
      final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..shader = LinearGradient(colors: [Color.lerp(color, Colors.white, 0.35)!, color], begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(Offset.zero & size));
    canvas.drawPath(path, Paint()..color = Colors.white.withValues(alpha: 0.4)..style = PaintingStyle.stroke..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant _HexPainter old) => old.color != color;
}

class _RankUpDialog extends StatelessWidget {
  const _RankUpDialog({required this.rank});
  final Rank rank;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.rotate(angle: (1 - v) * math.pi, child: Transform.scale(scale: v, child: child)),
            child: RankBadge(rank: rank, size: 120),
          ),
          const SizedBox(height: 16),
          Text('Rank up!', style: t.textTheme.headlineMedium?.copyWith(color: FcColors.violet)),
          const SizedBox(height: 4),
          Text('You reached ${rank.label}', style: t.textTheme.titleMedium),
          const SizedBox(height: 20),
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Let’s go')),
        ]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.color, required this.label, required this.value, required this.sub});
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String sub;
  @override
  Widget build(BuildContext context) => SectionCard(
        padding: const EdgeInsets.all(12),
        child: Semantics(
          label: '$label $value, $sub',
          excludeSemantics: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            Text(label, style: Theme.of(context).textTheme.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(sub, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ]),
        ),
      );
}

class _BossCard extends StatelessWidget {
  const _BossCard({required this.boss});
  final BossState boss;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final frac = boss.hp / BossState.maxHp;
    return SectionCard(
      title: boss.defeated ? 'Plateau Boss defeated' : 'Plateau Boss',
      icon: Icons.whatshot,
      trailing: Text('since ${Fmt.shortDay(boss.startedOn)}', style: t.textTheme.labelSmall),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(boss.defeated ? '🏆' : '🐉', style: const TextStyle(fontSize: 34)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(boss.defeated ? 'Defeated ${Fmt.shortDay(boss.defeatedOn!)} · +${BossState.defeatXp} XP' : '${boss.hp} / ${BossState.maxHp} HP', style: t.textTheme.titleMedium),
              const SizedBox(height: 6),
              ThinBar(value: frac, color: FcColors.loss, height: 10),
            ]),
          ),
        ]),
        if (!boss.defeated) ...[
          const SizedBox(height: 10),
          Text(
            'Your trend stalled despite good logging. Hit it with walks (−${BossState.walkDamage}), complete days (−${BossState.completeDayDamage}) and every week the trend moves again (−${BossState.trendMovingDamage}). '
            'It falls when the trend moves at half your planned rate.',
            style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
          ),
        ],
      ]),
    );
  }
}

class _Codex extends StatelessWidget {
  const _Codex({required this.game});
  final GameState game;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    Color tierColor(CodexTier tier) => switch (tier) {
          CodexTier.none => t.colorScheme.surfaceContainerHighest,
          CodexTier.bronze => const Color(0xFFB5895A),
          CodexTier.silver => const Color(0xFFC0C7D1),
          CodexTier.gold => FcColors.gold,
        };
    return SectionCard(
      title: 'Nutrient Codex',
      icon: Icons.auto_stories_outlined,
      trailing: Text('${NutrientCatalog.codex.where((n) => game.codexTier(n.key) != CodexTier.none).length}/${NutrientCatalog.codex.length}', style: t.textTheme.labelLarge),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Hit a nutrient’s target on ${Codex.bronzeDays} / ${Codex.silverDays} / ${Codex.goldDays} days for bronze, silver and gold.', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.95,
          children: [
            for (final n in NutrientCatalog.codex)
              Builder(builder: (context) {
                final tier = game.codexTier(n.key);
                final days = game.codexDays[n.key] ?? 0;
                final next = switch (tier) { CodexTier.none => Codex.bronzeDays, CodexTier.bronze => Codex.silverDays, CodexTier.silver => Codex.goldDays, CodexTier.gold => Codex.goldDays };
                return Semantics(
                  label: '${n.name}: ${tier.name}, $days days',
                  excludeSemantics: true,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: tierColor(tier).withValues(alpha: tier == CodexTier.none ? 0.5 : 0.2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: tierColor(tier).withValues(alpha: 0.7)),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(tier == CodexTier.none ? Icons.lock_outline : Icons.workspace_premium, size: 18, color: tier == CodexTier.none ? t.colorScheme.onSurfaceVariant : tierColor(tier)),
                      const SizedBox(height: 4),
                      Text(n.shortName, style: t.textTheme.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(tier == CodexTier.gold ? '$days d' : '$days/$next', style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant, fontSize: 10)),
                    ]),
                  ),
                );
              }),
          ],
        ),
      ]),
    );
  }
}

class _Achievements extends StatelessWidget {
  const _Achievements({required this.game});
  final GameState game;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final unlocked = achievements.where((a) => game.unlocked.containsKey(a.id)).toList();
    final locked = achievements.where((a) => !game.unlocked.containsKey(a.id)).toList();
    return SectionCard(
      title: 'Achievements',
      icon: Icons.military_tech_outlined,
      trailing: Text('${unlocked.length}/${achievements.length}', style: t.textTheme.labelLarge),
      child: Column(children: [
        if (unlocked.isEmpty) const EmptyState(art: EmptyArt.trophy, title: 'None yet', message: 'Close your first day to unlock the first one.', compact: true),
        for (final a in [...unlocked, ...locked])
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Opacity(opacity: game.unlocked.containsKey(a.id) ? 1 : 0.3, child: Text(a.icon, style: const TextStyle(fontSize: 26))),
            title: Text(a.title, style: TextStyle(color: game.unlocked.containsKey(a.id) ? null : t.colorScheme.onSurfaceVariant)),
            subtitle: Text(a.description),
            trailing: game.unlocked.containsKey(a.id) ? Text(Fmt.shortDay(game.unlocked[a.id]!), style: t.textTheme.labelSmall) : const Icon(Icons.lock_outline, size: 16),
          ),
      ]),
    );
  }
}

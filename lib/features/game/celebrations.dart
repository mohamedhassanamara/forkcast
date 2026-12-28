import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/ui_prefs.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/domain/game/game_engine.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:material_ui/material_ui.dart';

/// Something worth stopping for.
sealed class Moment {
  const Moment();

  static const streaks = {3, 7, 14, 30, 50, 100, 150, 200, 250, 300, 365};

  /// Everything that changed between two states, biggest last so the evening
  /// ends on it. At most three: more would be noise.
  static List<Moment> between(GameState before, GameState after) {
    final out = <Moment>[];
    if (after.loggingStreak > before.loggingStreak && streaks.contains(after.loggingStreak)) out.add(StreakMoment(after.loggingStreak));
    for (final n in NutrientCatalog.codex) {
      final t = after.codexTier(n.key);
      if (t.index > before.codexTier(n.key).index) {
        out.add(JarMoment(n, t));
        break;
      }
    }
    final downed = after.bosses.where((b) => b.defeated).length > before.bosses.where((b) => b.defeated).length;
    if (downed) out.add(const BossMoment());
    if (after.rank.divisionIndex > before.rank.divisionIndex) out.add(RankMoment(after.rank));
    return out.length <= 3 ? out : out.sublist(out.length - 3);
  }
}

class RankMoment extends Moment {
  const RankMoment(this.rank);
  final Rank rank;
}

class BossMoment extends Moment {
  const BossMoment();
}

class JarMoment extends Moment {
  const JarMoment(this.nutrient, this.tier);
  final Nutrient nutrient;
  final CodexTier tier;
}

class StreakMoment extends Moment {
  const StreakMoment(this.days);
  final int days;
}

/// Shows [moments] one after another; the next starts when the last is gone.
Future<void> celebrate(BuildContext context, List<Moment> moments) async {
  for (final m in moments) {
    if (!context.mounted) return;
    await Navigator.of(context).push(PageRouteBuilder<void>(
      transitionDuration: Motion.of(context, Motion.base),
      reverseTransitionDuration: Motion.of(context, Motion.base),
      pageBuilder: (_, _, _) => MomentScreen(moment: m),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    ));
  }
}

/// Remembers the rank that was celebrated, so it happens once.
Future<void> markRankSeenIn(AppDatabase db, Rank rank) => (db.update(db.rankStates)..where((r) => r.id.equals(1))).write(RankStatesCompanion(lastSeenDivision: Value(rank.divisionIndex)));

/// One celebration in four beats: a breath before, the strike, what follows
/// it, and the light settling. A tap jumps to the end; the next tap leaves.
class MomentScreen extends ConsumerStatefulWidget {
  const MomentScreen({required this.moment, super.key});
  final Moment moment;
  @override
  ConsumerState<MomentScreen> createState() => _MomentScreenState();
}

class _MomentScreenState extends ConsumerState<MomentScreen> with SingleTickerProviderStateMixin {
  static const hit = .3;
  late final AnimationController _t = AnimationController(vsync: this, duration: Motion.show)..addListener(_beat);
  bool _struck = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_t.value > 0 || _t.isAnimating) return;
    if (Motion.reduced(context)) {
      _t.value = 1;
    } else {
      Haptics.light();
      _t.forward();
    }
  }

  void _beat() {
    if (_struck || _t.value < hit) return;
    _struck = true;
    Haptics.heavy();
    Sounds.play(switch (widget.moment) {
      RankMoment() => Sfx.fanfare,
      BossMoment() => Sfx.crack,
      JarMoment() => Sfx.lid,
      StreakMoment() => Sfx.win,
    });
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  void _tap() {
    if (_t.value < .95) {
      _t.animateTo(1, duration: Motion.base, curve: Motion.emphasized);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  double _s(double a, double b, [Curve k = Curves.linear]) => k.transform(((_t.value - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final prefs = ref.watch(uiPrefsProvider);
    final m = widget.moment;
    final (title, line, light) = switch (m) {
      RankMoment(:final rank) => (rank.label, 'A new rank. You earned it one honest day at a time.', RankGradients.of(rank.tier.index).first),
      BossMoment() => ('Plateau broken', 'You kept showing up and the trend moved.', c.accent),
      JarMoment(:final nutrient, :final tier) => ('${nutrient.name}, ${tier.name}', 'You have filled this jar on ${switch (tier) { CodexTier.gold => Codex.goldDays, CodexTier.silver => Codex.silverDays, _ => Codex.bronzeDays }} days.', jarLids[tier.index].$1),
      StreakMoment(:final days) => ('$days days', 'Logged $days days in a row.', c.accent),
    };
    return Scaffold(
      backgroundColor: c.bg,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _tap,
        child: AnimatedBuilder(
          animation: _t,
          builder: (context, _) {
            final reduced = Motion.reduced(context);
            // The page leans in before the strike, kicks on it, then rests.
            final wind = _s(0, hit, Curves.easeInCubic);
            final land = _s(hit, .55, Curves.elasticOut);
            final scale = reduced ? 1.0 : (_t.value < hit ? .82 - .1 * wind : .72 + .28 * land);
            final after = _s(.42, .62, Motion.emphasized);
            final size = math.min<double>(MediaQuery.sizeOf(context).width * .72, 300);
            final hero = switch (m) {
              RankMoment(:final rank) => RankMedal(tier: rank.tier.index, division: rank.division, label: rank.label, size: size, frame: prefs.frame, spinIn: !reduced, glow: _t.value < hit ? 0 : 1 - _s(hit, .7), onTurn: () => Sounds.play(Sfx.tick, volume: .4)),
              BossMoment() => BossView(hp: 1 - wind, size: size, defeated: _t.value >= hit),
              JarMoment(:final tier) => _JarHero(size: size * .72, tier: tier, lid: _s(.1, hit, Curves.easeInCubic), color: c.vitamin(3, 8)),
              StreakMoment(:final days) => _StreakHero(days: days, size: size, t: _s(hit - .1, .7, Motion.emphasized)),
            };
            return Stack(alignment: Alignment.center, children: [
              Positioned.fill(child: CustomPaint(painter: _LightPainter(c, light, reduced ? 1 : _s(hit, .8, Curves.easeOutCubic), reduced ? 0 : _t.value))),
              Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                SizedBox(height: size * 1.15, child: Center(child: Transform.scale(scale: scale, child: hero))),
                Gap.v32,
                Opacity(
                  opacity: after,
                  child: Transform.translate(
                    offset: Offset(0, reduced ? 0 : 24 * (1 - after)),
                    child: Padding(
                      padding: Insets.h(Space.x8),
                      child: Semantics(
                        liveRegion: true,
                        child: Column(children: [
                          Text(title, textAlign: TextAlign.center, style: FcType.displaySmall.tint(c.textPrimary)),
                          Gap.v8,
                          Text(line, textAlign: TextAlign.center, style: FcType.body.tint(c.textSecondary)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ]),
              if (prefs.companion)
                Positioned(
                  left: Space.x6,
                  bottom: Space.x20 * 1.5,
                  child: Transform.translate(offset: Offset(reduced ? 0 : -140 * (1 - _s(.5, .7, Motion.spring)), 0), child: FigView(mood: FigMood.celebrate, outfit: prefs.outfit, size: Sizes.fig)),
                ),
              if (_t.value > hit && !reduced) const Positioned.fill(child: IgnorePointer(child: Confetti(count: 56, origin: Alignment(0, -.2)))),
              Positioned(
                left: Space.x6,
                right: Space.x6,
                bottom: 0,
                child: SafeArea(minimum: Insets.only(b: Space.x4), child: Opacity(opacity: _s(.6, .8), child: FcButton(label: 'Continue', onPressed: () => Navigator.of(context).maybePop()))),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

class _LightPainter extends CustomPainter {
  _LightPainter(this.c, this.color, this.open, this.t);
  final ForkcastColors c;
  final Color color;
  final double open;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (open <= 0) return;
    final o = Offset(size.width / 2, size.height * .4);
    final reach = size.longestSide * .62 * open;
    final p = Paint()..color = color.withValues(alpha: c.isDark ? .13 : .2);
    // Twelve flat paper rays, turning slowly.
    for (var i = 0; i < 12; i++) {
      final a = t * .6 + i * math.pi / 6;
      const w = .11;
      canvas.drawPath(
        Path()
          ..moveTo(o.dx, o.dy)
          ..lineTo(o.dx + math.cos(a - w) * reach, o.dy + math.sin(a - w) * reach)
          ..lineTo(o.dx + math.cos(a + w) * reach, o.dy + math.sin(a + w) * reach)
          ..close(),
        p,
      );
    }
    // The ring the strike sends out.
    final ring = (open * 1.3).clamp(0.0, 1.0);
    if (ring < 1) {
      canvas.drawCircle(o, 90 + 240 * ring, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14 * (1 - ring)
        ..color = color.withValues(alpha: .7 * (1 - ring)));
    }
  }

  @override
  bool shouldRepaint(covariant _LightPainter old) => old.open != open || old.t != t || old.color != color;
}

class _JarHero extends StatelessWidget {
  const _JarHero({required this.size, required this.tier, required this.lid, required this.color});
  final double size;
  final CodexTier tier;
  final double lid;
  final Color color;

  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        NutrientJar(color: color, ratio: 1, width: size, tier: lid >= 1 ? tier.index : 0),
        if (lid < 1 && lid > 0)
          Positioned(
            top: -size * 1.3 * (1 - lid),
            left: size * .16,
            child: Transform.rotate(angle: (1 - lid) * .5, child: Container(width: size * .68, height: size * .2, decoration: BoxDecoration(color: jarLids[tier.index].$1, borderRadius: Radii.chipR))),
          ),
      ]);
}

/// The streak as a row of little plates, stacked into a tower.
class _StreakHero extends StatelessWidget {
  const _StreakHero({required this.days, required this.size, required this.t});
  final int days;
  final double size;
  final double t;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size * 1.1,
        child: CustomPaint(painter: _TowerPainter(context.fc, days, t)),
      );
}

class _TowerPainter extends CustomPainter {
  _TowerPainter(this.c, this.days, this.t);
  final ForkcastColors c;
  final int days;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final n = math.min(days, 12);
    final h = size.height / 14;
    for (var i = 0; i < n; i++) {
      final k = ((t * (n + 3) - i) / 3).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final e = Curves.easeOutBack.transform(k);
      final sway = math.sin(i * 1.7) * 7;
      final y = size.height - h * (i + 1) - 90 * (1 - e);
      final w = size.width * .56;
      final r = Rect.fromCenter(center: Offset(size.width / 2 + sway, y), width: w, height: h * .78);
      canvas
        ..drawRRect(RRect.fromRectAndRadius(r.shift(Offset(0, h * .22)), Radius.circular(h)), Paint()..color = FoodInk.creamShade)
        ..drawRRect(RRect.fromRectAndRadius(r, Radius.circular(h)), Paint()..color = i.isEven ? c.plate : c.accent);
    }
  }

  @override
  bool shouldRepaint(covariant _TowerPainter old) => old.t != t || old.days != days;
}

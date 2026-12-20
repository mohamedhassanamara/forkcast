import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/domain/game/game_engine.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

/// Close today, score it, and reveal the result.
Future<void> closeDayAndReveal(
  BuildContext context,
  WidgetRef ref,
  Dashboard before,
) async {
  // Read once: the Close-day button that owns [ref] is replaced as soon as the day closes.
  final days = ref.read(dayServiceProvider);
  await days.closeDay(before.today, at: ref.read(clockProvider)());
  ref.read(appActionsProvider).changed();
  final after = await ref.read(dashboardProvider.future);
  if (after == null || !context.mounted) return;
  await Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: context.fc.bg,
      transitionDuration: Motion.base,
      reverseTransitionDuration: Motion.base,
      pageBuilder: (_, _, _) => ResultReveal(before: before, after: after),
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );
  await days.markRevealed(after.today);
}

/// Full-screen match result: badge flip, score count-up, XP bar filling,
/// confetti only for a Win. Draws are calm; losses gentle.
class ResultReveal extends StatefulWidget {
  const ResultReveal({required this.before, required this.after, super.key});
  final Dashboard before;
  final Dashboard after;

  @override
  State<ResultReveal> createState() => _ResultRevealState();
}

class _ResultRevealState extends State<ResultReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: Motion.celebrate * 2.4,
  );
  late final MatchResult _result =
      MatchResult.values.asNameMap()[widget.after.status?.matchResult] ??
      MatchResult.pending;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (Motion.reduced(context)) {
        _t.value = 1;
      } else {
        _t.forward();
      }
      final rankUp =
          widget.after.game.rank.divisionIndex >
          widget.before.game.rank.divisionIndex;
      if (rankUp) {
        Haptics.heavy();
      } else if (_result == MatchResult.win) {
        Haptics.success();
      } else {
        Haptics.light();
      }
    });
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  /// Progress of a stage between [a] and [b] (fractions of the timeline).
  double _stage(double a, double b, [Curve curve = Motion.emphasized]) =>
      curve.transform(((_t.value - a) / (b - a)).clamp(0.0, 1.0));

  static String _label(String k) => switch (k) {
    'calories' => 'Calories',
    'protein' => 'Protein',
    'nutrients' => 'Nutrients',
    'activity' => 'Activity',
    'logging' => 'Logging',
    'weighIn' || 'weigh_in' || 'weighin' => 'Weigh-in',
    _ => k[0].toUpperCase() + k.substring(1),
  };

  String get _tagline => switch (_result) {
    MatchResult.win => 'Well fuelled, well played.',
    MatchResult.draw => 'Steady. A solid day in the books.',
    MatchResult.loss => 'Not every day lands. Tomorrow is a fresh match.',
    MatchResult.underFueled => 'Fuelling enough matters more than any score.',
    MatchResult.rest => 'Rest counts too.',
    MatchResult.pending => '',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final before = widget.before;
    final after = widget.after;
    final st = after.status;
    final json = st?.scoreJson == null
        ? const <String, dynamic>{}
        : jsonDecode(st!.scoreJson!) as Map<String, dynamic>;
    final comps = (json['components'] as Map<String, dynamic>? ?? const {}).map(
      (k, v) => MapEntry(k, (v as num).toDouble()),
    );
    final note = json['note'] as String?;
    final color = MatchBadge.colorOf(c, _result);
    final xpGain = after.game.xp - before.game.xp;
    final rankDelta = after.game.rankPoints - before.game.rankPoints;
    final rankUp =
        after.game.rank.divisionIndex > before.game.rank.divisionIndex;
    final levelUp = after.game.level > before.game.level;
    final reduced = Motion.reduced(context);

    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          SafeArea(
            child: AnimatedBuilder(
              animation: _t,
              builder: (context, _) {
                final badge = _stage(0, 0.32, Motion.spring);
                final score = _stage(0.18, 0.55);
                final bars = _stage(0.3, 0.75);
                final xp = _stage(0.55, 0.95);
                final tail = _stage(0.7, 1);
                return ListView(
                  padding: Insets.fromLTRB(
                    Space.x6,
                    Space.x10,
                    Space.x6,
                    Space.x6,
                  ),
                  children: [
                    Center(
                      child: TourAnchor(
                        target: TourTarget.revealResult,
                        child: Opacity(
                          opacity: badge.clamp(0, 1),
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0015)
                              ..rotateY(
                                reduced
                                    ? 0
                                    : (1 - badge.clamp(0, 1)) * math.pi / 2,
                              )
                              ..scaleByDouble(
                                reduced ? 1 : 0.6 + 0.4 * badge,
                                reduced ? 1 : 0.6 + 0.4 * badge,
                                1,
                                1,
                              ),
                            child: _Emblem(result: _result, color: color),
                          ),
                        ),
                      ),
                    ),
                    Gap.v24,
                    Semantics(
                      liveRegion: true,
                      label:
                          'Day result: ${_result.label}, ${(st?.score ?? 0).round()} of 100',
                      excludeSemantics: true,
                      child: Column(
                        children: [
                          Text(
                            _result.label,
                            textAlign: TextAlign.center,
                            style: FcType.displaySmall.tint(c.textPrimary),
                          ),
                          Gap.v4,
                          Opacity(
                            opacity: score,
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text:
                                        '${((st?.score ?? 0) * score).round()}',
                                    style: FcType.display.tint(c.textPrimary),
                                  ),
                                  TextSpan(
                                    text: ' / 100',
                                    style: FcType.title2.tabular.tint(
                                      c.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Gap.v8,
                    Opacity(
                      opacity: score,
                      child: Text(
                        note ?? _tagline,
                        textAlign: TextAlign.center,
                        style: FcType.subhead.tint(c.textSecondary),
                      ),
                    ),
                    Gap.v32,
                    Opacity(
                      opacity: bars,
                      child: FcCard(
                        child: Column(
                          children: [
                            for (final (i, e)
                                in DayScoring.weights.entries.indexed)
                              Padding(
                                padding: Insets.v(Space.x2 - 2),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: Space.x10 * 2 + Space.x2,
                                      child: Text(
                                        _label(e.key),
                                        style: FcType.footnote.tint(
                                          c.textSecondary,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: FcProgressBar(
                                        value:
                                            ((comps[e.key] ?? 0) / e.value) *
                                            ((bars * 1.6 - i * 0.12).clamp(
                                              0.0,
                                              1.0,
                                            )),
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    SizedBox(
                                      width: Space.x10 + Space.x2,
                                      child: Text(
                                        '${(comps[e.key] ?? 0).round()}/${e.value.round()}',
                                        textAlign: TextAlign.right,
                                        style: FcType.footnote.tabular.tint(
                                          c.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Gap.v20,
                    Opacity(
                      opacity: xp,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Level ${after.game.level}',
                                style: FcType.subhead.semibold.tint(
                                  c.textPrimary,
                                ),
                              ),
                              if (levelUp) ...[
                                Gap.h8,
                                FcTag(
                                  'Level up',
                                  icon: FcIcons.up,
                                  color: c.win,
                                ),
                              ],
                              const Spacer(),
                              Text(
                                '+$xpGain XP',
                                style: FcType.subhead.semibold.tabular.tint(
                                  c.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          Gap.v8,
                          FcProgressBar(
                            value: levelUp
                                ? Levels.progress(after.game.xp) * xp
                                : Levels.progress(before.game.xp) +
                                      (Levels.progress(after.game.xp) -
                                              Levels.progress(before.game.xp)) *
                                          xp,
                            color: c.accent,
                            height: Sizes.barThick - 2,
                          ),
                        ],
                      ),
                    ),
                    Gap.v20,
                    Opacity(
                      opacity: tail,
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: Space.x2,
                        runSpacing: Space.x2,
                        children: [
                          if (rankDelta != 0)
                            FcTag(
                              '${rankDelta > 0 ? '+' : ''}$rankDelta rank pts',
                              icon: FcIcons.medal,
                              color: c.textSecondary,
                            ),
                          if (rankUp)
                            FcTag(
                              'Rank up: ${after.game.rank.label}',
                              icon: FcIcons.up,
                              color: c.win,
                            ),
                          if (after.game.loggingStreak > 1)
                            FcTag(
                              '${after.game.loggingStreak}-day streak',
                              icon: FcIcons.streak,
                              color: c.textSecondary,
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          if (_result == MatchResult.win)
            const Positioned.fill(child: Confetti()),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              minimum: Insets.only(b: Space.x4),
              child: Padding(
                padding: Insets.h(Space.x6),
                child: FcButton(
                  label: _result == MatchResult.loss ? 'Onwards' : 'Continue',
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Emblem extends StatelessWidget {
  const _Emblem({required this.result, required this.color});
  final MatchResult result;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    const size = Sizes.badge + Space.x8;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: result == MatchResult.win
            ? const LinearGradient(
                colors: RankGradients.ember,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: result == MatchResult.win ? null : c.soft(color),
      ),
      alignment: Alignment.center,
      child: Icon(
        MatchBadge.iconOf(result),
        size: size * 0.42,
        color: result == MatchResult.win ? RankGradients.glyph : color,
      ),
    );
  }
}

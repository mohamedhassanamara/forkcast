import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/app/ui_prefs.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/features/game/celebrations.dart';
import 'package:forkcast/features/today/meal_list.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

/// Today as it was before closing, shown until the lid has been lifted: the
/// screen underneath must not give the result away.
final underTheLidProvider = NotifierProvider<UnderTheLid, Dashboard?>(UnderTheLid.new);

class UnderTheLid extends Notifier<Dashboard?> {
  @override
  Dashboard? build() => null;
  Dashboard? get shown => state;
  set shown(Dashboard? d) => state = d;
}

/// Close today, score it, and lift the lid on the result.
Future<void> closeDayAndReveal(BuildContext context, WidgetRef ref, Dashboard shown) async {
  // Read once: the button that owns [ref] and [context] goes when the day closes.
  final container = ProviderScope.containerOf(context, listen: false);
  if (container.read(underTheLidProvider) != null) return;
  final navigator = Navigator.of(context);
  final touring = TourScope.active(context);
  final days = ref.read(dayServiceProvider);
  final app = ref.read(appActionsProvider);
  final db = ref.read(dbProvider);
  // The state right before closing, not the one the button was built with.
  final before = await ref.read(dashboardProvider.future) ?? shown;
  if (!context.mounted) return;
  final at = ref.read(clockProvider)();
  final lid = container.read(underTheLidProvider.notifier)..shown = before;
  final Dashboard? after;
  try {
    await days.closeDay(before.today, at: at);
    app.changed();
    after = await container.read(dashboardProvider.future);
    if (after == null || !navigator.mounted) return;
    await _reveal(navigator, before, after);
  } finally {
    lid.shown = null;
  }
  await days.markRevealed(after.today);
  final moments = Moment.between(before.game, after.game);
  if (moments.isEmpty || touring) return;
  if (moments.any((m) => m is RankMoment)) await markRankSeenIn(db, after.game.rank);
  if (navigator.mounted) await celebrate(navigator.context, moments);
}

Future<void> _reveal(NavigatorState navigator, Dashboard before, Dashboard after) => navigator.push(PageRouteBuilder<void>(
      transitionDuration: Motion.of(navigator.context, Motion.base),
      reverseTransitionDuration: Motion.of(navigator.context, Motion.base),
      pageBuilder: (_, _, _) => ResultReveal(before: before, after: after),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    ));

/// The dome rattles, lifts, and there is the day: the word, the points, and
/// in one sentence what made it. Calm for a loss, never sad.
class ResultReveal extends ConsumerStatefulWidget {
  const ResultReveal({required this.before, required this.after, super.key});
  final Dashboard before;
  final Dashboard after;

  @override
  ConsumerState<ResultReveal> createState() => _ResultRevealState();
}

class _ResultRevealState extends ConsumerState<ResultReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: Motion.show)..addListener(_beats);
  late final MatchResult _result = MatchResult.values.asNameMap()[widget.after.status?.matchResult] ?? MatchResult.pending;
  int _beat = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_t.value > 0 || _t.isAnimating) return;
    if (Motion.reduced(context)) {
      _beat = 9;
      _t.value = 1;
    } else {
      _t.forward();
    }
  }

  /// Sound and touch land exactly on what is seen.
  void _beats() {
    const at = [.03, .1, .17, ClochePainter.lift + .02, ClochePainter.open];
    while (_beat < at.length && _t.value >= at[_beat]) {
      switch (_beat) {
        case 0 || 1 || 2:
          Haptics.tap();
          Sounds.play(Sfx.rattle, volume: .5 + _beat * .2);
        case 3:
          Haptics.light();
          Sounds.play(Sfx.lift);
        case 4:
          switch (_result) {
            case MatchResult.win:
              Haptics.heavy();
              Sounds.play(Sfx.win);
            case MatchResult.draw:
              Haptics.success();
              Sounds.play(Sfx.draw);
            case _:
              Haptics.light();
              Sounds.play(Sfx.soft);
          }
      }
      _beat++;
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  void _skip() {
    if (_t.value >= 1) return;
    _beat = 9;
    _t.animateTo(1, duration: Motion.base, curve: Motion.emphasized);
  }

  double _s(double a, double b, [Curve k = Motion.emphasized]) => k.transform(((_t.value - a) / (b - a)).clamp(0.0, 1.0));

  static String _name(String k) => switch (k) {
        'calories' => 'calories',
        'protein' => 'protein',
        'nutrients' => 'vitamins and minerals',
        'activity' => 'moving',
        'logging' => 'logging',
        _ => 'weighing in',
      };

  static String _tomorrow(String k) => switch (k) {
        'calories' => 'landing nearer your calorie target',
        'protein' => 'a protein food at breakfast',
        'nutrients' => 'one more vegetable or fruit',
        'activity' => 'a short walk',
        'logging' => 'logging each meal as you go',
        _ => 'a quick weigh-in',
      };

  static String _cap(String s) => s[0].toUpperCase() + s.substring(1);

  /// What carried the day and what would help most tomorrow.
  static String story(Map<String, double> comps, MatchResult r, String? note, {double floor = 0}) {
    if (r == MatchResult.underFueled) return 'Your body needs at least ${Fmt.number(floor)} kcal a day. Eating enough comes before any score, so this day isn’t scored against you. Have a bit more tomorrow.';
    if (r == MatchResult.rest) return 'A rest day counts too. Your streak is safe.';
    if (comps.isEmpty) return note ?? '';
    final ratio = [for (final w in DayScoring.weights.entries) (w.key, (comps[w.key] ?? 0) / w.value, w.value - (comps[w.key] ?? 0))];
    final best = ratio.reduce((a, b) => b.$2 > a.$2 ? b : a);
    final gap = ratio.reduce((a, b) => b.$3 > a.$3 ? b : a);
    final first = best.$2 >= .75 ? '${_cap(_name(best.$1))} went well. ' : '';
    return gap.$3 < 3 ? '${first}Hardly a point left on the table.' : '${first}Most to gain tomorrow: ${_tomorrow(gap.$1)}.';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final prefs = ref.watch(uiPrefsProvider);
    final after = widget.after;
    final before = widget.before;
    final st = after.status;
    final json = st?.scoreJson == null ? const <String, dynamic>{} : jsonDecode(st!.scoreJson!) as Map<String, dynamic>;
    final comps = (json['components'] as Map<String, dynamic>? ?? const {}).map((k, v) => MapEntry(k, (v as num).toDouble()));
    // XP of this day only; a replay may also have settled older days.
    final xp = after.game.xpEvents.where((e) => sameDay(e.day, after.today)).fold<int>(0, (a, e) => a + e.amount);
    final rank = math.max(-10, math.min(40, after.game.rankPoints - before.game.rankPoints));
    final coins = after.coins - before.coins;
    final color = MatchBadge.colorOf(c, _result);
    final win = _result == MatchResult.win;
    final reduced = Motion.reduced(context);
    final stage = math.min<double>(math.min(MediaQuery.sizeOf(context).width, 380), MediaQuery.sizeOf(context).height * .4);
    final score = st?.score ?? 0;
    final scored = _result != MatchResult.rest && _result != MatchResult.pending && _result != MatchResult.underFueled;
    return Scaffold(
      backgroundColor: c.bg,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true, // the Continue button is the only control
        onTap: _skip,
        child: SafeArea(
          child: Column(children: [
            Expanded(
              child: ClipRect(
                clipper: const _BottomEdge(),
                child: SingleChildScrollView(
                clipBehavior: Clip.none,
                padding: Insets.fromLTRB(Space.x6, Space.x4, Space.x6, Space.x6),
                child: AnimatedBuilder(
                  animation: _t,
                  builder: (context, _) {
                    final cloche = ClochePainter(t: _t.value, c: c, glow: win ? c.accent : null, still: reduced);
                    final pop = _s(ClochePainter.lift + .06, .56, Curves.easeOutBack);
                    final words = _s(.45, .58);
                    final tail = _s(.55, .8);
                    final bars = _s(.7, .98);
                    return Column(children: [
                      TourAnchor(
                        target: TourTarget.revealResult,
                        child: SizedBox(
                          width: stage,
                          height: stage * .86,
                          child: Stack(alignment: Alignment.bottomCenter, clipBehavior: Clip.none, children: [
                            Positioned(left: 0, right: 0, bottom: 0, height: stage, child: CustomPaint(painter: cloche)),
                            if (pop > 0) Positioned.fill(child: _Served(items: plateItems(after.summary.entries, ref.foodIcons), t: reduced ? 1 : pop)),
                            Positioned(left: 0, right: 0, bottom: 0, height: stage, child: IgnorePointer(child: CustomPaint(painter: ClocheDome(cloche)))),
                            if (win && _t.value > ClochePainter.open && !reduced) const Positioned.fill(child: IgnorePointer(child: Confetti(count: 60, origin: Alignment(0, .5)))),
                          ]),
                        ),
                      ),
                      Opacity(
                        opacity: words,
                        child: Semantics(
                          liveRegion: true,
                          label: 'Today: ${_result.label}${scored ? ', ${score.round()} of 100 points' : ''}',
                          excludeSemantics: true,
                          child: Column(children: [
                            Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
                              Icon(MatchBadge.iconOf(_result), size: Sizes.iconLarge + 4, color: color),
                              Gap.h8,
                              Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(_result.label, style: FcType.hero.tint(c.textPrimary)))),
                            ]),
                            if (scored) Text('${(score * _s(.45, .75)).round()} of 100 points', style: FcType.headline.tabular.tint(c.textSecondary)),
                          ]),
                        ),
                      ),
                      Gap.v12,
                      Opacity(opacity: words, child: Text(story(comps, _result, json['note'] as String?, floor: after.targets.floorKcal), textAlign: TextAlign.center, style: FcType.body.tint(c.textPrimary))),
                      Gap.v24,
                      Opacity(
                        opacity: tail,
                        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          if (prefs.companion)
                            FigView(mood: win ? FigMood.celebrate : _result == MatchResult.draw ? FigMood.happy : FigMood.idle, outfit: prefs.outfit, size: Sizes.fig),
                          Expanded(
                            child: Wrap(alignment: WrapAlignment.spaceEvenly, spacing: Space.x3, runSpacing: Space.x3, children: [
                              if (xp > 0) _Gain('+$xp', 'XP today'),
                              if (rank != 0) _Gain('${rank > 0 ? '+' : '−'}${rank.abs()}', 'rank'),
                              if (coins > 0) _Gain('+$coins', plural(coins, 'coin').split(' ').last),
                              if (after.game.loggingStreak > 1) _Gain('${after.game.loggingStreak}', 'day streak'),
                            ]),
                          ),
                        ]),
                      ),
                      Gap.v24,
                      if (comps.isNotEmpty && scored)
                        Opacity(
                          opacity: bars,
                          child: Column(children: [
                            for (final (i, e) in DayScoring.weights.entries.indexed)
                              Padding(
                                padding: Insets.v(Space.x1),
                                child: Row(children: [
                                  Expanded(flex: 4, child: Text(_cap(e.key == 'nutrients' ? 'nutrients' : _name(e.key)), style: FcType.subhead.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                  Expanded(flex: 5, child: FcProgressBar(value: ((comps[e.key] ?? 0) / e.value) * (bars * 1.6 - i * .12).clamp(0.0, 1.0), color: c.textPrimary)),
                                  SizedBox(width: Space.x12, child: Text('${(comps[e.key] ?? 0).round()}', textAlign: TextAlign.right, style: FcType.subhead.semibold.tabular.tint(c.textPrimary))),
                                ]),
                              ),
                          ]),
                        ),
                    ]);
                  },
                ),
              ),
              ),
            ),
            Container(
              color: c.bg,
              padding: Insets.fromLTRB(Space.x6, Space.x3, Space.x6, Space.x4),
              child: FcButton(label: 'Continue', onPressed: () => Navigator.pop(context)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Lets the lid and confetti fly over the top, but keeps the list from
/// showing under the button.
class _BottomEdge extends CustomClipper<Rect> {
  const _BottomEdge();
  @override
  Rect getClip(Size size) => Rect.fromLTRB(-size.width, -size.height, size.width * 2, size.height);
  @override
  bool shouldReclip(_BottomEdge old) => false;
}

class _Gain extends StatelessWidget {
  const _Gain(this.value, this.label);
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return MergeSemantics(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(value, style: FcType.title2.tabular.tint(c.textPrimary)),
        Text(label, style: FcType.footnote.tint(c.textSecondary)),
      ]),
    );
  }
}

/// The day's foods heaped on the tray, biggest in front, each with its own hop.
class _Served extends StatelessWidget {
  const _Served({required this.items, required this.t});
  final List<PlateItem> items;
  final double t;

  /// Centre x, base y and size as fractions of the stage, back to front.
  static const _spots = [(.5, .70, .30), (.34, .74, .27), (.67, .74, .27), (.43, .795, .27), (.59, .795, .25)];

  @override
  Widget build(BuildContext context) {
    final top = ([...items]..sort((a, b) => b.weight.compareTo(a.weight))).take(_spots.length).toList();
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final lift = w - box.maxHeight;
      return Stack(clipBehavior: Clip.none, children: [
        for (final (i, it) in top.indexed)
          Builder(builder: (context) {
            final (x, y, s) = _spots[i];
            final k = ((t - i * .06) / .7).clamp(0.0, 1.2);
            final hop = math.sin(k.clamp(0.0, 1.0) * math.pi) * w * .05;
            return Positioned(
              left: w * (x - s / 2),
              top: w * (y - s) - lift - hop,
              child: Transform.scale(scale: .6 + .4 * k, alignment: Alignment.bottomCenter, child: FoodGlyph(it.art, size: w * s)),
            );
          }),
      ]);
    });
  }
}

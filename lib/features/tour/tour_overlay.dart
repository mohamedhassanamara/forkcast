import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Variable;
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/features/capture/capture_prompt_screen.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
import 'package:forkcast/features/foods/recipe_composer_screen.dart';
import 'package:forkcast/features/log/log_screen.dart';
import 'package:forkcast/features/settings/health_settings_screen.dart';
import 'package:forkcast/features/settings/reminders_screen.dart';
import 'package:forkcast/features/settings/settings_screen.dart';
import 'package:forkcast/features/tour/tour_controller.dart';
import 'package:forkcast/features/tour/tour_host.dart';
import 'package:forkcast/features/tour/tour_models.dart';
import 'package:forkcast/features/tour/tour_samples.dart';
import 'package:forkcast/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Spotlight + step card over the sandbox app. Opens each step's screen,
/// finds and scrolls to its target, follows it every frame (scrolling,
/// rotation, text size), and listens for the step's event.
class TourOverlay extends ConsumerStatefulWidget {
  const TourOverlay({required this.session, super.key});
  final TourSession session;

  @override
  ConsumerState<TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends ConsumerState<TourOverlay> with TickerProviderStateMixin {
  TourController get _c => widget.session.controller;

  late final Ticker _ticker = createTicker(_onTick);
  late final AnimationController _morph = AnimationController(vsync: this, duration: Motion.slow);
  late final AnimationController _fade = AnimationController(vsync: this, duration: Motion.base, value: 0);

  Rect? _live; // target rect now, in overlay coordinates
  Rect? _from; // where the cutout started morphing from
  bool _scrolled = false;
  bool _navigating = false;
  Duration _stepStart = Duration.zero;
  Duration _now = Duration.zero;
  Duration _lastPoll = Duration.zero;
  bool _polling = false;
  int _stepToken = 0;
  TourRoute? _current;

  // Baselines for data events, taken when the step starts.
  int _maxLogId = 0;
  int _foodCount = 0;

  @override
  void initState() {
    super.initState();
    widget.session.registry.onTap = _c.targetTapped;
    _c.addListener(_onStep);
    _ticker.start();
    WidgetsBinding.instance.addPostFrameCallback((_) => _onStep());
  }

  @override
  void dispose() {
    _c.removeListener(_onStep);
    widget.session.registry.onTap = null;
    _ticker.dispose();
    _morph.dispose();
    _fade.dispose();
    super.dispose();
  }

  int _lastIndex = -1;
  bool _lastFallback = false;

  void _onStep() {
    if (!mounted || !_c.isRunning) return;
    final changed = _c.index != _lastIndex;
    final fellBack = _c.fallback && !_lastFallback;
    _lastIndex = _c.index;
    _lastFallback = _c.fallback;
    if (fellBack) {
      setState(() {});
      _announce();
      return;
    }
    if (!changed) return;
    _stepToken++;
    _from = _displayRect;
    _live = null;
    _scrolled = false;
    _stepStart = _now;
    _morph.value = 0;
    if (Motion.reduced(context)) {
      _fade
        ..value = 0
        ..forward();
    } else {
      _fade.forward();
    }
    unawaited(_enterStep(_stepToken));
    setState(() {});
  }

  Future<void> _enterStep(int token) async {
    final step = _c.step;
    await _baseline();
    if (token != _stepToken) return;
    _navigating = true;
    try {
      await _ensureRoute(step, force: _c.wentBack);
    } on Object catch (e) {
      debugPrint('Tour: could not open ${step.route}: $e');
    } finally {
      _navigating = false;
      _stepStart = _now; // the 2 s budget starts once the screen is there
    }
    if (token != _stepToken) return;
    // A toast from the last action ("Added … to Lunch") would cover targets near
    // the bottom; the card already says what happened.
    final nav = widget.session.navigatorKey.currentContext;
    if (nav != null && nav.mounted) ScaffoldMessenger.maybeOf(nav)?.hideCurrentSnackBar();
    _announce();
  }

  void _announce() {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final s = _c.step;
    unawaited(SemanticsService.sendAnnouncement(View.of(context), '${s.title(l)}. ${s.body(l)}', Directionality.of(context)));
  }

  // ---- Navigation -------------------------------------------------------------

  NavigatorState? get _nav => widget.session.navigatorKey.currentState;

  Future<void> _ensureRoute(TourStep step, {required bool force}) async {
    final target = step.target;
    if (!force) {
      // The user's own tap may already be bringing the target in (a sheet
      // sliding up): give it a moment before navigating.
      if (target != null && await _appears(target)) {
        _current = step.route;
        return;
      }
      // Same screen: keep it (and whatever the user opened on it).
      if (_current == step.route) return;
    }
    final nav = _nav;
    if (nav == null) return;
    void tab(AppTab t) {
      nav.popUntil((r) => r.isFirst);
      ref.read(tabProvider.notifier).go(t);
    }

    Future<void> push(AppTab under, Widget screen) async {
      tab(under);
      nav.push(MaterialPageRoute<void>(builder: (_) => screen));
    }

    switch (step.route) {
      case TourRoute.today:
        tab(AppTab.today);
      case TourRoute.pantry:
        tab(AppTab.pantry);
      case TourRoute.log:
        await push(AppTab.today, LogScreen(target: LogTarget(dayOf(ref.read(clockProvider)()), MealSlot.fromTime(ref.read(clockProvider)())), focus: false));
      case TourRoute.progress:
        tab(AppTab.progress);
      case TourRoute.game:
        tab(AppTab.game);
      case TourRoute.settings:
        await push(AppTab.today, const SettingsScreen());
      case TourRoute.capturePrompt:
        await push(AppTab.today, const CapturePromptScreen());
      case TourRoute.healthSettings:
        await push(AppTab.today, const HealthSettingsScreen());
      case TourRoute.reminders:
        await push(AppTab.today, const RemindersScreen());
      case TourRoute.recipeComposer:
        final id = await widget.session.sandbox.demoRecipeId();
        await push(AppTab.today, RecipeComposerScreen(recipeId: id));
      case TourRoute.captureReview:
        tab(AppTab.today);
        _pasteSample();
    }
    _current = step.route;
  }

  Future<bool> _appears(TourTarget t) async {
    for (var waited = Duration.zero; waited < Motion.slow; waited += Motion.stagger) {
      if (!mounted) return false;
      if (_visible(t) != null) return true;
      await Future<void>.delayed(Motion.stagger);
    }
    return false;
  }

  void _pasteSample() {
    final ctx = widget.session.navigatorKey.currentContext;
    if (ctx == null) return;
    unawaited(PasteFlow.fromText(ctx, ref, tourSampleCapture));
  }

  void _runAction(TourAction a) {
    switch (a) {
      case TourAction.pasteSample:
        _nav?.popUntil((r) => r.isFirst);
        _pasteSample();
    }
  }

  // ---- Targets ----------------------------------------------------------------

  /// The target's context if it is on the visible tab and the current route.
  BuildContext? _visible(TourTarget t) {
    final ctx = widget.session.registry.contextOf(t);
    if (ctx == null) return null;
    if (!(ModalRoute.of(ctx)?.isCurrent ?? true)) return null;
    if (!Visibility.of(ctx)) return null;
    return ctx;
  }

  Rect? _measure(TourTarget t) {
    final ctx = _visible(t);
    final box = ctx?.findRenderObject();
    final me = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize || me is! RenderBox || !me.hasSize) return null;
    final topLeft = me.globalToLocal(box.localToGlobal(Offset.zero));
    final r = topLeft & box.size;
    // Clip to the overlay, inset so the ring stays on screen (a target scrolled
    // half off-screen).
    final clipped = r.intersect((Offset.zero & me.size).deflate(TourMetrics.holePadding));
    if (clipped.isEmpty) return null;
    // A target taller than half the screen (a long list) keeps only its top, so
    // the card has room and the rest of the screen still dims.
    final maxH = me.size.height * TourMetrics.maxHoleFraction;
    return clipped.height > maxH ? Rect.fromLTWH(clipped.left, clipped.top, clipped.width, maxH) : clipped;
  }

  void _onTick(Duration elapsed) {
    _now = elapsed;
    if (!_c.isRunning || !mounted) return;
    final step = _c.step;
    final target = step.target;
    Rect? live;
    if (target != null && !_c.fallback) {
      final ctx = _visible(target);
      if (ctx != null && !_scrolled && !_navigating) {
        _scrolled = true;
        final reduce = Motion.reduced(context);
        Scrollable.ensureVisible(ctx, alignment: 0.35, duration: reduce ? Duration.zero : Motion.base, curve: Motion.standard);
        if (_morph.value == 0) _morph.forward();
      }
      live = ctx == null ? null : _measure(target);
      if (live == null && !_navigating && elapsed - _stepStart > Motion.tourTargetWait) _c.targetMissing();
    }
    if (live != _live) setState(() => _live = live);
    if (elapsed - _lastPoll > Motion.slow) {
      _lastPoll = elapsed;
      unawaited(_poll());
    }
  }

  Rect? get _displayRect {
    final live = _live;
    if (live == null || _c.fallback) return null;
    if (Motion.reduced(context)) return live;
    final from = _from;
    final t = Motion.emphasized.transform(_morph.value);
    if (from == null) return Rect.lerp(live.inflate(Space.x10), live, t);
    return Rect.lerp(from, live, t);
  }

  // ---- Events -----------------------------------------------------------------

  Future<void> _baseline() async {
    final db = ref.read(dbProvider);
    try {
      _maxLogId = (await db.customSelect('SELECT COALESCE(MAX(id), 0) AS n FROM log_entries').getSingle()).read<int>('n');
      _foodCount = (await db.customSelect('SELECT COUNT(*) AS n FROM foods').getSingle()).read<int>('n');
    } on Object {
      // Sandbox closing.
    }
  }

  Future<void> _poll() async {
    final a = _c.step.advance;
    if (a is! WaitFor || _polling) return;
    final token = _stepToken;
    _polling = true;
    try {
      final happened = await _happened(a.event);
      if (happened && mounted && token == _stepToken) _c.event(a.event);
    } on Object {
      // Sandbox closing.
    } finally {
      _polling = false;
    }
  }

  Future<bool> _happened(TourEvent e) async {
    final db = ref.read(dbProvider);
    Future<int> count(String sql, [List<Variable<Object>> vars = const []]) async =>
        (await db.customSelect(sql, variables: vars).getSingle()).read<int>('n');
    switch (e) {
      case TourEvent.searchResults:
        return _visible(TourTarget.logFirstResult) != null;
      case TourEvent.addSheetOpen:
        return _visible(TourTarget.addGrams) != null;
      case TourEvent.reviewOpened:
        return _visible(TourTarget.reviewSave) != null;
      case TourEvent.foodLogged:
        return await count('SELECT COUNT(*) AS n FROM log_entries WHERE id > ?', [Variable<int>(_maxLogId)]) > 0;
      case TourEvent.captureSaved:
        final logged = await count('SELECT COUNT(*) AS n FROM log_entries WHERE id > ?', [Variable<int>(_maxLogId)]);
        final foods = await count('SELECT COUNT(*) AS n FROM foods');
        return logged > 0 || foods > _foodCount;
      case TourEvent.dayClosed:
        final today = dateKey(dayOf(ref.read(clockProvider)()));
        return await count('SELECT COUNT(*) AS n FROM day_statuses WHERE date = ? AND marked_complete = 1', [Variable<int>(today)]) > 0;
    }
  }

  // ---- Build ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final step = _c.step;
    final reduce = Motion.reduced(context);
    final userDriven = step.userDriven && !_c.fallback;
    return AnimatedBuilder(
      animation: Listenable.merge([_morph, _fade]),
      builder: (context, _) {
        final hole = _displayRect;
        final waiting = step.target != null && hole == null && !_c.fallback;
        final card = _card(l, step, userDriven: userDriven);
        return Stack(children: [
          Positioned.fill(
            child: SpotlightScrim(
              hole: hole,
              passThrough: step.passThrough && !_c.fallback,
              visibility: _fade.value,
            ),
          ),
          if (!waiting)
            Positioned.fill(
              child: CustomSingleChildLayout(
                delegate: _CardLayout(hole: hole, placement: step.placement, insets: MediaQuery.viewInsetsOf(context) + MediaQuery.paddingOf(context)),
                child: AnimatedSwitcher(
                  duration: reduce ? Motion.fast : Motion.base,
                  switchInCurve: Motion.emphasized,
                  switchOutCurve: Motion.exit,
                  transitionBuilder: (child, a) => reduce
                      ? FadeTransition(opacity: a, child: child)
                      : FadeTransition(
                          opacity: a,
                          child: SlideTransition(position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(a), child: child),
                        ),
                  child: KeyedSubtree(key: ValueKey('${_c.index}-${_c.fallback}'), child: card),
                ),
              ),
            ),
        ]);
      },
    );
  }

  Widget _card(AppLocalizations l, TourStep step, {required bool userDriven}) {
    final action = step.action;
    String? primary;
    IconData? icon;
    VoidCallback? onPrimary;
    if (action != null && !_c.fallback) {
      primary = switch (action) { TourAction.pasteSample => l.tourPasteSample };
      icon = FcIcons.paste;
      onPrimary = () => _runAction(action);
    } else if (_c.canTapNext) {
      primary = _c.isLast ? l.tourDone : l.tourNext;
      icon = _c.isLast ? FcIcons.check : null;
      onPrimary = _c.next;
    }
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: step.title(l),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.62),
        child: SingleChildScrollView(
          child: TourCard(
            title: step.title(l),
            body: step.body(l),
            art: step.target == null || _c.fallback ? step.illustration : null,
            hint: userDriven && action == null ? l.tourDoItHint : null,
            progress: TourProgress(
              index: _c.index,
              total: _c.total,
              label: l.tourProgress(_c.index + 1, _c.total),
              semanticLabel: l.tourProgressSemantics(_c.index + 1, _c.total),
            ),
            skipLabel: l.tourSkip,
            onSkip: _c.skip,
            backLabel: l.tourBack,
            onBack: _c.isFirst ? null : _c.back,
            primaryLabel: primary,
            primaryIcon: icon,
            onPrimary: onPrimary,
          ),
        ),
      ),
    );
  }
}

/// Puts the card below or above the cutout (whichever fits, or as the step
/// asks), or centred when there is no cutout. Stays inside the safe area and
/// above the keyboard.
class _CardLayout extends SingleChildLayoutDelegate {
  _CardLayout({required this.hole, required this.placement, required this.insets});
  final Rect? hole;
  final TourPlacement placement;
  final EdgeInsets insets;

  static const double _margin = Space.screen;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final w = math.min(TourMetrics.cardMaxWidth, constraints.maxWidth - _margin * 2);
    final h = math.max(0, constraints.maxHeight - insets.vertical - _margin * 2).toDouble();
    return BoxConstraints(minWidth: w, maxWidth: w, maxHeight: h);
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = (size.width - child.width) / 2;
    final top = insets.top + _margin;
    final bottom = size.height - insets.bottom - _margin;
    final h = hole;
    if (h == null) return Offset(x, (top + (bottom - top - child.height) / 2).clamp(top, math.max(top, bottom - child.height)));
    const gap = TourMetrics.holePadding + TourMetrics.cardGap;
    final below = h.bottom + gap;
    final above = h.top - gap - child.height;
    final fitsBelow = below + child.height <= bottom;
    final fitsAbove = above >= top;
    final useBelow = switch (placement) {
      TourPlacement.below => fitsBelow || !fitsAbove,
      TourPlacement.above => !fitsAbove && fitsBelow,
      TourPlacement.auto => fitsBelow ? (!fitsAbove || bottom - h.bottom >= h.top - top) : !fitsAbove && (bottom - h.bottom >= h.top - top),
    };
    final y = useBelow ? below : above;
    return Offset(x, y.clamp(top, math.max(top, bottom - child.height)));
  }

  @override
  bool shouldRelayout(_CardLayout old) => old.hole != hole || old.placement != placement || old.insets != insets;
}

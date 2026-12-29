import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/first_run.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
import 'package:forkcast/features/game/game_screen.dart';
import 'package:forkcast/features/log/log_screen.dart';
import 'package:forkcast/features/pantry/pantry_screen.dart';
import 'package:forkcast/features/progress/progress_screen.dart';
import 'package:forkcast/features/progress/weekly_review_screen.dart';
import 'package:forkcast/features/today/today_screen.dart';
import 'package:forkcast/features/today/weight_sheet.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/features/tour/tour_entry.dart';
import 'package:material_ui/material_ui.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> with WidgetsBindingObserver {
  StreamSubscription<String>? _opens;
  Timer? _midnight;
  late final _bridge = ref.read(systemBridgeProvider);

  /// The clipboard holds text that has not been offered yet.
  bool _clip = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final notifications = ref.read(notificationServiceProvider);
    _opens = notifications.opens.listen(_handlePayload);
    unawaited(notifications.init());
    _bridge.onArrival(() => unawaited(_collect()));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_onForeground());
      // After onboarding: offer the guided tour once (never inside the tour).
      if (mounted) unawaited(_welcome());
    });
  }

  Future<void> _welcome() async {
    // One thing at a time: the tour offer waits for the next launch.
    if (ref.read(firstRunProvider).active) return continueFirstRun(context, ref);
    if (mounted) await TourOffer.maybeShow(context, ref);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_opens?.cancel());
    _bridge.onArrival(null);
    _midnight?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_onForeground());
  }

  /// The day turns over while the app is open: show the new one.
  void _armMidnight() {
    _midnight?.cancel();
    final now = ref.read(clockProvider)();
    _midnight = Timer(addDays(dayOf(now), 1).difference(now) + Motion.toast, () {
      if (!mounted) return;
      ref.read(appActionsProvider).changed();
      _armMidnight();
    });
  }

  Future<void> _onForeground() async {
    _armMidnight();
    unawaited(ref.read(appActionsProvider).foreground());
    // hasStrings() does not trigger the iOS paste prompt; the content is only
    // read when the user taps Paste.
    final has = await Clipboard.hasStrings();
    if (mounted && has != _clip) setState(() => _clip = has);
    await _collect();
  }

  /// A widget was tapped, or a reply was shared to Forkcast.
  Future<void> _collect() async {
    final (:link, :shared) = await _bridge.take();
    if (!mounted || (link == null && shared == null)) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
    ref.read(tabProvider.notifier).go(AppTab.today);
    if (shared != null) {
      await PasteFlow.fromText(context, ref, shared);
    } else if (link == 'paste') {
      _paste();
    } else if (link == 'log') {
      _add();
    }
  }

  void _handlePayload(String payload) {
    final tabs = ref.read(tabProvider.notifier);
    if (payload.startsWith('log')) {
      final now = ref.read(clockProvider)();
      final slot = ref.read(notificationServiceProvider).slotFromPayload(payload) ?? MealSlot.fromTime(now);
      tabs.go(AppTab.today);
      unawaited(openLog(context, LogTarget(dayOf(now), slot)));
    } else if (payload.startsWith('weight')) {
      tabs.go(AppTab.today);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(showWeightSheet(context, ref));
      });
    } else if (payload.startsWith('review')) {
      tabs.go(AppTab.progress);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WeeklyReviewScreen()));
      });
    } else {
      tabs.go(AppTab.today);
      if (payload.startsWith('water') && payload.contains('add=1')) unawaited(ref.read(appActionsProvider).drink());
    }
  }

  void _add() {
    final now = ref.read(clockProvider)();
    Haptics.light();
    unawaited(openLog(context, LogTarget(dayOf(now), MealSlot.fromTime(now))));
  }

  void _paste() {
    setState(() => _clip = false);
    unawaited(PasteFlow.fromClipboard(context, ref));
  }

  void _pasted(String text) {
    if (text.trim().isEmpty) return _paste();
    setState(() => _clip = false);
    unawaited(PasteFlow.fromText(context, ref, text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(tabProvider);
    final c = context.fc;
    const pages = [TodayScreen(), PantryScreen(), ProgressScreen(), GameScreen()];
    final showPaste = tab == AppTab.today || _clip;
    return Scaffold(
      backgroundColor: c.bg,
      // The new tab settles in without a blank frame, and keeps its state.
      body: TweenAnimationBuilder<double>(
        key: ValueKey(tab),
        tween: Tween(begin: Motion.reduced(context) ? 1 : .55, end: 1),
        duration: Motion.base,
        curve: Motion.emphasized,
        builder: (_, t, child) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, Space.x2 * (1 - t)), child: child)),
        child: IndexedStack(index: tab.index, children: pages),
      ),
      bottomNavigationBar: ColoredBox(
        color: c.bg,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedSize(
            duration: Motion.of(context, Motion.base),
            curve: Motion.emphasized,
            child: showPaste ? _PastePill(ready: _clip, onTap: _paste, onText: _pasted, onDismiss: tab == AppTab.today ? null : () => setState(() => _clip = false)) : const SizedBox(width: double.infinity),
          ),
          _TabBar(
            selected: tab,
            onAdd: _add,
            onSelect: (t) {
              if (t != tab) Haptics.tap();
              ref.read(tabProvider.notifier).go(t);
            },
          ),
        ]),
      ),
    );
  }
}

class _PastePill extends StatelessWidget {
  const _PastePill({required this.ready, required this.onTap, required this.onText, this.onDismiss});

  /// The system's Paste button delivered this text.
  final ValueChanged<String> onText;
  final VoidCallback? onDismiss;

  /// There is something on the clipboard: the pill lights up.
  final bool ready;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final ink = ready ? c.onAccent : c.textPrimary;
    return Padding(
      padding: Insets.fromLTRB(Space.screen, Space.x2, Space.screen, Space.x1),
      child: Row(children: [
        Expanded(child: TourAnchor(
        target: TourTarget.todayPaste,
        child: ready && SystemPasteButton.available && !TourScope.active(context)
            ? SystemPasteButton(key: const Key('system-paste'), height: Sizes.button - Space.x1, onText: onText)
            : Pressable(
          key: const Key('paste-capture'),
          onTap: onTap,
          semanticLabel: ready ? 'Paste the meal you copied' : 'Paste a meal from your AI chat',
          child: AnimatedContainer(
            duration: Motion.base,
            constraints: const BoxConstraints(minHeight: Sizes.button - Space.x1),
            padding: Insets.hv(Space.x5, Space.x3),
            decoration: BoxDecoration(color: ready ? c.accent : c.surface2, borderRadius: Radii.pillR),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(FcIcons.paste, size: Sizes.icon, color: ink),
              Gap.h8,
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(ready ? 'Paste what you copied' : 'Paste from AI chat', style: FcType.headline.tint(ink), maxLines: 1))),
            ]),
          ),
        ),
      )),
        if (onDismiss != null) FcIconTap(icon: FcIcons.close, label: 'Not now', onTap: onDismiss!),
      ]),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.selected, required this.onSelect, required this.onAdd});
  final AppTab selected;
  final ValueChanged<AppTab> onSelect;
  final VoidCallback onAdd;

  static const _items = [
    (AppTab.today, 'Today', FcIcons.today, FcIcons.todayOn),
    (AppTab.pantry, 'Pantry', FcIcons.pantry, FcIcons.pantryOn),
    (AppTab.progress, 'Progress', FcIcons.progress, FcIcons.progressOn),
    (AppTab.game, 'Game', FcIcons.game, FcIcons.gameOn),
  ];

  Widget _item(ForkcastColors c, (AppTab, String, IconData, IconData) i) {
    final (tab, label, icon, iconOn) = i;
    final on = tab == selected;
    return Expanded(
      child: Semantics(
        selected: on,
        button: true,
        label: '$label tab',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onSelect(tab),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            AnimatedScale(
              scale: on ? 1.08 : 1,
              duration: Motion.base,
              curve: Motion.spring,
              child: Icon(on ? iconOn : icon, size: Sizes.icon + 4, color: on ? c.textPrimary : c.textTertiary),
            ),
            const SizedBox(height: 2),
            Text(label, style: FcType.tabLabel.tint(on ? c.textPrimary : c.textTertiary), maxLines: 1),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return SafeArea(
      top: false,
      child: SizedBox(
        height: Sizes.tabBar,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Row(children: [
            _item(c, _items[0]),
            _item(c, _items[1]),
            TourAnchor(
              target: TourTarget.todayAddFood,
              child: Pressable(
                key: const Key('today-add-food'),
                onTap: onAdd,
                scale: .9,
                semanticLabel: 'Add food',
                child: Container(
                  width: Sizes.button + Space.x2,
                  height: Sizes.button - Space.x1,
                  decoration: BoxDecoration(color: c.textPrimary, borderRadius: Radii.pillR),
                  child: Icon(FcIcons.addBold, size: Sizes.iconLarge, color: c.bg),
                ),
              ),
            ),
            _item(c, _items[2]),
            _item(c, _items[3]),
          ]),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/features/capture/paste_flow.dart';
import 'package:forkcast/features/game/game_screen.dart';
import 'package:forkcast/features/log/log_screen.dart';
import 'package:forkcast/features/progress/progress_screen.dart';
import 'package:forkcast/features/progress/weekly_review_screen.dart';
import 'package:forkcast/features/settings/settings_screen.dart';
import 'package:forkcast/features/today/today_screen.dart';
import 'package:forkcast/features/today/weight_sheet.dart';
import 'package:forkcast/features/tour/tour_entry.dart';
import 'package:material_ui/material_ui.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> with WidgetsBindingObserver {
  StreamSubscription<String>? _opens;
  bool _clipboardBanner = false;
  bool _bannerDismissed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final notifications = ref.read(notificationServiceProvider);
    _opens = notifications.opens.listen(_handlePayload);
    unawaited(notifications.init());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_onForeground());
      // After onboarding: offer the guided tour once (never inside the tour).
      if (mounted) unawaited(TourOffer.maybeShow(context, ref));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_opens?.cancel());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_onForeground());
  }

  Future<void> _onForeground() async {
    unawaited(ref.read(appActionsProvider).foreground());
    // hasStrings() does not trigger the iOS paste prompt; the content is only
    // read when the user taps Paste.
    final has = await Clipboard.hasStrings();
    if (mounted && has && !_bannerDismissed) setState(() => _clipboardBanner = true);
  }

  void _handlePayload(String payload) {
    final tabs = ref.read(tabProvider.notifier);
    if (payload.startsWith('log')) {
      final slot = ref.read(notificationServiceProvider).slotFromPayload(payload) ?? MealSlot.fromTime(DateTime.now());
      ref.read(logTargetProvider.notifier).set(LogTarget(dayOf(DateTime.now()), slot));
      tabs.go(AppTab.log);
    } else if (payload.startsWith('quest')) {
      tabs.go(AppTab.today);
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(tabProvider);
    final c = context.fc;
    const pages = [TodayScreen(), LogScreen(), ProgressScreen(), GameScreen(), SettingsScreen()];
    // Today has its own Paste button; Settings is not a logging surface.
    final showBanner = _clipboardBanner && tab != AppTab.settings && tab != AppTab.today;
    return Scaffold(
      backgroundColor: c.bg,
      body: Column(
        children: [
          Expanded(
            // Fade-through between tabs without losing each tab's state.
            child: TweenAnimationBuilder<double>(
              key: ValueKey(tab),
              tween: Tween(begin: Motion.reduced(context) ? 1 : 0, end: 1),
              duration: Motion.base,
              curve: Motion.emphasized,
              builder: (_, t, child) => Opacity(opacity: t, child: Transform.scale(scale: 0.985 + 0.015 * t, child: child)),
              child: IndexedStack(index: tab.index, children: pages),
            ),
          ),
          AnimatedSize(
            duration: Motion.base,
            curve: Motion.emphasized,
            child: showBanner
                ? _ClipboardBanner(
                    onPaste: () {
                      setState(() {
                        _clipboardBanner = false;
                        _bannerDismissed = true;
                      });
                      unawaited(PasteFlow.fromClipboard(context, ref));
                    },
                    onDismiss: () => setState(() {
                      _clipboardBanner = false;
                      _bannerDismissed = true;
                    }),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
      bottomNavigationBar: _TabBar(
        selected: tab,
        onSelect: (t) {
          if (t != tab) Haptics.tap();
          ref.read(tabProvider.notifier).go(t);
        },
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.selected, required this.onSelect});
  final AppTab selected;
  final ValueChanged<AppTab> onSelect;

  static const _items = [
    (AppTab.today, 'Today', FcIcons.today, FcIcons.todayOn),
    (AppTab.log, 'Log', FcIcons.log, FcIcons.logOn),
    (AppTab.progress, 'Progress', FcIcons.progress, FcIcons.progressOn),
    (AppTab.game, 'Game', FcIcons.game, FcIcons.gameOn),
    (AppTab.settings, 'Settings', FcIcons.settings, FcIcons.settingsOn),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return DecoratedBox(
      decoration: BoxDecoration(color: c.isDark ? c.bg : c.surface1, border: Border(top: BorderSide(color: c.border))),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: Sizes.tabBar,
          child: Row(children: [
            for (final (tab, label, icon, iconOn) in _items)
              Expanded(
                child: Semantics(
                  selected: tab == selected,
                  button: true,
                  label: '$label tab',
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(tab),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      AnimatedSwitcher(
                        duration: Motion.fast,
                        child: Icon(tab == selected ? iconOn : icon, key: ValueKey(tab == selected), size: Sizes.icon + 2, color: tab == selected ? c.accent : c.textTertiary),
                      ),
                      const SizedBox(height: 2),
                      Text(label, style: FcType.tabLabel.tint(tab == selected ? c.accent : c.textTertiary), maxLines: 1),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

class _ClipboardBanner extends StatelessWidget {
  const _ClipboardBanner({required this.onPaste, required this.onDismiss});
  final VoidCallback onPaste;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Padding(
      padding: Insets.fromLTRB(Space.x3, Space.x1, Space.x3, Space.x2),
      child: Container(
        width: double.infinity,
        padding: Insets.fromLTRB(Space.x4, Space.x1, Space.x1, Space.x1),
        decoration: BoxDecoration(color: c.surface2, borderRadius: Radii.cardR),
        child: Row(
          children: [
            Icon(FcIcons.paste, size: Sizes.icon - 2, color: c.textSecondary),
            Gap.h12,
            Expanded(child: Text('Copied an AI meal capture?', style: FcType.subhead.tint(c.textPrimary), maxLines: 2)),
            FcButton.tertiary(label: 'Paste', onPressed: onPaste),
            FcIconButton(icon: FcIcons.close, label: 'Dismiss', onPressed: onDismiss, color: c.textTertiary),
          ],
        ),
      ),
    );
  }
}

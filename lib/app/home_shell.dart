import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _onForeground());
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
    const pages = [TodayScreen(), LogScreen(), ProgressScreen(), GameScreen(), SettingsScreen()];
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: IndexedStack(index: tab.index, children: pages)),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            child: _clipboardBanner && tab != AppTab.settings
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab.index,
        onDestinationSelected: (i) => ref.read(tabProvider.notifier).go(AppTab.values[i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.wb_sunny_outlined), selectedIcon: Icon(Icons.wb_sunny), label: 'Today'),
          NavigationDestination(icon: Icon(Icons.search), selectedIcon: Icon(Icons.manage_search), label: 'Log'),
          NavigationDestination(icon: Icon(Icons.show_chart), selectedIcon: Icon(Icons.insights), label: 'Progress'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events), label: 'Game'),
          NavigationDestination(icon: Icon(Icons.tune), selectedIcon: Icon(Icons.tune), label: 'Settings'),
        ],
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
    final t = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        decoration: BoxDecoration(color: t.colorScheme.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Icon(Icons.content_paste, color: t.colorScheme.primary),
            const SizedBox(width: 12),
            const Expanded(child: Text('Copied an AI meal capture? Paste it to log.')),
            TextButton(onPressed: onPaste, child: const Text('Paste')),
            IconButton(onPressed: onDismiss, icon: const Icon(Icons.close), tooltip: 'Dismiss'),
          ],
        ),
      ),
    );
  }
}

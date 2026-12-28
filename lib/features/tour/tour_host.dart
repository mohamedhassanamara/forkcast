import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/home_shell.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/app/ui_prefs.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/features/tour/tour_content.dart';
import 'package:forkcast/features/tour/tour_controller.dart';
import 'package:forkcast/features/tour/tour_models.dart';
import 'package:forkcast/features/tour/tour_overlay.dart';
import 'package:forkcast/features/tour/tour_prefs.dart';
import 'package:forkcast/features/tour/tour_sandbox.dart';
import 'package:forkcast/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Starts tours from anywhere in the real app.
class TourLauncher extends InheritedWidget {
  const TourLauncher._({required this.host, required this.active, required super.child});
  final TourHostState host;

  /// A tour is running (or being prepared).
  final bool active;

  static TourLauncher of(BuildContext context) {
    final l = context.dependOnInheritedWidgetOfExactType<TourLauncher>();
    assert(l != null, 'No TourHost above this context');
    return l!;
  }

  static TourLauncher? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<TourLauncher>();

  /// Runs [id] from [atStep] (a step id), or from where it was interrupted
  /// when [resume] is set, otherwise from the start.
  void start(TourId id, {String? atStep, bool resume = false}) => unawaited(host._start(id, atStep: atStep, resume: resume));

  @override
  bool updateShouldNotify(TourLauncher oldWidget) => active != oldWidget.active || host != oldWidget.host;
}

/// One running tour: its sandbox, state machine and navigator.
class TourSession {
  TourSession(this.sandbox, this.controller);
  final TourSandbox sandbox;
  final TourController controller;
  final registry = TourRegistry();
  final navigatorKey = GlobalKey<NavigatorState>();

  /// Seeding progress 0–1; null once the sandbox is ready.
  final preparing = ValueNotifier<double?>(0);
}

/// Wraps the real app. While a tour runs, the real app stays mounted but
/// hidden (offstage, no tickers, no focus) and a practice copy built on a
/// [TourSandbox] is shown instead. Ending the tour disposes the sandbox and
/// un-hides the real app, untouched.
class TourHost extends ConsumerStatefulWidget {
  const TourHost({required this.child, super.key});
  final Widget child;

  @override
  ConsumerState<TourHost> createState() => TourHostState();
}

class TourHostState extends ConsumerState<TourHost> {
  TourSession? _session;
  int _generation = 0;

  Future<void> _start(TourId id, {String? atStep, bool resume = false}) async {
    if (_session != null) return;
    final tour = Tours.byId(id);
    final prefs = ref.read(tourPrefsProvider);
    var start = 0;
    if (atStep != null) {
      start = tour.indexOf(atStep).clamp(0, tour.steps.length - 1);
    } else if (resume) {
      start = tour.resumeIndex(prefs.resumeFor(id) ?? 0);
    }
    final sandbox = TourSandbox(
      db: ref.read(tourDatabaseFactoryProvider)(),
      dri: ref.read(driProvider),
      clock: ref.read(clockProvider),
      uiPrefs: ref.read(uiPrefsProvider),
    );
    final prefsNotifier = ref.read(tourPrefsProvider.notifier);
    final controller = TourController(tour, startAt: start, onStep: (i) => unawaited(prefsNotifier.progress(id, i)));
    final session = TourSession(sandbox, controller);
    controller.addListener(() => _onController(session));
    _generation++;
    setState(() => _session = session);
    unawaited(prefsNotifier.progress(id, start));
    try {
      await sandbox.seed(onProgress: (p) => session.preparing.value = p);
    } on Object catch (e) {
      debugPrint('Tour: could not prepare the sandbox: $e');
      await _end(session, completed: false);
      return;
    }
    if (_session == session) session.preparing.value = null;
  }

  void _onController(TourSession s) {
    if (s.controller.isRunning) return;
    unawaited(_end(s, completed: s.controller.status == TourStatus.finished));
  }

  Future<void> _end(TourSession s, {required bool completed}) async {
    if (_session != s) return;
    final prefs = ref.read(tourPrefsProvider.notifier);
    if (completed) {
      await prefs.completed(s.controller.tour.id);
    } else {
      await prefs.clearResume();
    }
    if (!mounted) return;
    setState(() => _session = null);
    // Dispose after the sandbox tree is gone.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      s.controller.dispose();
      s.preparing.dispose();
      unawaited(s.sandbox.dispose());
    });
  }

  @override
  void dispose() {
    final s = _session;
    if (s != null) unawaited(s.sandbox.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _session;
    final active = s != null;
    return TourLauncher._(
      host: this,
      active: active,
      child: Stack(
        textDirection: TextDirection.ltr,
        fit: StackFit.expand,
        children: [
          ExcludeFocus(
            excluding: active,
            child: TickerMode(enabled: !active, child: Offstage(offstage: active, child: widget.child)),
          ),
          if (s != null)
            UncontrolledProviderScope(
              key: ValueKey(_generation),
              container: s.sandbox.container,
              child: _SandboxApp(session: s),
            ),
        ],
      ),
    );
  }
}

/// The practice copy of the app.
class _SandboxApp extends ConsumerWidget {
  const _SandboxApp({required this.session});
  final TourSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        title: 'Forkcast',
        debugShowCheckedModeBanner: false,
        theme: FcTheme.light(ref.watch(uiPrefsProvider.select((p) => p.skin))),
        darkTheme: FcTheme.dark(ref.watch(uiPrefsProvider.select((p) => p.skin))),
        themeMode: ref.watch(uiPrefsProvider.select((p) => p.themeMode)),
        navigatorKey: session.navigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => TourScope(
          registry: session.registry,
          child: FcBuildAhead(
            // The overlay and banner sit outside any page, so they need their own
            // Material for text styles and ink.
            child: Material(
              type: MaterialType.transparency,
              child: Column(children: [
              TourBanner(label: AppLocalizations.of(context).tourBanner),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: Stack(children: [
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                        child: child,
                      ),
                    ),
                    Positioned.fill(
                      child: ValueListenableBuilder<double?>(
                        valueListenable: session.preparing,
                        builder: (_, p, _) => p == null ? TourOverlay(session: session) : const SizedBox.shrink(),
                      ),
                    ),
                  ]),
                ),
              ),
              ]),
            ),
          ),
        ),
        home: ValueListenableBuilder<double?>(
          valueListenable: session.preparing,
          builder: (_, p, _) => p == null ? const HomeShell() : _Preparing(progress: p, onCancel: session.controller.skip),
        ),
      );
}

class _Preparing extends StatelessWidget {
  const _Preparing({required this.progress, required this.onCancel});
  final double progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: Insets.all(Space.x8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              EmptyState(art: EmptyArt.spark, title: l.tourPreparing, message: l.tourPreparingBody),
              FcProgressBar(value: progress),
              Gap.v24,
              FcButton.tertiary(label: l.tourSkip, onPressed: onCancel),
            ]),
          ),
        ),
      ),
    );
  }
}

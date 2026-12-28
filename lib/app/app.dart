import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/home_shell.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/app/ui_prefs.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/features/onboarding/onboarding_screen.dart';
import 'package:forkcast/features/tour/tour_host.dart';
import 'package:forkcast/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ForkcastApp extends ConsumerWidget {
  const ForkcastApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final (mode, skin) = ref.watch(uiPrefsProvider.select((p) => (p.themeMode, p.skin)));
    // TourHost swaps in a sandboxed practice copy while a guided tour runs.
    return TourHost(
        child: MaterialApp(
      title: 'Forkcast',
      debugShowCheckedModeBanner: false,
      theme: FcTheme.light(skin),
      darkTheme: FcTheme.dark(skin),
      themeMode: mode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Tap anywhere outside a field to dismiss the keyboard (iOS number pads
      // have no Done key).
      builder: (context, child) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: child,
      ),
      home: switch (profile) {
        AsyncData(value: null) => const OnboardingScreen(),
        AsyncData() => const HomeShell(),
        AsyncError(:final error) => _Fatal(error),
        _ => const _Splash(),
      },
    ));
  }
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  // Matches the launch screen: Ember background, glyph, no text.
  Widget build(BuildContext context) => const ColoredBox(color: LaunchColors.background, child: Center(child: LaunchGlyph()));
}

class _Fatal extends StatelessWidget {
  const _Fatal(this.error);
  final Object error;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: Insets.all(Space.x6),
            child: EmptyState(art: EmptyArt.spark, title: 'Forkcast could not open your data', message: 'Nothing was deleted. Restart the app and try again; if it keeps happening, keep the app installed and make sure your iPhone has free space.\n\n$error'),
          ),
        ),
      );
}

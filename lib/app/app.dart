import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/home_shell.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/features/onboarding/onboarding_screen.dart';
import 'package:material_ui/material_ui.dart';

class ForkcastApp extends ConsumerWidget {
  const ForkcastApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return MaterialApp(
      title: 'Forkcast',
      debugShowCheckedModeBanner: false,
      theme: FcTheme.dark(),
      darkTheme: FcTheme.dark(),
      themeMode: ThemeMode.dark,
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
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _Fatal extends StatelessWidget {
  const _Fatal(this.error);
  final Object error;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Forkcast could not open its database.\n\n$error', textAlign: TextAlign.center),
          ),
        ),
      );
}

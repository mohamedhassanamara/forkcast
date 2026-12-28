import 'package:forkcast/core/design/art/fig.dart';
import 'package:forkcast/core/design/colors.dart';
import 'package:material_ui/material_ui.dart';

/// What shows while the data opens. The same as the iOS launch screen
/// (LaunchScreen.storyboard): the app's background and Fig at 180 pt.
class LaunchView extends StatelessWidget {
  const LaunchView({super.key});
  static const double art = 180;

  @override
  Widget build(BuildContext context) => ColoredBox(
        // Follows iOS like the launch screen does, not the theme chosen in the app.
        color: MediaQuery.platformBrightnessOf(context) == Brightness.dark ? ForkcastColors.dark.bg : ForkcastColors.light.bg,
        child: Center(
          child: Semantics(
            label: 'Forkcast',
            child: const SizedBox.square(
              dimension: art,
              child: Padding(padding: EdgeInsets.only(top: art * 40 / 540), child: Center(child: FigView(mood: FigMood.happy, size: art * 440 / 540))),
            ),
          ),
        ),
      );
}

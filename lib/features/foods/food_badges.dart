import 'package:forkcast/core/theme.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

/// Where a food's numbers come from.
class SourceBadge extends StatelessWidget {
  const SourceBadge({required this.source, required this.verified, super.key, this.recipe = false});
  final String source;
  final bool verified;
  final bool recipe;

  @override
  Widget build(BuildContext context) {
    if (recipe) return const Pill('Recipe', color: FcColors.violet, icon: Icons.menu_book);
    if (verified) return Pill(source == 'ciqual' ? 'CIQUAL' : 'USDA', color: FcColors.win, icon: Icons.verified);
    return switch (source) {
      'ai_capture' => const Pill('AI', color: FcColors.gold, icon: Icons.auto_awesome),
      'external' => const Pill('Health', color: FcColors.info, icon: Icons.favorite),
      _ => const Pill('My food', color: FcColors.info, icon: Icons.person_outline),
    };
  }
}

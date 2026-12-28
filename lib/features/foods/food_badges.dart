import 'package:forkcast/core/design/design.dart' as ds;
import 'package:material_ui/material_ui.dart';

/// Where a food's numbers come from: Verified / AI / Custom / Recipe / Health.
class SourceBadge extends StatelessWidget {
  const SourceBadge({required this.source, required this.verified, super.key, this.recipe = false, this.compact = false});
  final String source;
  final bool verified;
  final bool recipe;

  /// Icon only (dense rows); the label still reaches screen readers.
  final bool compact;

  static ds.FoodOrigin originOf({required String source, required bool verified, bool recipe = false}) {
    if (recipe) return ds.FoodOrigin.recipe;
    if (verified) return ds.FoodOrigin.verified;
    return switch (source) {
      'ai_capture' || 'tempo' => ds.FoodOrigin.ai,
      'external' => ds.FoodOrigin.health,
      _ => ds.FoodOrigin.custom,
    };
  }

  @override
  Widget build(BuildContext context) => ds.SourceBadge(originOf(source: source, verified: verified, recipe: recipe), compact: compact);
}

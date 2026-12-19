import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:material_ui/material_ui.dart';

/// Forkcast palette: dark first, ember accent (not mint), violet secondary.
abstract final class FcColors {
  static const ember = Color(0xFFFF7A45);
  static const emberDeep = Color(0xFFE85D2A);
  static const violet = Color(0xFF9B8CFF);
  static const gold = Color(0xFFF2B84B);
  static const win = Color(0xFF5CC98A);
  static const draw = Color(0xFFF2B84B);
  static const loss = Color(0xFFF0616D);
  static const info = Color(0xFF64A8FF);
  static const protein = Color(0xFFFF8A65);
  static const carbs = Color(0xFF64A8FF);
  static const fat = Color(0xFFF2B84B);
  static const fiber = Color(0xFF8BD17C);

  static const bg = Color(0xFF0E1014);
  static const surface = Color(0xFF161920);
  static const surfaceHigh = Color(0xFF1E222B);
  static const outline = Color(0xFF2A2F3A);

  static Color result(MatchResult r) => switch (r) {
        MatchResult.win => win,
        MatchResult.draw => draw,
        MatchResult.loss => loss,
        MatchResult.underFueled => info,
        MatchResult.rest => violet,
        MatchResult.pending => Colors.grey,
      };
}

abstract final class FcTheme {
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: FcColors.ember,
      brightness: Brightness.dark,
    ).copyWith(
      primary: FcColors.ember,
      onPrimary: const Color(0xFF1A0E08),
      secondary: FcColors.violet,
      surface: FcColors.bg,
      surfaceContainerLowest: FcColors.bg,
      surfaceContainerLow: FcColors.surface,
      surfaceContainer: FcColors.surface,
      surfaceContainerHigh: FcColors.surfaceHigh,
      surfaceContainerHighest: const Color(0xFF262B35),
      outlineVariant: FcColors.outline,
      error: FcColors.loss,
    );
    return _base(scheme);
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: FcColors.ember).copyWith(primary: FcColors.emberDeep, secondary: const Color(0xFF6B5CE0));
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true, brightness: scheme.brightness);
    final text = base.textTheme.apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(backgroundColor: scheme.surface, surfaceTintColor: Colors.transparent, centerTitle: false, scrolledUnderElevation: 0),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6))),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primary.withValues(alpha: 0.18),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 64,
      ),
      chipTheme: base.chipTheme.copyWith(shape: const StadiumBorder(), side: BorderSide(color: scheme.outlineVariant)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(48, 52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      ),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: scheme.surfaceContainerLow, showDragHandle: true, surfaceTintColor: Colors.transparent),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant.withValues(alpha: 0.6), space: 1),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}

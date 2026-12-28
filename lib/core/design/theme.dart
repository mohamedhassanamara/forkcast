import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:forkcast/core/design/typography.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the Material theme from the Ember tokens, tuned to feel native on iOS.
abstract final class FcTheme {
  static ThemeData dark([AppSkin skin = AppSkin.ember]) => build(skin.colors(Brightness.dark));
  static ThemeData light([AppSkin skin = AppSkin.ember]) => build(skin.colors(Brightness.light));

  static ThemeData build(ForkcastColors c) {
    final scheme = ColorScheme(
      brightness: c.brightness,
      primary: c.accent,
      onPrimary: c.onAccent,
      secondary: c.accent,
      onSecondary: c.onAccent,
      error: c.loss,
      onError: c.onAccent,
      surface: c.bg,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.bg,
      surfaceContainerLow: c.surface1,
      surfaceContainer: c.surface1,
      surfaceContainerHigh: c.surface2,
      surfaceContainerHighest: c.surface2,
      outline: c.border,
      outlineVariant: c.border,
      primaryContainer: c.accentSoft,
      onPrimaryContainer: c.accent,
      secondaryContainer: c.accentSoft,
      onSecondaryContainer: c.accent,
      surfaceTint: c.bg,
      shadow: c.shadow,
      scrim: c.scrim,
      inverseSurface: c.textPrimary,
      onInverseSurface: c.bg,
    );
    final text = TextTheme(
      displayLarge: FcType.display,
      displayMedium: FcType.displaySmall,
      displaySmall: FcType.title1,
      headlineLarge: FcType.title1,
      headlineMedium: FcType.title1,
      headlineSmall: FcType.title2,
      titleLarge: FcType.title2,
      titleMedium: FcType.headline,
      titleSmall: FcType.subhead.semibold,
      bodyLarge: FcType.body,
      bodyMedium: FcType.subhead,
      bodySmall: FcType.footnote,
      labelLarge: FcType.subhead.semibold,
      labelMedium: FcType.footnote,
      labelSmall: FcType.caption,
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary, fontFamily: FcType.systemFamily);

    final base = ThemeData(colorScheme: scheme, useMaterial3: true, brightness: c.brightness, platform: TargetPlatform.iOS);
    return base.copyWith(
      extensions: [c],
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: c.surface2.withValues(alpha: 0.6),
      textTheme: text,
      primaryTextTheme: text,
      iconTheme: IconThemeData(color: c.textPrimary, size: Sizes.icon),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      }),
      appBarTheme: AppBarTheme(
        backgroundColor: c.bg,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: FcType.headline.tint(c.textPrimary),
      ),
      cardTheme: CardThemeData(color: c.surface1, elevation: 0, margin: EdgeInsets.zero, shape: const RoundedRectangleBorder(borderRadius: Radii.cardR)),
      dividerTheme: DividerThemeData(color: c.border, space: Elevation.hairline, thickness: Elevation.hairline),
      listTileTheme: ListTileThemeData(
        iconColor: c.textSecondary,
        textColor: c.textPrimary,
        titleTextStyle: FcType.body.tint(c.textPrimary),
        subtitleTextStyle: FcType.footnote.tint(c.textSecondary),
        minVerticalPadding: Space.x3,
        contentPadding: Insets.h(Space.x4),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface2,
        hintStyle: FcType.body.tint(c.textTertiary),
        labelStyle: FcType.subhead.tint(c.textSecondary),
        floatingLabelStyle: FcType.footnote.tint(c.textSecondary),
        suffixStyle: FcType.body.tint(c.textSecondary),
        border: const OutlineInputBorder(borderRadius: Radii.chipR, borderSide: BorderSide.none),
        enabledBorder: const OutlineInputBorder(borderRadius: Radii.chipR, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: Radii.chipR, borderSide: BorderSide(color: c.accent, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: Radii.chipR, borderSide: BorderSide(color: c.loss, width: 1.5)),
        contentPadding: Insets.hv(Space.x4, Space.x3 + 2),
        isDense: true,
      ),
      textSelectionTheme: TextSelectionThemeData(cursorColor: c.accent, selectionColor: c.accentSoft, selectionHandleColor: c.accent),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.onAccent,
          disabledBackgroundColor: c.surface2,
          disabledForegroundColor: c.textTertiary,
          minimumSize: const Size(Space.touch, Sizes.button),
          shape: const RoundedRectangleBorder(borderRadius: Radii.cardR),
          textStyle: FcType.headline,
          elevation: 0,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: c.accent, minimumSize: const Size(Space.touch, Space.touch), textStyle: FcType.body.semibold),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          backgroundColor: c.surface2,
          side: BorderSide.none,
          minimumSize: const Size(Space.touch, Sizes.button),
          shape: const RoundedRectangleBorder(borderRadius: Radii.cardR),
          textStyle: FcType.headline,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: c.textPrimary, minimumSize: const Size(Space.touch, Space.touch))),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.win : c.border),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        thumbIcon: const WidgetStatePropertyAll(null),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.accent,
        inactiveTrackColor: c.surface2,
        thumbColor: Colors.white,
        overlayColor: c.accentSoft,
        trackHeight: Sizes.bar,
        tickMarkShape: SliderTickMarkShape.noTickMark,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.accent, linearTrackColor: c.surface2, circularTrackColor: c.surface2),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface2,
        selectedColor: c.accentSoft,
        labelStyle: FcType.subhead.tint(c.textPrimary),
        side: BorderSide.none,
        shape: const RoundedRectangleBorder(borderRadius: Radii.chipR),
        showCheckmark: false,
        padding: Insets.hv(Space.x1, Space.x1),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface1,
        modalBackgroundColor: c.surface1,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: Radii.sheetR),
        showDragHandle: true,
        dragHandleColor: c.border,
        modalBarrierColor: Colors.black.withValues(alpha: 0.45),
        clipBehavior: Clip.antiAlias,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface1,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: Radii.cardR),
        titleTextStyle: FcType.headline.tint(c.textPrimary),
        contentTextStyle: FcType.subhead.tint(c.textSecondary),
      ),
      datePickerTheme: DatePickerThemeData(backgroundColor: c.surface1, surfaceTintColor: Colors.transparent, headerBackgroundColor: c.surface1),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface2,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: Radii.cardR),
        textStyle: FcType.body.tint(c.textPrimary),
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.textPrimary,
        contentTextStyle: FcType.subhead.tint(c.bg),
        actionTextColor: c.isDark ? ForkcastColors.light.accent : ForkcastColors.dark.accent,
        shape: const StadiumBorder(),
        insetPadding: Insets.fromLTRB(Space.x4, 0, Space.x4, Space.x3),
        elevation: 0,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: c.textPrimary, borderRadius: Radii.chipR),
        textStyle: FcType.footnote.tint(c.bg),
        waitDuration: Motion.slow,
      ),
    );
  }
}

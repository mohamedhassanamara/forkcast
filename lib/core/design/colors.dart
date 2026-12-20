import 'package:material_ui/material_ui.dart';

/// "Ember" palette. Every colour in the app comes from here.
///
/// Dark is the primary appearance; light is a full peer. Some light-mode
/// tokens are darker than the brief's starting values so text meets WCAG AA
/// (see docs/DECISIONS.md, "Ember token changes").
@immutable
class ForkcastColors extends ThemeExtension<ForkcastColors> {
  const ForkcastColors({
    required this.brightness,
    required this.bg,
    required this.surface1,
    required this.surface2,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accent,
    required this.onAccent,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.win,
    required this.draw,
    required this.loss,
    required this.warning,
    required this.verified,
    required this.ai,
    required this.scrim,
    required this.shadow,
  });

  final Brightness brightness;
  final Color bg;
  final Color surface1;
  final Color surface2;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color accent;

  /// Text and icons on a filled accent surface.
  final Color onAccent;
  final Color protein;
  final Color carbs;
  final Color fat;
  final Color fiber;
  final Color win;
  final Color draw;
  final Color loss;
  final Color warning;
  final Color verified;
  final Color ai;

  /// Behind full-screen moments and sheets.
  final Color scrim;

  /// The one soft shadow (transparent in dark mode: depth comes from surfaces).
  final Color shadow;

  bool get isDark => brightness == Brightness.dark;

  /// Accent at 14 % (dark) / 10 % (light): chips, selected backgrounds.
  Color get accentSoft => accent.withValues(alpha: isDark ? 0.14 : 0.10);

  /// Any hue as a soft fill, matching [accentSoft].
  Color soft(Color c) => c.withValues(alpha: isDark ? 0.16 : 0.11);

  /// Second lap of a ring / over-target segment.
  Color over(Color c) => Color.lerp(c, bg, 0.45)!;

  /// Track behind bars and rings.
  Color get track => surface2;

  static const dark = ForkcastColors(
    brightness: Brightness.dark,
    bg: Color(0xFF0E0D0C),
    surface1: Color(0xFF171514),
    surface2: Color(0xFF211E1C),
    border: Color(0xFF2C2825),
    textPrimary: Color(0xFFF5F2EE),
    textSecondary: Color(0xFFA39C94),
    textTertiary: Color(0xFF867D75),
    accent: Color(0xFFFF7A45),
    onAccent: Color(0xFF1A0F0A),
    protein: Color(0xFF5B9DFF),
    carbs: Color(0xFFF5C04A),
    fat: Color(0xFFC88BFF),
    fiber: Color(0xFF4FC98A),
    win: Color(0xFF3DD68C),
    draw: Color(0xFFB8AFA6),
    loss: Color(0xFFFF6B6B),
    warning: Color(0xFFFFB547),
    verified: Color(0xFF4FC98A),
    ai: Color(0xFF9AA7FF),
    scrim: Color(0xE60E0D0C),
    shadow: Color(0x00000000),
  );

  static const light = ForkcastColors(
    brightness: Brightness.light,
    bg: Color(0xFFFAF8F5),
    surface1: Color(0xFFFFFFFF),
    surface2: Color(0xFFF2EFEA),
    border: Color(0xFFE6E1DA),
    textPrimary: Color(0xFF1A1716),
    textSecondary: Color(0xFF6B635B),
    textTertiary: Color(0xFF7A7169),
    accent: Color(0xFFC84815),
    onAccent: Color(0xFFFFFFFF),
    protein: Color(0xFF2C6DE0),
    carbs: Color(0xFF956B0D),
    fat: Color(0xFF8E4FD6),
    fiber: Color(0xFF1F824F),
    win: Color(0xFF198250),
    draw: Color(0xFF79716A),
    loss: Color(0xFFD33838),
    warning: Color(0xFF9E6700),
    verified: Color(0xFF1F824F),
    ai: Color(0xFF5563D6),
    scrim: Color(0xF2FAF8F5),
    shadow: Color(0x141A1716),
  );

  /// Minerals: one cool family (teal → blue), generated from [protein].
  Color mineral(int i, int n) => HSLColor.fromColor(protein).withHue((185 + 40 * (n <= 1 ? 0 : i / (n - 1))) % 360).toColor();

  /// Vitamins: one warm family (amber → ember), generated from [carbs].
  Color vitamin(int i, int n) => HSLColor.fromColor(carbs).withHue((44 - 26 * (n <= 1 ? 0 : i / (n - 1))) % 360).toColor();

  /// Heatmap: share of target → tint of the accent (unknown is a hatch, not a colour).
  Color heat(double ratio) {
    final r = ratio.clamp(0.0, 1.0);
    return Color.lerp(surface2, accent, 0.15 + 0.85 * r)!;
  }

  @override
  ForkcastColors copyWith() => this;

  @override
  ForkcastColors lerp(ForkcastColors? other, double t) => t < 0.5 || other == null ? this : other;
}

/// Two-stop gradients per rank tier (badges, icon and celebrations only).
abstract final class RankGradients {
  static const tiers = <List<Color>>[
    [Color(0xFF9ED98A), Color(0xFF3E9B6A)], // Sprout
    [Color(0xFFE3B27A), Color(0xFF9A5B2E)], // Forager
    [Color(0xFFE7E1DA), Color(0xFF8C847C)], // Hunter
    [Color(0xFFFFD27A), Color(0xFFD98A1E)], // Chef
    [Color(0xFFD2A8FF), Color(0xFF7B4FD6)], // Alchemist
    [Color(0xFFFF9B6A), Color(0xFFD9381E)], // Titan
  ];

  static List<Color> of(int tier) => tiers[tier.clamp(0, tiers.length - 1)];

  /// Codex card tiers: bronze, silver, gold (index 1..3; 0 = locked).
  static const codex = <List<Color>>[
    [Color(0x00000000), Color(0x00000000)],
    [Color(0xFFE3B27A), Color(0xFF9A5B2E)],
    [Color(0xFFE7E1DA), Color(0xFF8C847C)],
    [Color(0xFFFFD27A), Color(0xFFD98A1E)],
  ];

  /// The brand gradient: accent → deeper warm red-orange (icon, celebrations).
  static const ember = [Color(0xFFFF8A4C), Color(0xFFD9381E)];

  /// Ink drawn on top of a rank gradient.
  static const ink = Color(0xFF1A0F0A);
  static const glyph = Color(0xFFFFF8F0);
}

extension ForkcastColorsX on BuildContext {
  ForkcastColors get fc => Theme.of(this).extension<ForkcastColors>() ?? ForkcastColors.dark;
}

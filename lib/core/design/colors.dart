import 'package:material_ui/material_ui.dart';

/// "The Table" palette: aubergine night or cream paper, with food colours.
/// Every colour in the app comes from here.
///
/// Dark is the primary appearance; light is a full peer. Every text colour
/// meets WCAG AA (test/design/contrast_test.dart).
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
    required this.water,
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
  final Color water;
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
    bg: Color(0xFF1C1416),
    surface1: Color(0xFF2A1F21),
    surface2: Color(0xFF392B2D),
    border: Color(0xFF4A383A),
    textPrimary: Color(0xFFFFF4E6),
    textSecondary: Color(0xFFD3C0B4),
    textTertiary: Color(0xFFAE9A8E),
    accent: Color(0xFFFF7D52),
    onAccent: Color(0xFF2A0E06),
    protein: Color(0xFF9DB2FF),
    carbs: Color(0xFFFFCB52),
    fat: Color(0xFFD0A6FF),
    fiber: Color(0xFF93D173),
    water: Color(0xFF7CC4F2),
    win: Color(0xFF93D173),
    draw: Color(0xFFCDBBAC),
    loss: Color(0xFFFF8FAE),
    warning: Color(0xFFFFB84D),
    verified: Color(0xFF93D173),
    ai: Color(0xFFB3BAFF),
    scrim: Color(0xE61C1416),
    shadow: Color(0x00000000),
  );

  static const light = ForkcastColors(
    brightness: Brightness.light,
    bg: Color(0xFFFFF7EC),
    surface1: Color(0xFFFFFEFB),
    surface2: Color(0xFFF7EAD9),
    border: Color(0xFFE9D9C4),
    textPrimary: Color(0xFF2A1B17),
    textSecondary: Color(0xFF67534A),
    textTertiary: Color(0xFF7B6559),
    accent: Color(0xFFC23F17),
    onAccent: Color(0xFFFFFFFF),
    protein: Color(0xFF3F5BD0),
    carbs: Color(0xFFA05A00),
    fat: Color(0xFF8647C4),
    fiber: Color(0xFF3B7522),
    water: Color(0xFF1B6494),
    win: Color(0xFF3B7522),
    draw: Color(0xFF766458),
    loss: Color(0xFFBE2A56),
    warning: Color(0xFF925A00),
    verified: Color(0xFF3B7522),
    ai: Color(0xFF5460CC),
    scrim: Color(0xF2FFF7EC),
    shadow: Color(0x00000000),
  );

  /// The ceramic of the plate and its inner well. Always light, so food looks
  /// like food in both appearances.
  Color get plate => isDark ? const Color(0xFFFFF1DE) : const Color(0xFFFFFFFF);
  Color get plateWell => isDark ? const Color(0xFFF3E0C8) : const Color(0xFFFBEFE0);

  /// Ink on the plate and other always-light art.
  static const plateInk = Color(0xFF3A2620);

  /// This palette with another accent and page tint (app themes from the shop).
  ForkcastColors themed({required Color accent, required Color onAccent, required Color bg, required Color surface1, required Color surface2, required Color border}) => ForkcastColors(
        brightness: brightness,
        bg: bg,
        surface1: surface1,
        surface2: surface2,
        border: border,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        textTertiary: textTertiary,
        accent: accent,
        onAccent: onAccent,
        protein: protein,
        carbs: carbs,
        fat: fat,
        fiber: fiber,
        water: water,
        win: win,
        draw: draw,
        loss: loss,
        warning: warning,
        verified: verified,
        ai: ai,
        scrim: bg.withValues(alpha: scrim.a),
        shadow: shadow,
      );

  /// Jar colours are ingredients, the same in light and dark. The name and
  /// share are always written next to a jar, so they carry no meaning alone.
  ///
  /// Minerals: cool, sea green to violet.
  Color mineral(int i, int n) => HSLColor.fromAHSL(1, 168 + 88 * (n <= 1 ? 0 : i / (n - 1)), .62, .56).toColor();

  /// Vitamins: warm, leaf green through lemon and orange to berry.
  Color vitamin(int i, int n) => HSLColor.fromAHSL(1, (104 - 124 * (n <= 1 ? 0 : i / (n - 1))) % 360, .74, .55).toColor();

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

/// App themes. The first is free; the rest come from the shop. A theme changes
/// the page tint and the accent, never the meaning of food colours.
enum AppSkin {
  ember('Ember'),
  orchard('Orchard'),
  figs('Fig night'),
  seaside('Seaside'),
  citrus('Citrus');

  const AppSkin(this.label);
  final String label;

  static AppSkin parse(String? s) => values.asNameMap()[s] ?? ember;

  ForkcastColors colors(Brightness b) {
    final d = b == Brightness.dark;
    final base = d ? ForkcastColors.dark : ForkcastColors.light;
    return switch (this) {
      ember => base,
      orchard => d
          ? base.themed(accent: const Color(0xFFB5D65A), onAccent: const Color(0xFF17200A), bg: const Color(0xFF151A12), surface1: const Color(0xFF20271B), surface2: const Color(0xFF2D3626), border: const Color(0xFF3D4933))
          : base.themed(accent: const Color(0xFF4C6B12), onAccent: const Color(0xFFFFFFFF), bg: const Color(0xFFF8F9EC), surface1: const Color(0xFFFEFFFA), surface2: const Color(0xFFEDF0D9), border: const Color(0xFFDBE0C2)),
      figs => d
          ? base.themed(accent: const Color(0xFFE79BE0), onAccent: const Color(0xFF2B0B2A), bg: const Color(0xFF19131F), surface1: const Color(0xFF261D2F), surface2: const Color(0xFF342940), border: const Color(0xFF463852))
          : base.themed(accent: const Color(0xFF8C3789), onAccent: const Color(0xFFFFFFFF), bg: const Color(0xFFFBF5FA), surface1: const Color(0xFFFFFDFF), surface2: const Color(0xFFF2E6F1), border: const Color(0xFFE3D2E2)),
      seaside => d
          ? base.themed(accent: const Color(0xFF7CC4F2), onAccent: const Color(0xFF04202F), bg: const Color(0xFF111821), surface1: const Color(0xFF1B2530), surface2: const Color(0xFF273341), border: const Color(0xFF364553))
          : base.themed(accent: const Color(0xFF1B6494), onAccent: const Color(0xFFFFFFFF), bg: const Color(0xFFF4F8FA), surface1: const Color(0xFFFDFEFF), surface2: const Color(0xFFE4EDF2), border: const Color(0xFFCFDDE5)),
      citrus => d
          ? base.themed(accent: const Color(0xFFFFC93C), onAccent: const Color(0xFF291C00), bg: const Color(0xFF1B170E), surface1: const Color(0xFF282216), surface2: const Color(0xFF373020), border: const Color(0xFF494030))
          : base.themed(accent: const Color(0xFF845800), onAccent: const Color(0xFFFFFFFF), bg: const Color(0xFFFFFBEA), surface1: const Color(0xFFFFFFFA), surface2: const Color(0xFFF7F0D2), border: const Color(0xFFE8DDB6)),
    };
  }
}

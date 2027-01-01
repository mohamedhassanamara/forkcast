
import 'package:material_ui/material_ui.dart';

/// Type scale (SF Pro and SF Pro Rounded from the system; no bundled font).
///
/// Styles carry no colour: they inherit it from [DefaultTextStyle] / theme,
/// or callers add one with `copyWith(color: context.fc.…)`.
abstract final class FcType {
  /// The platform's system font alias (SF Pro on iOS). Nothing is bundled.
  static const systemFamily = 'CupertinoSystemText';

  static const _tab = [FontFeature.tabularFigures()];

  /// SF Pro Rounded, part of iOS: numbers, titles and buttons.
  static const roundedFamily = '.AppleSystemUIFontRounded';

  static const hero = TextStyle(fontFamily: roundedFamily, fontSize: 68, height: 1.14, fontWeight: FontWeight.w800, letterSpacing: -2, fontFeatures: _tab);
  static const display = TextStyle(fontFamily: roundedFamily, fontSize: 48, height: 52 / 48, fontWeight: FontWeight.w800, letterSpacing: -1.2, fontFeatures: _tab);
  static const displaySmall = TextStyle(fontFamily: roundedFamily, fontSize: 36, height: 42 / 36, fontWeight: FontWeight.w800, letterSpacing: -0.8, fontFeatures: _tab);
  static const title1 = TextStyle(fontFamily: roundedFamily, fontSize: 28, height: 34 / 28, fontWeight: FontWeight.w800, letterSpacing: -0.5);
  static const title2 = TextStyle(fontFamily: roundedFamily, fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700, letterSpacing: -0.3);
  static const headline = TextStyle(fontFamily: roundedFamily, fontSize: 17, height: 22 / 17, fontWeight: FontWeight.w700, letterSpacing: -0.2);
  static const body = TextStyle(fontFamily: systemFamily, fontSize: 17, height: 22 / 17, fontWeight: FontWeight.w400, letterSpacing: -0.2);
  static const callout = TextStyle(fontFamily: systemFamily, fontSize: 16, height: 21 / 16, fontWeight: FontWeight.w400, letterSpacing: -0.15);
  static const subhead = TextStyle(fontFamily: systemFamily, fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w400, letterSpacing: -0.1);
  static const footnote = TextStyle(fontFamily: systemFamily, fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400);
  static const caption = TextStyle(fontFamily: systemFamily, fontSize: 13, height: 17 / 13, fontWeight: FontWeight.w400);

  /// Tab bar labels.
  static const tabLabel = TextStyle(fontFamily: roundedFamily, fontSize: 11, height: 13 / 11, fontWeight: FontWeight.w700);

  /// Monospace for prompts and JSON (Menlo on iOS, the system's own on Android; nothing bundled).
  static const mono = TextStyle(fontFamily: 'Menlo', fontFamilyFallback: ['monospace'], fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400);

  /// Small caps-like overline for section labels.
  static const overline = TextStyle(fontFamily: systemFamily, fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w600, letterSpacing: 0.2);
}

extension FcTextStyleX on TextStyle {
  /// Tabular figures: numbers that don't jiggle while counting.
  TextStyle get tabular => copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
  TextStyle get semibold => copyWith(fontWeight: FontWeight.w600);
  TextStyle get bold => copyWith(fontWeight: FontWeight.w700);
  TextStyle tint(Color c) => copyWith(color: c);
}

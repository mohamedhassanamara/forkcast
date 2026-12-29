import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/core/design/colors.dart';
import 'package:material_ui/material_ui.dart';

double _lum(Color c) {
  double ch(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final la = _lum(a);
  final lb = _lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final (name, c) in [for (final s in AppSkin.values) for (final b in Brightness.values) ('${s.name} ${b.name}', s.colors(b))]) {
    group('$name tokens meet WCAG AA', () {
      final text = {
        'textPrimary': c.textPrimary,
        'textSecondary': c.textSecondary,
        'textTertiary': c.textTertiary,
        'accent': c.accent,
        'protein': c.protein,
        'carbs': c.carbs,
        'fat': c.fat,
        'fiber': c.fiber,
        'water': c.water,
        'win': c.win,
        'draw': c.draw,
        'loss': c.loss,
        'warning': c.warning,
        'verified': c.verified,
        'ai': c.ai,
      };
      // Text on the app background and on cards: 4.5:1.
      for (final bg in {'bg': c.bg, 'surface1': c.surface1}.entries) {
        for (final fg in text.entries) {
          test('${fg.key} on ${bg.key} ≥ 4.5', () => expect(contrast(fg.value, bg.value), greaterThanOrEqualTo(4.5)));
        }
      }
      // Inputs / nested surfaces: primary & secondary text 4.5, the rest 3:1.
      for (final fg in text.entries) {
        final min = fg.key == 'textPrimary' || fg.key == 'textSecondary' ? 4.5 : 3.0;
        test('${fg.key} on surface2 ≥ $min', () => expect(contrast(fg.value, c.surface2), greaterThanOrEqualTo(min)));
      }
      test('onAccent on accent ≥ 4.5 (button labels)', () => expect(contrast(c.onAccent, c.accent), greaterThanOrEqualTo(4.5)));
      // UI graphics (bars, rings) against their track: 3:1 for key hues.
      for (final fg in ['accent', 'protein', 'fat', 'win', 'loss'].map((k) => MapEntry(k, text[k]!))) {
        test('${fg.key} vs track ≥ 3', () => expect(contrast(fg.value, c.track), greaterThanOrEqualTo(3.0)));
      }
    });
  }
}

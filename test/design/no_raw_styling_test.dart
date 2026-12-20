import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Screens may not contain raw colours, font sizes, radii, durations, paddings
/// or Material icons: every visual value comes from lib/core/design.
void main() {
  final rules = <String, RegExp>{
    'raw Color(0x…)': RegExp(r'Color\(0x'),
    'Colors.* (except transparent)': RegExp(r'\bColors\.(?!transparent\b)\w+'),
    'Material Icons.*': RegExp(r'\bIcons\.\w+'),
    'raw EdgeInsets numbers': RegExp(r'EdgeInsets(Directional)?\.\w+\([^)]*\d'),
    'raw fontSize': RegExp(r'fontSize:\s*\d'),
    'raw BorderRadius.circular(n)': RegExp(r'BorderRadius\.circular\(\s*\d'),
    'raw Radius.circular(n)': RegExp(r'Radius\.circular\(\s*\d'),
    'raw Duration(…)': RegExp(r'\bDuration\(\s*(milliseconds|seconds|microseconds):\s*\d'),
    'old theme import': RegExp('core/(theme|widgets/)'),
  };

  test('lib/features has no raw styling', () {
    final offenders = <String>[];
    for (final f in Directory('lib/features').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        for (final r in rules.entries) {
          if (r.value.hasMatch(line)) offenders.add('${f.path}:${i + 1}  [${r.key}]  ${line.trim()}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('the old palette is gone from the codebase', () {
    final old = RegExp('FcColors|0xFF0E1014|0xFF161920|0xFF9B8CFF');
    final hits = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart')))
        if (old.hasMatch(f.readAsStringSync())) f.path,
    ];
    expect(hits, isEmpty);
  });
}

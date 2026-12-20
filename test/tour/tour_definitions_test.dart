import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/features/tour/tour_content.dart';
import 'package:forkcast/features/tour/tour_models.dart';
import 'package:forkcast/l10n/gen/app_localizations_en.dart';
import 'package:forkcast/l10n/gen/app_localizations_fr.dart';

void main() {
  final steps = [for (final t in Tours.all) ...t.steps];

  test('every tour is in the hub once, in TourId order', () {
    expect(Tours.all.map((t) => t.id), TourId.values);
  });

  test('step ids are unique across all tours', () {
    final ids = steps.map((s) => s.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('every route a step uses is one the overlay can open', () {
    final src = File('lib/features/tour/tour_overlay.dart').readAsStringSync();
    for (final r in TourRoute.values) {
      expect(src, contains('case TourRoute.${r.name}:'), reason: '${r.name} has no navigation');
    }
  });

  test('every target is anchored somewhere in lib/', () {
    final src = [
      for (final f in Directory('lib/features').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && !f.path.contains('/tour/')) f.readAsStringSync(),
    ].join('\n');
    final anchored = RegExp(r'TourTarget\.(\w+)').allMatches(src).map((m) => m[1]).toSet();
    for (final t in TourTarget.values) {
      expect(anchored, contains(t.name), reason: '${t.name} is never wrapped in a TourAnchor');
    }
    for (final s in steps) {
      if (s.target != null) expect(TourTarget.values, contains(s.target));
    }
  });

  test('help topics point at real steps', () {
    for (final h in TourHelpTopic.values) {
      expect(Tours.byId(h.tour).indexOf(h.stepId), isNonNegative, reason: h.name);
    }
  });

  test('resume goes back to a checkpoint', () {
    final e = Tours.essentials;
    expect(e.resumeIndex(e.indexOf('ess.addIt')), e.indexOf('ess.add'));
    expect(e.resumeIndex(e.indexOf('ess.reveal')), e.indexOf('ess.close'));
    expect(e.resumeIndex(e.indexOf('ess.ring')), e.indexOf('ess.ring'));
  });

  for (final (name, l) in [('en', AppLocalizationsEn()), ('fr', AppLocalizationsFr())]) {
    test('copy rules ($name): titles ≤ 5 words, bodies ≤ 2 sentences', () {
      for (final s in steps) {
        final title = s.title(l);
        final body = s.body(l);
        expect(title.trim().split(RegExp(r'\s+')).length, lessThanOrEqualTo(5), reason: '${s.id}: "$title"');
        final sentences = RegExp(r'[.!?](\s|$)').allMatches(body.trim()).length;
        expect(sentences, inInclusiveRange(1, 2), reason: '${s.id}: "$body"');
      }
    });
  }

  test('English and French ARB files have the same keys', () {
    Set<String> keys(String p) => (jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>).keys.where((k) => !k.startsWith('@')).toSet();
    expect(keys('lib/l10n/app_fr.arb'), keys('lib/l10n/app_en.arb'));
  });
}

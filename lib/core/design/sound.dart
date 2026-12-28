import 'dart:async';

import 'package:flutter/services.dart';

/// Every sound in the app. Synthesised by tool/make_sounds.py, played by a
/// small native player in the "ambient" audio session: it follows the Silent
/// switch and never interrupts music.
enum Sfx {
  /// A food put on the plate.
  plate,

  /// Small wooden tick: detents, selections that matter.
  tick,

  /// Saved.
  chime,

  /// Cloche knocks before lifting.
  rattle,

  /// The dome comes off.
  lift,
  win,
  draw,
  soft,

  /// Rank up, boss defeated.
  fanfare,

  /// Glass lid on a jar.
  lid,

  /// Something breaks off the boss.
  crack,
  coin,
}

abstract final class Sounds {
  static const _channel = MethodChannel('forkcast/sound');
  static bool enabled = true;

  static void play(Sfx s, {double volume = 1}) {
    if (!enabled) return;
    unawaited(_play(s, volume));
  }

  static Future<void> _play(Sfx s, double volume) async {
    try {
      await _channel.invokeMethod<void>('play', {'name': s.name, 'volume': volume});
    } on Object {
      // No player (tests, other platforms): silence is fine.
    }
  }
}

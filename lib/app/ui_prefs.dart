import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/domain/companion/companion.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// Display choices: theme, Fig, sound. Kept in a small file, not the
/// database: losing them costs a tap, never data.
@immutable
class UiPrefs {
  const UiPrefs({
    this.themeMode = ThemeMode.system,
    this.skin = AppSkin.ember,
    this.outfit = FigOutfit.none,
    this.frame = MedalFrame.plain,
    this.companion = true,
    this.sound = true,
    this.said = const {},
  });

  factory UiPrefs.fromJson(Map<String, dynamic> j) => UiPrefs(
        themeMode: ThemeMode.values.asNameMap()[j['themeMode']] ?? ThemeMode.system,
        skin: AppSkin.parse(j['skin'] as String?),
        outfit: FigOutfit.parse(j['outfit'] as String?),
        frame: MedalFrame.values.asNameMap()[j['frame']] ?? MedalFrame.plain,
        companion: j['companion'] as bool? ?? true,
        sound: j['sound'] as bool? ?? true,
        said: {for (final e in ((j['said'] as Map<String, dynamic>?) ?? const {}).entries) e.key: (e.value as num).toInt()},
      );

  final ThemeMode themeMode;
  final AppSkin skin;
  final FigOutfit outfit;
  final MedalFrame frame;

  /// Fig speaks and appears on screens.
  final bool companion;
  final bool sound;

  /// Fig's lines and the day each was last said.
  final Map<String, int> said;

  UiPrefs copyWith({ThemeMode? themeMode, AppSkin? skin, FigOutfit? outfit, MedalFrame? frame, bool? companion, bool? sound, Map<String, int>? said}) => UiPrefs(
        themeMode: themeMode ?? this.themeMode,
        skin: skin ?? this.skin,
        outfit: outfit ?? this.outfit,
        frame: frame ?? this.frame,
        companion: companion ?? this.companion,
        sound: sound ?? this.sound,
        said: said ?? this.said,
      );

  Map<String, Object?> toJson() => {
        'themeMode': themeMode.name,
        'skin': skin.name,
        'outfit': outfit.name,
        'frame': frame.name,
        'companion': companion,
        'sound': sound,
        'said': said,
      };
}

class UiPrefsNotifier extends Notifier<UiPrefs> {
  static const _file = 'ui_prefs.json';

  /// Changes wait for this, so a quick tap never writes defaults over what was
  /// saved.
  late Future<void> _loaded;

  @override
  UiPrefs build() {
    unawaited(_loaded = _load());
    return const UiPrefs();
  }

  Future<File?> _path() async {
    try {
      return File('${(await getApplicationSupportDirectory()).path}/$_file');
    } on Object {
      return null; // Tests / platforms without path_provider.
    }
  }

  Future<void> _load() async {
    final f = await _path();
    if (f == null || !f.existsSync()) return;
    try {
      state = UiPrefs.fromJson(jsonDecode(await f.readAsString()) as Map<String, dynamic>);
      Sounds.enabled = state.sound;
    } on Object {
      // Corrupt prefs: keep the defaults.
    }
  }

  Future<void> _save() async {
    final f = await _path();
    if (f == null) return;
    try {
      await f.parent.create(recursive: true);
      await f.writeAsString(jsonEncode(state.toJson()));
    } on Object {
      // Not fatal: the choice still applies for this session.
    }
  }

  Future<void> change(UiPrefs Function(UiPrefs) f) async {
    await _loaded;
    state = f(state);
    Sounds.enabled = state.sound;
    await _save();
  }

  /// Fig's sentence for [s] today, or null when muted or out of new ones.
  FigLine? line(FigSituation s, DateTime today, {bool fresh = false}) =>
      state.companion ? Companion.pick(s, recent: state.said, today: dayOf(today), fresh: fresh) : null;

  /// Remember that [l] was shown.
  void remember(FigLine l, DateTime today) {
    final key = dateKey(today);
    if (state.said[l.id] == key) return;
    unawaited(change((p) => p.copyWith(said: Companion.prune({...p.said, l.id: key}, dayOf(today)))));
  }
}

final uiPrefsProvider = NotifierProvider<UiPrefsNotifier, UiPrefs>(UiPrefsNotifier.new);

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// Light / dark / system, persisted in a small UI-preferences file (not the
/// database: this is a display choice, and the schema stays untouched).
class AppearanceNotifier extends Notifier<ThemeMode> {
  static const _file = 'ui_prefs.json';

  @override
  ThemeMode build() {
    unawaited(_load());
    return ThemeMode.system;
  }

  Future<File?> _path() async {
    try {
      final dir = await getApplicationSupportDirectory();
      return File('${dir.path}/$_file');
    } on Object {
      return null; // Tests / platforms without path_provider.
    }
  }

  Future<void> _load() async {
    final f = await _path();
    if (f == null || !f.existsSync()) return;
    try {
      final json = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      state = ThemeMode.values.asNameMap()[json['themeMode']] ?? ThemeMode.system;
    } on Object {
      // Corrupt prefs: keep the default.
    }
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    final f = await _path();
    if (f == null) return;
    try {
      await f.parent.create(recursive: true);
      await f.writeAsString(jsonEncode({'themeMode': mode.name}));
    } on Object {
      // Not fatal: the choice still applies for this session.
    }
  }
}

final appearanceProvider = NotifierProvider<AppearanceNotifier, ThemeMode>(AppearanceNotifier.new);

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';

/// The app's side of the widgets and the share sheet. This base class does
/// nothing: tests and the guided tour's sandbox must never touch the real ones.
class SystemBridge {
  const SystemBridge();

  /// Shows [d] on the Home and Lock Screen; null empties the widgets.
  Future<void> publish(Dashboard? d) async {}

  /// What arrived from outside since the last call: a widget link ("log",
  /// "paste") or a shared reply. Handed over once.
  Future<({String? link, String? shared})> take() async => (link: null, shared: null);

  /// Called when something arrives while the app is already in front.
  void onArrival(void Function()? listener) {}

  /// The day as the widgets read it (see ios/Shared/DaySnapshot.swift).
  static Map<String, Object?> snapshot(Dashboard d) => {
        'day': dateKey(d.today),
        'target': d.kcalTarget.roundToDouble(),
        'eaten': d.summary.kcal.roundToDouble(),
        'protein': d.summary.protein.roundToDouble(),
        'proteinTarget': d.targets.proteinG.roundToDouble(),
        'line': line(d),
        'closed': d.dayClosed,
      };

  static String line(Dashboard d) {
    if (d.restDay) return 'Rest day';
    // The Home Screen is seen by others: a lost day is just a closed one.
    if (d.dayClosed) {
      return switch (MatchResult.values.asNameMap()[d.status?.matchResult]) {
        MatchResult.win => 'Today was a win',
        MatchResult.draw => 'Today was a draw',
        _ => 'Day closed',
      };
    }
    if (d.summary.entries.isEmpty) return 'A fresh plate';
    return switch (d.projection.projected) {
      MatchResult.win => 'On course for a win',
      MatchResult.draw => 'On course for a draw',
      MatchResult.loss => 'Over today, keep logging',
      _ => 'Plenty of day left',
    };
  }
}

/// Talks to SystemInbox (iOS) or MainActivity (Android, which has no widgets yet).
class NativeSystemBridge extends SystemBridge {
  const NativeSystemBridge();
  static const _channel = MethodChannel('forkcast/system');

  @override
  Future<void> publish(Dashboard? d) => d == null ? _channel.invokeMethod<void>('clear') : _channel.invokeMethod<void>('publish', jsonEncode(SystemBridge.snapshot(d)));

  @override
  Future<({String? link, String? shared})> take() async {
    final m = await _channel.invokeMapMethod<String, Object?>('take');
    return (link: m?['link'] as String?, shared: m?['shared'] as String?);
  }

  @override
  void onArrival(void Function()? listener) => _channel.setMethodCallHandler(listener == null ? null : (_) async => listener());
}

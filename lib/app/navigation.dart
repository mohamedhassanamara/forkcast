import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/domain/entities/enums.dart';

enum AppTab { today, log, progress, game, settings }

class TabNotifier extends Notifier<AppTab> {
  @override
  AppTab build() => AppTab.today;
  // ignore: use_setters_to_change_properties
  void go(AppTab t) => state = t;
}

final tabProvider = NotifierProvider<TabNotifier, AppTab>(TabNotifier.new);

/// Log screen context: which day and meal slot new entries go to.
class LogTarget {
  const LogTarget(this.day, this.slot);
  final DateTime day;
  final MealSlot slot;
}

class LogTargetNotifier extends Notifier<LogTarget?> {
  @override
  LogTarget? build() => null;
  // ignore: use_setters_to_change_properties
  void set(LogTarget? t) => state = t;
}

final logTargetProvider = NotifierProvider<LogTargetNotifier, LogTarget?>(LogTargetNotifier.new);

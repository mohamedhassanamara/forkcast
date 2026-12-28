import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/domain/entities/enums.dart';

enum AppTab { today, pantry, progress, game }

class TabNotifier extends Notifier<AppTab> {
  @override
  AppTab build() => AppTab.today;
  // ignore: use_setters_to_change_properties
  void go(AppTab t) => state = t;
}

final tabProvider = NotifierProvider<TabNotifier, AppTab>(TabNotifier.new);

/// Which day and meal new entries go to.
class LogTarget {
  const LogTarget(this.day, this.slot);
  final DateTime day;
  final MealSlot slot;
}

import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/walk_planner.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:meta/meta.dart';

enum ReminderType {
  weighIn(1, 'Morning weigh-in'),
  meal(2, 'Meal logging'),
  walk(3, 'Walk quests'),
  closeDay(4, 'Close your day'),
  checkIn(5, 'Weekly check-in'),
  water(6, 'Water');

  const ReminderType(this.code, this.label);
  final int code;
  final String label;
}

@immutable
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.type,
    required this.at,
    required this.title,
    required this.body,
    required this.payload,
  });

  /// Stable per type, date and index: re-planning is idempotent.
  final int id;
  final ReminderType type;
  final DateTime at;
  final String title;
  final String body;

  /// Deep link, e.g. `log?slot=lunch`, `quest?id=...`.
  final String payload;

  @override
  bool operator ==(Object other) =>
      other is PlannedNotification && other.id == id && other.at == at && other.title == title && other.body == body;

  @override
  int get hashCode => Object.hash(id, at, title, body);
}

class ReminderPlannerInput {
  const ReminderPlannerInput({
    required this.day,
    required this.now,
    required this.wakeMinute,
    required this.sleepMinute,
    required this.quietStart,
    required this.quietEnd,
    required this.typicalMealTimes,
    required this.loggedSlots,
    required this.weighedIn,
    required this.dayClosed,
    required this.walks,
    required this.isCheckInDay,
    this.enabled = const {},
    this.consecutiveIgnores = const {},
    this.maxPerDay = 6,
    this.water,
  });

  final DateTime day;
  final DateTime now;
  final int wakeMinute;
  final int sleepMinute;
  final int quietStart;
  final int quietEnd;
  final Map<MealSlot, int> typicalMealTimes;
  final Set<MealSlot> loggedSlots;
  final bool weighedIn;
  final bool dayClosed;
  final List<({String questId, WalkPlan plan})> walks;
  final bool isCheckInDay;

  /// Per-type toggle; missing means enabled.
  final Map<ReminderType, bool> enabled;

  /// Ignored-in-a-row counts per type, for adaptive frequency.
  final Map<ReminderType, int> consecutiveIgnores;

  /// Daily cap for everything except water, which has its own rhythm.
  final int maxPerDay;

  /// Null: no water reminders (target reached).
  final ({DateTime? lastDrink, int everyMinutes})? water;
}

class ReminderPlan {
  const ReminderPlan(this.notifications, this.adaptations);
  final List<PlannedNotification> notifications;

  /// Human-readable notes on reduced reminder types (shown in Settings).
  final Map<ReminderType, String> adaptations;
}

abstract final class ReminderPlanner {
  static const ignoreThreshold = 5;

  /// Water reminders per day at most (ids leave room for ten).
  static const maxWater = 10;

  static String _hours(int minutes) {
    final h = minutes ~/ 60;
    final half = minutes % 60 >= 30 ? '½' : '';
    return '$h$half ${h == 1 && half.isEmpty ? 'hour' : 'hours'}';
  }

  /// yyMMdd * 100 + type * 10 + index (fits in 32 bits).
  static int stableId(DateTime day, ReminderType type, int index) {
    final yymmdd = (day.year % 100) * 10000 + day.month * 100 + day.day;
    return yymmdd * 100 + type.code * 10 + index;
  }

  static ReminderPlan plan(ReminderPlannerInput i) {
    final day = dayOf(i.day);
    final adaptations = <ReminderType, String>{};
    bool on(ReminderType t) {
      if (i.enabled[t] == false) return false;
      final ignores = i.consecutiveIgnores[t] ?? 0;
      if (ignores >= ignoreThreshold) {
        adaptations[t] = 'You skipped the last $ignores ${t.label.toLowerCase()} reminders, so they now come every other day.';
        // Every other day.
        return daysBetween(DateTime(2000), day).isEven;
      }
      return true;
    }

    final list = <(int priority, PlannedNotification n)>[];
    void add(int priority, ReminderType t, int index, int minute, String title, String body, String payload) {
      final at = atMinute(day, minute);
      list.add((
        priority,
        PlannedNotification(id: stableId(day, t, index), type: t, at: at, title: title, body: body, payload: payload),
      ));
    }

    if (on(ReminderType.weighIn) && !i.weighedIn) {
      add(90, ReminderType.weighIn, 0, i.wakeMinute + 15, 'Morning weigh-in', 'Step on the scale before breakfast. The trend does the rest.', 'weight');
    }
    if (on(ReminderType.meal)) {
      var idx = 0;
      for (final slot in [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner]) {
        idx++;
        if (i.loggedSlots.contains(slot)) continue;
        final t = (i.typicalMealTimes[slot] ?? slot.defaultMinuteOfDay) + 45;
        add(80 - idx, ReminderType.meal, idx, t, 'Log your ${slot.label.toLowerCase()}?', 'Snap it, paste the capture, done in 20 seconds.', 'log?slot=${slot.name}');
      }
    }
    if (on(ReminderType.walk)) {
      var idx = 0;
      for (final w in i.walks) {
        add(70 - idx, ReminderType.walk, idx, minuteOfDay(w.plan.start), 'Walk quest is live', '${w.plan.minutes} minutes now. ${w.plan.reason}', 'quest?id=${w.questId}');
        idx++;
      }
    }
    if (on(ReminderType.closeDay) && !i.dayClosed) {
      // A bedtime of 00:30 belongs to the following night.
      final bed = i.sleepMinute <= i.wakeMinute ? i.sleepMinute + 24 * 60 : i.sleepMinute;
      final m = math.min(21 * 60 + 30, bed - 90);
      add(60, ReminderType.closeDay, 0, m, 'Close your day', 'Log anything missing and see today’s match result.', 'today?close=1');
    }
    if (on(ReminderType.checkIn) && i.isCheckInDay) {
      add(85, ReminderType.checkIn, 0, i.wakeMinute + 60, 'Weekly check-in', 'Your weekly verdict and next week’s plan are ready.', 'review');
    }

    // Water does not fade when ignored: the user chose how long is too long.
    final water = i.water;
    if (water != null && i.enabled[ReminderType.water] != false) {
      final wake = atMinute(day, i.wakeMinute);
      final last = water.lastDrink;
      final drank = last != null && sameDay(last, day);
      final from = drank && last.isAfter(wake) ? last : wake;
      final bed = i.sleepMinute <= i.wakeMinute ? i.sleepMinute + 24 * 60 : i.sleepMinute;
      for (var k = 1; k <= maxWater; k++) {
        final gap = water.everyMinutes * k;
        final m = minuteOfDay(from) + gap;
        // Nothing in the last hour before bed.
        if (m > math.min(bed - 60, 24 * 60 - 1)) break;
        add(0, ReminderType.water, k - 1, m, 'Time for some water', drank ? 'Your last glass was ${_hours(gap)} ago.' : 'Nothing logged yet today. A glass now is a good start.', 'water');
      }
    }

    final filtered = list.where((e) {
      final m = minuteOfDay(e.$2.at);
      if (!e.$2.at.isAfter(i.now)) return false;
      if (!sameDay(e.$2.at, day)) return false;
      return !inWindow(m, i.quietStart, i.quietEnd);
    }).toList()
      ..sort((a, b) => b.$1.compareTo(a.$1));
    bool isWater((int, PlannedNotification) e) => e.$2.type == ReminderType.water;
    final kept = [...filtered.whereNot(isWater).take(i.maxPerDay), ...filtered.where(isWater)].map((e) => e.$2).toList()..sort((a, b) => a.at.compareTo(b.at));
    return ReminderPlan(kept, adaptations);
  }
}

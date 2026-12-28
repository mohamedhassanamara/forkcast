enum Sex { male, female }

enum ActivityLevel {
  sedentary(1.2, 'Sedentary', 'Desk job, little exercise'),
  light(1.375, 'Lightly active', 'Exercise 1 to 3 days a week'),
  moderate(1.55, 'Moderately active', 'Training 3 to 5 days a week'),
  high(1.725, 'Very active', 'Hard training 6 or 7 days a week'),
  extreme(1.9, 'Extremely active', 'A physical job plus training');

  const ActivityLevel(this.factor, this.label, this.description);
  final double factor;
  final String label;
  final String description;
}

enum GoalType {
  lose('Lose'),
  maintain('Maintain'),
  gain('Gain');

  const GoalType(this.label);
  final String label;
}

enum MealSlot {
  breakfast('Breakfast', 8 * 60),
  lunch('Lunch', 13 * 60),
  dinner('Dinner', 19 * 60 + 30),
  snack('Snack', 16 * 60);

  const MealSlot(this.label, this.defaultMinuteOfDay);
  final String label;

  /// Default typical time used before any logs exist.
  final int defaultMinuteOfDay;

  static MealSlot? tryParse(String? s) {
    if (s == null) return null;
    final v = s.trim().toLowerCase();
    for (final m in MealSlot.values) {
      if (m.name == v) return m;
    }
    if (v.contains('break')) return MealSlot.breakfast;
    if (v.contains('lunch')) return MealSlot.lunch;
    if (v.contains('dinner') || v.contains('supper')) return MealSlot.dinner;
    if (v.contains('snack')) return MealSlot.snack;
    return null;
  }

  /// Guess a slot from the time of day.
  static MealSlot fromTime(DateTime t) {
    final m = t.hour * 60 + t.minute;
    if (m < 4 * 60) return MealSlot.snack; // a late night, not an early breakfast
    if (m < 10 * 60 + 30) return MealSlot.breakfast;
    if (m < 15 * 60) return MealSlot.lunch;
    if (m < 17 * 60 + 30) return MealSlot.snack;
    return MealSlot.dinner;
  }
}

enum FoodSource { usda, ciqual, custom, aiCapture, tempo, external }

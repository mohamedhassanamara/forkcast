import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/domain/engine/target_story.dart';

PlanPoint p(int day, double target, double tdee, {double trend = 0, double floor = 1500}) =>
    PlanPoint(day: DateTime(2026, 12, day), target: target, tdee: tdee, floor: floor, data: 'd$day', trendKcal: trend);

void main() {
  test('names more energy use as the cause, newest change first', () {
    final c = TargetStory.changes([p(1, 2000, 2500), p(8, 2060, 2560), p(15, 2100, 2600)]);
    expect(c.map((x) => (x.from, x.to)), [(2060.0, 2100.0), (2000.0, 2060.0)]);
    expect(c.last.why, 'Your body now uses about 60 kcal a day more than a week ago.');
    expect(c.last.data, 'd8');
  });
  test('ignores rounding but not a slow creep', () {
    expect(TargetStory.changes([p(1, 2000, 2500), p(8, 2006, 2506)]), isEmpty);
    expect(TargetStory.changes([p(1, 2000, 2500), p(8, 2006, 2506), p(15, 2012, 2512)]), hasLength(1));
  });
  test('says when the floor stopped the cut', () {
    expect(TargetStory.changes([p(1, 1600, 2100), p(8, 1500, 1900)]).single.why, contains('least your body should get'));
  });
  test('says when the trend, not the burn, moved it', () {
    expect(TargetStory.changes([p(1, 2000, 2500), p(8, 1900, 2500, trend: -100)]).single.why, contains('slower than your plan'));
  });
  test('says when the minimum itself moved, instead of blaming the person', () {
    expect(TargetStory.changes([p(1, 2050, 2100, floor: 2044), p(8, 2060, 2095, floor: 2051)]).single.why, contains('minimum moved up'));
  });
  test('falls back to a changed plan', () {
    expect(TargetStory.changes([p(1, 2000, 2500), p(8, 2400, 2500)]).single.why, 'Your goal or your details changed.');
  });
  test('nothing to say without history', () => expect(TargetStory.changes([]), isEmpty));
}

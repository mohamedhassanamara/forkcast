import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/features/tour/tour_controller.dart';
import 'package:forkcast/features/tour/tour_models.dart';

TourStep _s(String id, {TourAdvance advance = const TapNext(), TourTarget? target}) =>
    TourStep(id: id, route: TourRoute.today, target: target, title: (_) => id, body: (_) => id, advance: advance);

final _tour = TourDef(
  id: TourId.essentials,
  icon: FcIcons.sparkle,
  minutes: 1,
  name: (_) => 't',
  summary: (_) => 's',
  steps: [
    _s('a'),
    _s('b', advance: const TapTarget(), target: TourTarget.todayAddFood),
    _s('c', advance: const WaitFor(TourEvent.foodLogged), target: TourTarget.addButton),
    _s('d'),
  ],
);

void main() {
  test('next, back, and finish on the last step', () {
    final steps = <int>[];
    final c = TourController(_tour, onStep: steps.add);
    expect(c.isFirst, isTrue);
    c.back(); // no-op on the first step
    expect(c.index, 0);
    c.next();
    expect(c.step.id, 'b');
    c.back();
    expect(c.step.id, 'a');
    expect(c.wentBack, isTrue);
    expect(steps, [1, 0]);
    c
      ..next()
      ..targetTapped(TourTarget.todayAddFood)
      ..event(TourEvent.foodLogged)
      ..next();
    expect(c.status, TourStatus.finished);
  });

  test('user-driven steps ignore Next-only input and the wrong target/event', () {
    final c = TourController(_tour, startAt: 1);
    expect(c.canTapNext, isFalse);
    c.targetTapped(TourTarget.todayPaste);
    expect(c.step.id, 'b');
    c.event(TourEvent.foodLogged);
    expect(c.step.id, 'b');
    c.targetTapped(TourTarget.todayAddFood);
    expect(c.step.id, 'c');
    c.event(TourEvent.dayClosed);
    expect(c.step.id, 'c');
    c.event(TourEvent.foodLogged);
    expect(c.step.id, 'd');
  });

  test('a missing target falls back to a centred card with Next', () {
    final c = TourController(_tour, startAt: 1);
    expect(c.canTapNext, isFalse);
    c.targetMissing();
    expect(c.fallback, isTrue);
    expect(c.canTapNext, isTrue);
    c.next();
    expect(c.fallback, isFalse);
    expect(c.step.id, 'c');
  });

  test('skip ends the tour and stops reacting', () {
    final c = TourController(_tour)..skip();
    expect(c.status, TourStatus.skipped);
    c.next();
    expect(c.index, 0);
  });

  test('resume starts at the saved step, clamped', () {
    expect(TourController(_tour, startAt: 3).step.id, 'd');
    expect(TourController(_tour, startAt: 99).step.id, 'd');
  });
}

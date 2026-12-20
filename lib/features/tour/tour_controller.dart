import 'package:flutter/foundation.dart';
import 'package:forkcast/features/tour/tour_models.dart';

enum TourStatus { running, finished, skipped }

/// The tour state machine: which step is showing and how it moves on.
/// Pure Dart; the sandbox host drives navigation and listens for changes.
class TourController extends ChangeNotifier {
  TourController(this.tour, {int startAt = 0, this.onStep}) : _index = startAt.clamp(0, tour.steps.length - 1);

  final TourDef tour;

  /// Called with the new index after every move (for resume).
  final void Function(int index)? onStep;

  int _index;
  TourStatus _status = TourStatus.running;
  bool _fallback = false;
  bool _wentBack = false;

  int get index => _index;
  TourStep get step => tour.steps[_index];
  int get total => tour.steps.length;
  TourStatus get status => _status;
  bool get isRunning => _status == TourStatus.running;
  bool get isFirst => _index == 0;
  bool get isLast => _index == total - 1;

  /// The step's target could not be found: it shows as a centred card.
  bool get fallback => _fallback;

  /// The last move was Back (the host re-opens the step's screen).
  bool get wentBack => _wentBack;

  /// Next is offered for TapNext steps, and for any step whose target went
  /// missing, so the tour can never get stuck.
  bool get canTapNext => step.advance is TapNext || _fallback;

  void next() {
    if (!isRunning) return;
    if (isLast) return finish();
    _go(_index + 1, back: false);
  }

  void back() {
    if (!isRunning || isFirst) return;
    _go(_index - 1, back: true);
  }

  void skip() {
    if (!isRunning) return;
    _status = TourStatus.skipped;
    notifyListeners();
  }

  void finish() {
    if (!isRunning) return;
    _status = TourStatus.finished;
    notifyListeners();
  }

  /// The user tapped [target] inside the spotlight.
  void targetTapped(TourTarget target) {
    if (isRunning && step.advance is TapTarget && step.target == target) next();
  }

  /// Something happened in the app.
  void event(TourEvent e) {
    final a = step.advance;
    if (isRunning && a is WaitFor && a.event == e) next();
  }

  /// The host gave up looking for the target.
  void targetMissing() {
    if (_fallback || !isRunning) return;
    _fallback = true;
    debugPrint('Tour: target ${step.target} for step ${step.id} not found; showing a centred card.');
    notifyListeners();
  }

  void _go(int i, {required bool back}) {
    _index = i;
    _fallback = false;
    _wentBack = back;
    onStep?.call(i);
    notifyListeners();
  }
}

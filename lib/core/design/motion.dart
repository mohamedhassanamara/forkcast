import 'dart:async';

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Every duration and curve in the app.
abstract final class Motion {
  static const fast = Duration(milliseconds: 150);
  static const base = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 400);
  static const celebrate = Duration(milliseconds: 900);

  /// A food put down on the plate: fall, squash, settle.
  static const drop = Duration(milliseconds: 620);

  /// Rims, jars and bars filling.
  static const pour = Duration(milliseconds: 800);

  /// Between foods when a whole meal sets itself.
  static const serve = Duration(milliseconds: 170);

  /// How long a full celebration may run before it rests.
  static const show = Duration(milliseconds: 3200);

  /// One breath of the companion.
  static const breath = Duration(milliseconds: 3600);

  /// Delay between staggered items.
  static const stagger = Duration(milliseconds: 50);

  /// Long ambient loops (skeleton shimmer, glow).
  static const shimmer = Duration(milliseconds: 1400);

  /// Debounce for search typing.
  static const debounce = Duration(milliseconds: 120);

  /// Toast on screen.
  static const toast = Duration(seconds: 3);

  /// One tick of a live countdown.
  static const second = Duration(seconds: 1);

  /// Longer when there is something to undo.
  static const toastWithAction = Duration(seconds: 6);

  /// How long a guided-tour step looks for its target before showing a
  /// centred card instead.
  static const tourTargetWait = Duration(seconds: 2);

  static const standard = Curves.easeOutCubic;
  static const emphasized = Cubic(0.2, 0, 0, 1);
  static const exit = Curves.easeInCubic;

  /// Spring-like overshoot for badges and checkmarks (no wobble).
  static const spring = _SpringCurve(SpringDescription(mass: 1, stiffness: 260, damping: 20));
  static const springSoft = _SpringCurve(SpringDescription(mass: 1, stiffness: 180, damping: 22));

  /// True when the user asked iOS to reduce motion.
  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [d], or zero under Reduce Motion (for movement; fades keep [fast]).
  static Duration of(BuildContext context, Duration d) => reduced(context) ? fast : d;
}

class _SpringCurve extends Curve {
  const _SpringCurve(this.spring);
  final SpringDescription spring;

  @override
  double transformInternal(double t) {
    final sim = SpringSimulation(spring, 0, 1, 0);
    // Normalise so the curve ends at exactly 1.
    return t >= 1 ? 1 : sim.x(t * 1.2);
  }
}

/// Haptics, in one place so their meaning stays consistent.
abstract final class Haptics {
  static void tap() => unawaited(HapticFeedback.selectionClick());
  static void light() => unawaited(HapticFeedback.lightImpact());
  static void success() => unawaited(HapticFeedback.mediumImpact());
  static void heavy() => unawaited(HapticFeedback.heavyImpact());
}

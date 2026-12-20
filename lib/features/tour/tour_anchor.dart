import 'package:forkcast/features/tour/tour_models.dart';
import 'package:material_ui/material_ui.dart';

export 'package:forkcast/features/tour/tour_models.dart' show TourTarget;

/// Where the tour finds the widgets it highlights. One per sandbox; the real
/// app has none, so anchors there are plain pass-throughs.
class TourRegistry {
  final Map<TourTarget, List<GlobalKey>> _keys = {};

  /// The user's finger lifted inside an anchored widget.
  void Function(TourTarget target)? onTap;

  void _add(TourTarget t, GlobalKey k) => (_keys[t] ??= []).add(k);
  void _remove(TourTarget t, GlobalKey k) => _keys[t]?.remove(k);

  /// The most recently mounted anchor for [t] (a pushed screen wins over the
  /// one under it).
  BuildContext? contextOf(TourTarget t) {
    final keys = _keys[t];
    if (keys == null) return null;
    for (final k in keys.reversed) {
      final ctx = k.currentContext;
      if (ctx != null && ctx.mounted) return ctx;
    }
    return null;
  }

  bool has(TourTarget t) => contextOf(t) != null;
}

/// Marks the subtree as running inside the tour sandbox.
class TourScope extends InheritedWidget {
  const TourScope({required this.registry, required super.child, super.key});
  final TourRegistry registry;

  static TourRegistry? maybeOf(BuildContext context) => context.getInheritedWidgetOfExactType<TourScope>()?.registry;

  /// True inside the tour's practice copy of the app.
  static bool active(BuildContext context) => maybeOf(context) != null;

  @override
  bool updateShouldNotify(TourScope oldWidget) => registry != oldWidget.registry;
}

/// Lets a tour step highlight [child]. Outside a tour it does nothing.
class TourAnchor extends StatefulWidget {
  const TourAnchor({required this.target, required this.child, super.key, this.enabled = true});
  final TourTarget target;
  final Widget child;

  /// Only the first of several similar widgets is anchored (e.g. the first
  /// search result).
  final bool enabled;

  @override
  State<TourAnchor> createState() => _TourAnchorState();
}

class _TourAnchorState extends State<TourAnchor> {
  final _key = GlobalKey();
  TourRegistry? _registry;
  TourTarget? _registered;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(TourScope.maybeOf(context));
  }

  @override
  void didUpdateWidget(TourAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(_registry);
  }

  void _sync(TourRegistry? registry) {
    final want = widget.enabled ? widget.target : null;
    if (registry == _registry && want == _registered) return;
    if (_registered != null) _registry?._remove(_registered!, _key);
    _registry = registry;
    _registered = registry == null ? null : want;
    if (_registered != null) registry!._add(_registered!, _key);
  }

  @override
  void dispose() {
    if (_registered != null) _registry?._remove(_registered!, _key);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registry = _registry;
    if (registry == null) return widget.child;
    return KeyedSubtree(
      key: _key,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerUp: (_) => registry.onTap?.call(widget.target),
        child: widget.child,
      ),
    );
  }
}

import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/components/surfaces.dart';
import 'package:forkcast/core/design/icons.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:forkcast/core/design/typography.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Match badge
// ---------------------------------------------------------------------------

/// Win / Draw / Loss / Under-fueled / Rest, or a live projection.
/// Always icon + label, never colour alone.
class MatchBadge extends StatelessWidget {
  const MatchBadge(this.result, {super.key, this.live = false, this.large = false});
  final MatchResult result;

  /// Live projection for a day still in play (outlined, with a live dot).
  final bool live;
  final bool large;

  static Color colorOf(ForkcastColors c, MatchResult r) => switch (r) {
        MatchResult.win => c.win,
        MatchResult.draw => c.draw,
        MatchResult.loss => c.loss,
        MatchResult.underFueled => c.protein,
        MatchResult.rest => c.textSecondary,
        MatchResult.pending => c.textSecondary,
      };

  static IconData iconOf(MatchResult r) => switch (r) {
        MatchResult.win => FcIcons.win,
        MatchResult.draw => FcIcons.draw,
        MatchResult.loss => FcIcons.loss,
        MatchResult.underFueled => FcIcons.underFueled,
        MatchResult.rest => FcIcons.rest,
        MatchResult.pending => FcIcons.live,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final color = colorOf(c, result);
    final label = live ? 'Projected ${result.label.toLowerCase()}' : result.label;
    final style = (large ? FcType.subhead : FcType.footnote).semibold;
    return Semantics(
      label: live ? 'Live projection: ${result.label}' : 'Result: ${result.label}',
      excludeSemantics: true,
      child: Container(
        padding: Insets.hv(large ? Space.x3 : Space.x2 + 2, large ? Space.x1 + 2 : Space.x1),
        decoration: BoxDecoration(
          color: live ? Colors.transparent : c.soft(color),
          borderRadius: Radii.pillR,
          border: live ? Border.all(color: c.border) : null,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (live) _LiveDot(color: color) else Icon(iconOf(result), size: large ? Sizes.iconSmall : Sizes.iconSmall - 3, color: color),
          Gap.h4,
          Flexible(child: Text(label, style: style.tint(live ? c.textPrimary : color), maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}

class _LiveDot extends StatefulWidget {
  const _LiveDot({required this.color});
  final Color color;
  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.shimmer);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Motion.reduced(context) ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: Space.x3,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => CustomPaint(painter: _DotPainter(widget.color, _c.value)),
        ),
      );
}

class _DotPainter extends CustomPainter {
  _DotPainter(this.color, this.t);
  final Color color;
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero);
    canvas.drawCircle(o, size.width / 2 * (0.4 + 0.6 * t), Paint()..color = color.withValues(alpha: 0.35 * (1 - t)));
    canvas.drawCircle(o, size.width * 0.22, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _DotPainter old) => old.t != t || old.color != color;
}

// ---------------------------------------------------------------------------
// Rank badge
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Quest card
// ---------------------------------------------------------------------------

enum QuestCardState { upcoming, active, verifying, done, failed }

class QuestCard extends StatefulWidget {
  const QuestCard({
    required this.title,
    required this.xp,
    required this.state,
    required this.icon,
    super.key,
    this.subtitle,
    this.window,
    this.comeback = false,
    this.onDone,
  });

  final String title;
  final String? subtitle;
  final int xp;
  final QuestCardState state;
  final IconData icon;

  /// "13:30–13:45" for timed quests.
  final String? window;
  final bool comeback;

  /// Manual quests: mark as done.
  final VoidCallback? onDone;

  @override
  State<QuestCard> createState() => _QuestCardState();
}

class _QuestCardState extends State<QuestCard> with TickerProviderStateMixin {
  late final AnimationController _check = AnimationController(vsync: this, duration: Motion.slow, value: widget.state == QuestCardState.done ? 1 : 0);
  late final AnimationController _float = AnimationController(vsync: this, duration: Motion.celebrate);

  @override
  void didUpdateWidget(QuestCard old) {
    super.didUpdateWidget(old);
    if (old.state != QuestCardState.done && widget.state == QuestCardState.done) {
      if (Motion.reduced(context)) {
        _check.value = 1;
      } else {
        _check.forward(from: 0);
        _float.forward(from: 0);
      }
      Haptics.success();
    }
  }

  @override
  void dispose() {
    _check.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final s = widget.state;
    final done = s == QuestCardState.done;
    final failed = s == QuestCardState.failed;
    final muted = failed || s == QuestCardState.upcoming;
    final statusText = switch (s) {
      QuestCardState.upcoming => 'Upcoming',
      QuestCardState.active => 'Active',
      QuestCardState.verifying => 'Checking…',
      QuestCardState.done => 'Done',
      QuestCardState.failed => 'Missed',
    };
    final meta = [?widget.window, if (s == QuestCardState.verifying) 'Checking…', if (failed) 'Missed', if (s == QuestCardState.upcoming && widget.window == null) 'Later today'].join(' · ');
    return Semantics(
      label: '${widget.title}. $statusText. ${widget.xp} XP${widget.window != null ? '. ${widget.window}' : ''}',
      excludeSemantics: true,
      child: Stack(clipBehavior: Clip.none, children: [
        Padding(
          padding: Insets.v(Space.x2),
          child: Row(children: [
            SizedBox.square(
              dimension: Space.x10,
              child: AnimatedBuilder(
                animation: _check,
                builder: (_, _) => CustomPaint(
                  painter: _QuestIconBg(done: done, progress: _check.value, color: c.win, track: c.surface2),
                  child: Center(
                    child: done
                        ? CustomPaint(size: const Size.square(Sizes.icon), painter: _CheckPainter(_check.value, c.isDark ? c.bg : Colors.white))
                        : Icon(widget.icon, size: Sizes.icon - 2, color: muted ? c.textTertiary : s == QuestCardState.active ? c.textPrimary : c.textSecondary),
                  ),
                ),
              ),
            ),
            Gap.h12,
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Flexible(
                    child: Text(
                      widget.title,
                      style: FcType.headline.tint(muted ? c.textSecondary : c.textPrimary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (widget.comeback) ...[Gap.h4, Icon(FcIcons.undo, size: Sizes.iconSmall - 3, color: c.textTertiary, semanticLabel: 'Comeback quest')],
                ]),
                if (meta.isNotEmpty) Text(meta, style: FcType.footnote.tabular.tint(s == QuestCardState.active && widget.window != null ? c.accent : c.textTertiary), maxLines: 1),
                if (widget.subtitle case final sub? when s == QuestCardState.active || s == QuestCardState.verifying)
                  Text(sub, style: FcType.footnote.tint(c.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
              ]),
            ),
            Gap.h8,
            if (widget.onDone != null && s == QuestCardState.active)
              Semantics(
                button: true,
                label: 'Mark ${widget.title} done',
                child: Pressable(
                  onTap: widget.onDone,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: Space.touch, minWidth: Space.touch),
                    alignment: Alignment.center,
                    child: Container(
                      padding: Insets.hv(Space.x3, Space.x1 + 2),
                      decoration: BoxDecoration(color: c.surface2, borderRadius: Radii.pillR),
                      child: Text('Done', style: FcType.footnote.semibold.tint(c.textPrimary)),
                    ),
                  ),
                ),
              )
            else
              Text('+${widget.xp} XP', style: FcType.footnote.semibold.tabular.tint(done ? c.win : muted ? c.textTertiary : c.textSecondary)),
          ]),
        ),
        // XP floats up on completion.
        Positioned(
          right: 0,
          top: 0,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _float,
              builder: (_, _) {
                final t = _float.value;
                if (t == 0 || t == 1) return const SizedBox.shrink();
                return Opacity(
                  opacity: (1 - t).clamp(0, 1),
                  child: Transform.translate(offset: Offset(0, -Space.x8 * Motion.standard.transform(t)), child: Text('+${widget.xp} XP', style: FcType.subhead.bold.tint(c.win))),
                );
              },
            ),
          ),
        ),
      ]),
    );
  }
}

class _QuestIconBg extends CustomPainter {
  _QuestIconBg({required this.done, required this.progress, required this.color, required this.track});
  final bool done;
  final double progress;
  final Color color;
  final Color track;
  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero);
    canvas.drawCircle(o, size.width / 2, Paint()..color = track);
    if (done) canvas.drawCircle(o, size.width / 2 * Motion.spring.transform(progress.clamp(0, 1)).clamp(0, 1.1), Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _QuestIconBg old) => old.done != done || old.progress != progress || old.color != color;
}

/// Checkmark that draws itself on.
class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t, this.color);
  final double t;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final path = Path()
      ..moveTo(s * 0.2, s * 0.52)
      ..lineTo(s * 0.42, s * 0.72)
      ..lineTo(s * 0.8, s * 0.3);
    final metric = path.computeMetrics().first;
    final drawn = metric.extractPath(0, metric.length * Motion.standard.transform(((t - 0.25) / 0.75).clamp(0, 1)));
    canvas.drawPath(
      drawn,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.13
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CheckPainter old) => old.t != t || old.color != color;
}

// ---------------------------------------------------------------------------
// Codex card
// ---------------------------------------------------------------------------

import 'dart:math' as math;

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

/// Vector rank badge: a crest shape and glyph per tier, chevrons per division.
/// [tier] 0..5 (Sprout … Titan); [division] 3 = III (lowest) … 1 = I.
class RankBadge extends StatelessWidget {
  const RankBadge({required this.tier, required this.division, required this.label, super.key, this.size = Sizes.badge, this.glow = 0});
  final int tier;
  final int division;
  final String label;
  final double size;

  /// 0..1 halo intensity (rank-up moment).
  final double glow;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Rank $label',
        excludeSemantics: true,
        child: RepaintBoundary(child: SizedBox.square(dimension: size, child: CustomPaint(painter: RankBadgePainter(tier: tier, division: division, glow: glow)))),
      );
}

class RankBadgePainter extends CustomPainter {
  RankBadgePainter({required this.tier, required this.division, this.glow = 0});
  final int tier;
  final int division;
  final double glow;

  Path _crest(double s) {
    final p = Path();
    final cx = s / 2;
    switch (tier) {
      case 0: // Sprout: round seed.
        p.addOval(Rect.fromCircle(center: Offset(cx, s * 0.46), radius: s * 0.38));
      case 1: // Forager: rounded hexagon.
        p.addPath(_poly(6, Offset(cx, s * 0.46), s * 0.41, -math.pi / 2, s * 0.08), Offset.zero);
      case 2: // Hunter: shield.
        p
          ..moveTo(cx, s * 0.06)
          ..lineTo(s * 0.86, s * 0.18)
          ..quadraticBezierTo(s * 0.88, s * 0.62, cx, s * 0.88)
          ..quadraticBezierTo(s * 0.12, s * 0.62, s * 0.14, s * 0.18)
          ..close();
      case 3: // Chef: shield with a crowned top.
        p
          ..moveTo(s * 0.14, s * 0.2)
          ..lineTo(s * 0.32, s * 0.08)
          ..lineTo(cx, s * 0.16)
          ..lineTo(s * 0.68, s * 0.08)
          ..lineTo(s * 0.86, s * 0.2)
          ..quadraticBezierTo(s * 0.88, s * 0.64, cx, s * 0.9)
          ..quadraticBezierTo(s * 0.12, s * 0.64, s * 0.14, s * 0.2)
          ..close();
      case 4: // Alchemist: faceted gem (octagon).
        p.addPath(_poly(8, Offset(cx, s * 0.47), s * 0.41, -math.pi / 8 - math.pi / 2, s * 0.05), Offset.zero);
      default: // Titan: eight-point star crest.
        final star = Path();
        for (var i = 0; i < 16; i++) {
          final a = -math.pi / 2 + i * math.pi / 8;
          final r = i.isEven ? s * 0.44 : s * 0.34;
          final pt = Offset(cx, s * 0.47) + Offset(math.cos(a) * r, math.sin(a) * r);
          i == 0 ? star.moveTo(pt.dx, pt.dy) : star.lineTo(pt.dx, pt.dy);
        }
        p.addPath(star..close(), Offset.zero);
    }
    return p;
  }

  static Path _poly(int n, Offset c, double r, double start, double round) {
    final pts = [for (var i = 0; i < n; i++) c + Offset(math.cos(start + i * 2 * math.pi / n) * r, math.sin(start + i * 2 * math.pi / n) * r)];
    final p = Path();
    for (var i = 0; i < n; i++) {
      final a = pts[(i - 1 + n) % n];
      final b = pts[i];
      final d = pts[(i + 1) % n];
      final p1 = Offset.lerp(b, a, round / (b - a).distance)!;
      final p2 = Offset.lerp(b, d, round / (b - d).distance)!;
      i == 0 ? p.moveTo(p1.dx, p1.dy) : p.lineTo(p1.dx, p1.dy);
      p.quadraticBezierTo(b.dx, b.dy, p2.dx, p2.dy);
    }
    return p..close();
  }

  void _glyph(Canvas canvas, double s, Paint ink, Paint fill) {
    final cx = s / 2;
    final cy = s * 0.44;
    final u = s * 0.12;
    switch (tier) {
      case 0: // Leaf.
        final leaf = Path()
          ..moveTo(cx, cy + u * 1.3)
          ..quadraticBezierTo(cx - u * 1.5, cy, cx, cy - u * 1.4)
          ..quadraticBezierTo(cx + u * 1.5, cy, cx, cy + u * 1.3)
          ..close();
        canvas.drawPath(leaf, fill);
        canvas.drawLine(Offset(cx, cy + u * 1.3), Offset(cx, cy - u * 0.6), ink..strokeWidth = s * 0.03);
      case 1: // Acorn.
        canvas.drawArc(Rect.fromCenter(center: Offset(cx, cy - u * 0.2), width: u * 2.4, height: u * 1.6), math.pi, math.pi, true, fill);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + u * 0.6), width: u * 1.8, height: u * 2), fill);
        canvas.drawLine(Offset(cx, cy - u), Offset(cx + u * 0.3, cy - u * 1.4), ink..strokeWidth = s * 0.035);
      case 2: // Arrow rising.
        canvas.drawLine(Offset(cx - u, cy + u), Offset(cx + u, cy - u), ink..strokeWidth = s * 0.06);
        canvas.drawPath(
          Path()
            ..moveTo(cx + u * 1.3, cy - u * 1.3)
            ..lineTo(cx + u * 1.3, cy)
            ..lineTo(cx, cy - u * 1.3)
            ..close(),
          fill,
        );
      case 3: // Toque.
        final hat = Path()
          ..moveTo(cx - u * 0.9, cy + u * 1.1)
          ..lineTo(cx - u * 0.9, cy + u * 0.1)
          ..arcToPoint(Offset(cx - u * 0.2, cy - u * 1.0), radius: Radius.circular(u * 0.7))
          ..arcToPoint(Offset(cx + u * 0.6, cy - u * 0.9), radius: Radius.circular(u * 0.6))
          ..arcToPoint(Offset(cx + u * 0.9, cy + u * 0.1), radius: Radius.circular(u * 0.7))
          ..lineTo(cx + u * 0.9, cy + u * 1.1)
          ..close();
        canvas.drawPath(hat, fill);
      case 4: // Flask.
        final flask = Path()
          ..moveTo(cx - u * 0.4, cy - u * 1.3)
          ..lineTo(cx + u * 0.4, cy - u * 1.3)
          ..lineTo(cx + u * 0.4, cy - u * 0.4)
          ..lineTo(cx + u * 1.2, cy + u * 1.1)
          ..lineTo(cx - u * 1.2, cy + u * 1.1)
          ..lineTo(cx - u * 0.4, cy - u * 0.4)
          ..close();
        canvas.drawPath(flask, fill);
      default: // Flame.
        final flame = Path()
          ..moveTo(cx, cy - u * 1.5)
          ..quadraticBezierTo(cx + u * 1.4, cy, cx + u * 0.8, cy + u * 1.0)
          ..quadraticBezierTo(cx, cy + u * 1.6, cx - u * 0.8, cy + u * 1.0)
          ..quadraticBezierTo(cx - u * 1.3, cy, cx, cy - u * 1.5)
          ..close();
        canvas.drawPath(flame, fill);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final colors = RankGradients.of(tier);
    final crest = _crest(s);
    if (glow > 0) {
      canvas.drawPath(
        crest,
        Paint()
          ..color = colors.first.withValues(alpha: 0.55 * glow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.12 * glow),
      );
    }
    canvas.drawPath(crest, Paint()..shader = LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(Offset.zero & size));
    // Inner bevel.
    canvas.save();
    canvas.clipPath(crest);
    canvas.drawPath(
      crest.shift(Offset(0, s * 0.04)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.05,
    );
    canvas.drawPath(
      crest.shift(Offset(0, -s * 0.03)),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.04,
    );
    canvas.restore();
    final ink = Paint()
      ..color = RankGradients.ink.withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = RankGradients.ink.withValues(alpha: 0.82);
    _glyph(canvas, s, ink, fill);
    // Division chevrons under the crest: I = 3, II = 2, III = 1.
    final count = 4 - division.clamp(1, 3);
    final chev = Paint()
      ..color = colors.last
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (var i = 0; i < count; i++) {
      final y = s * (0.92 - i * 0.065);
      if (i == 0 && tier >= 2 && tier <= 3) continue; // Shield tips need room.
      canvas.drawPath(
        Path()
          ..moveTo(s * 0.4, y - s * 0.03)
          ..lineTo(s * 0.5, y + s * 0.01)
          ..lineTo(s * 0.6, y - s * 0.03),
        chev,
      );
    }
    if (tier >= 2 && tier <= 3) {
      for (var i = 0; i < count; i++) {
        final x = s * (0.5 + (i - (count - 1) / 2) * 0.09);
        canvas.drawCircle(Offset(x, s * 0.72), s * 0.025, fill);
      }
    }
  }

  @override
  bool shouldRepaint(covariant RankBadgePainter old) => old.tier != tier || old.division != division || old.glow != glow;
}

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

/// Codex tile: locked (dashed), bronze, silver, gold medallion.
class CodexCard extends StatelessWidget {
  const CodexCard({required this.label, required this.tier, required this.days, required this.nextAt, super.key, this.onTap});
  final String label;

  /// 0 locked, 1 bronze, 2 silver, 3 gold.
  final int tier;
  final int days;
  final int nextAt;
  final VoidCallback? onTap;

  static const names = ['Locked', 'Bronze', 'Silver', 'Gold'];

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final t = tier.clamp(0, 3);
    return Semantics(
      label: '$label: ${names[t]}, $days days${t < 3 ? ', next tier at $nextAt' : ''}',
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: Insets.hv(Space.x1, Space.x3),
          decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.cardR, boxShadow: Elevation.soft(c.shadow)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox.square(dimension: Space.x10, child: CustomPaint(painter: _MedalPainter(t, c, t == 3 ? 1 : (days / nextAt).clamp(0, 1)))),
            Gap.v8,
            Text(label, style: FcType.caption.semibold.tint(t == 0 ? c.textSecondary : c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(t == 3 ? '$days d' : '$days/$nextAt', style: FcType.caption.tabular.tint(c.textTertiary), maxLines: 1),
          ]),
        ),
      ),
    );
  }
}

class _MedalPainter extends CustomPainter {
  _MedalPainter(this.tier, this.c, this.progress);
  final int tier;
  final ForkcastColors c;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final o = size.center(Offset.zero);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.08
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(o, s * 0.44, ring..color = c.surface2);
    if (tier == 0) {
      // Dashed locked outline + progress toward bronze.
      if (progress > 0) canvas.drawArc(Rect.fromCircle(center: o, radius: s * 0.44), -math.pi / 2, 2 * math.pi * progress, false, ring..color = c.textTertiary);
      final lock = Paint()
        ..color = c.textTertiary
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.06
        ..strokeCap = StrokeCap.round;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o.translate(0, s * 0.06), width: s * 0.3, height: s * 0.22), Radius.circular(s * 0.04)), lock);
      canvas.drawArc(Rect.fromCenter(center: o.translate(0, -s * 0.06), width: s * 0.18, height: s * 0.2), math.pi, math.pi, false, lock);
      return;
    }
    final g = RankGradients.codex[tier];
    canvas.drawCircle(o, s * 0.36, Paint()..shader = LinearGradient(colors: g, begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(Offset.zero & size));
    if (tier < 3) canvas.drawArc(Rect.fromCircle(center: o, radius: s * 0.44), -math.pi / 2, 2 * math.pi * progress, false, ring..color = g.first);
    if (tier == 3) canvas.drawCircle(o, s * 0.44, ring..color = g.first);
    // Star stamp.
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final r = i.isEven ? s * 0.16 : s * 0.07;
      final pt = o + Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? star.moveTo(pt.dx, pt.dy) : star.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(star..close(), Paint()..color = RankGradients.ink.withValues(alpha: 0.7));
  }

  @override
  bool shouldRepaint(covariant _MedalPainter old) => old.tier != tier || old.progress != progress || old.c != c;
}

/// Season record as three labelled pills: W–D–L.
class RecordPills extends StatelessWidget {
  const RecordPills({required this.w, required this.d, required this.l, super.key});
  final int w;
  final int d;
  final int l;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    Widget pill(String label, int n, Color color, IconData icon) => Expanded(
          child: Semantics(
            label: '$n $label',
            excludeSemantics: true,
            child: Container(
              padding: Insets.hv(Space.x3, Space.x3),
              decoration: BoxDecoration(color: c.soft(color), borderRadius: Radii.cardR),
              child: Row(children: [
                Icon(icon, size: Sizes.iconSmall, color: color),
                Gap.h8,
                Text('$n', style: FcType.title2.tabular.tint(c.textPrimary)),
                const Spacer(),
                Text(label, style: FcType.footnote.tint(c.textSecondary)),
              ]),
            ),
          ),
        );
    return Row(children: [
      pill('W', w, c.win, FcIcons.win),
      Gap.h8,
      pill('D', d, c.draw, FcIcons.draw),
      Gap.h8,
      pill('L', l, c.loss, FcIcons.loss),
    ]);
  }
}

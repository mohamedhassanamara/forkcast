import 'dart:math' as math;

import 'package:forkcast/core/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Rounded card with optional header row.
class SectionCard extends StatelessWidget {
  const SectionCard({required this.child, super.key, this.title, this.trailing, this.padding = const EdgeInsets.all(16), this.onTap, this.icon});

  final Widget child;
  final String? title;
  final Widget? trailing;
  final IconData? icon;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null) ...[
                Row(
                  children: [
                    if (icon != null) ...[Icon(icon, size: 18, color: t.colorScheme.primary), const SizedBox(width: 8)],
                    Expanded(child: Semantics(header: true, child: Text(title!, style: t.textTheme.titleMedium))),
                    ?trailing,
                  ],
                ),
                const SizedBox(height: 12),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Thin rounded progress bar; overflow shown in [overColor].
class ThinBar extends StatelessWidget {
  const ThinBar({required this.value, super.key, this.color, this.height = 8, this.overColor, this.background});
  final double value;
  final Color? color;
  final Color? overColor;
  final Color? background;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    final bg = background ?? Theme.of(context).colorScheme.surfaceContainerHighest;
    final v = value.isNaN ? 0.0 : value;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: v),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, x, _) => ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: bg),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: x.clamp(0, 1),
                child: ColoredBox(color: x > 1.0001 && overColor != null ? overColor! : c),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.color, this.icon, this.filled = false});
  final String label;
  final Color? color;
  final IconData? icon;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? c : c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: filled ? Colors.black : c), const SizedBox(width: 4)],
          Text(label, style: TextStyle(color: filled ? Colors.black : c, fontWeight: FontWeight.w700, fontSize: 12)),
        ],
      ),
    );
  }
}

/// Number that counts up when it changes.
class AnimatedCount extends StatelessWidget {
  const AnimatedCount(this.value, {super.key, this.style, this.suffix = '', this.decimals = 0});
  final double value;
  final TextStyle? style;
  final String suffix;
  final int decimals;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => Text('${v.toStringAsFixed(decimals)}$suffix', style: style),
      );
}

class StatTile extends StatelessWidget {
  const StatTile({required this.label, required this.value, super.key, this.sub, this.color});
  final String label;
  final String value;
  final String? sub;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Semantics(
      label: '$label: $value${sub != null ? ', $sub' : ''}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, maxLines: 1, style: t.textTheme.titleLarge?.copyWith(color: color)),
          ),
          if (sub != null) Text(sub!, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

enum EmptyArt { plate, scale, trophy, chart, search, sparkle }

/// Illustrated empty state (vector art drawn in code, theme-aware).
class EmptyState extends StatelessWidget {
  const EmptyState({required this.art, required this.title, required this.message, super.key, this.action, this.compact = false});
  final EmptyArt art;
  final String title;
  final String message;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 12 : 32, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: compact ? 72 : 120,
              child: CustomPaint(painter: _ArtPainter(art, t.colorScheme)),
            ),
          ),
          SizedBox(height: compact ? 8 : 16),
          Text(title, style: t.textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(message, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.art, this.scheme);
  final EmptyArt art;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s / 2, s / 2);
    final glow = Paint()..shader = RadialGradient(colors: [scheme.primary.withValues(alpha: 0.25), Colors.transparent]).createShader(Rect.fromCircle(center: c, radius: s / 2));
    canvas.drawCircle(c, s / 2, glow);
    final stroke = Paint()
      ..color = scheme.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.035
      ..strokeCap = StrokeCap.round;
    final soft = Paint()..color = scheme.surfaceContainerHighest;
    final accent = Paint()..color = scheme.secondary;
    switch (art) {
      case EmptyArt.plate:
        canvas.drawCircle(c, s * 0.3, soft);
        canvas.drawCircle(c, s * 0.3, stroke);
        canvas.drawCircle(c, s * 0.18, stroke..color = scheme.primary.withValues(alpha: 0.5));
        final fork = Paint()
          ..color = scheme.secondary
          ..strokeWidth = s * 0.03
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(s * 0.12, s * 0.25), Offset(s * 0.12, s * 0.78), fork);
        for (final dx in [-0.04, 0.0, 0.04]) {
          canvas.drawLine(Offset(s * (0.12 + dx), s * 0.2), Offset(s * (0.12 + dx), s * 0.33), fork);
        }
        canvas.drawLine(Offset(s * 0.88, s * 0.2), Offset(s * 0.88, s * 0.78), fork);
      case EmptyArt.scale:
        final r = RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: s * 0.66, height: s * 0.5), Radius.circular(s * 0.12));
        canvas.drawRRect(r, soft);
        canvas.drawRRect(r, stroke);
        canvas.drawArc(Rect.fromCircle(center: c.translate(0, s * 0.02), radius: s * 0.14), math.pi, math.pi, false, stroke);
        canvas.drawLine(c.translate(0, s * 0.02), c.translate(s * 0.08, -s * 0.08), Paint()..color = scheme.secondary..strokeWidth = s * 0.025..strokeCap = StrokeCap.round);
      case EmptyArt.trophy:
        final cup = Path()
          ..moveTo(s * 0.3, s * 0.22)
          ..lineTo(s * 0.7, s * 0.22)
          ..quadraticBezierTo(s * 0.7, s * 0.58, s * 0.5, s * 0.6)
          ..quadraticBezierTo(s * 0.3, s * 0.58, s * 0.3, s * 0.22);
        canvas.drawPath(cup, Paint()..color = FcColors.gold.withValues(alpha: 0.85));
        canvas.drawLine(Offset(s * 0.5, s * 0.6), Offset(s * 0.5, s * 0.72), stroke..color = FcColors.gold);
        canvas.drawLine(Offset(s * 0.36, s * 0.76), Offset(s * 0.64, s * 0.76), stroke);
        canvas.drawCircle(Offset(s * 0.78, s * 0.2), s * 0.03, accent);
        canvas.drawCircle(Offset(s * 0.2, s * 0.34), s * 0.02, accent);
      case EmptyArt.chart:
        final p = Path()
          ..moveTo(s * 0.15, s * 0.7)
          ..cubicTo(s * 0.35, s * 0.4, s * 0.5, s * 0.75, s * 0.85, s * 0.3);
        canvas.drawLine(Offset(s * 0.15, s * 0.8), Offset(s * 0.85, s * 0.8), stroke..color = scheme.outlineVariant);
        canvas.drawPath(p, stroke..color = scheme.primary);
        canvas.drawCircle(Offset(s * 0.85, s * 0.3), s * 0.05, accent);
      case EmptyArt.search:
        canvas.drawCircle(c.translate(-s * 0.06, -s * 0.06), s * 0.2, soft);
        canvas.drawCircle(c.translate(-s * 0.06, -s * 0.06), s * 0.2, stroke);
        canvas.drawLine(c.translate(s * 0.09, s * 0.09), c.translate(s * 0.25, s * 0.25), stroke..strokeWidth = s * 0.06);
      case EmptyArt.sparkle:
        void star(Offset o, double r, Paint p) {
          final path = Path();
          for (var i = 0; i < 8; i++) {
            final a = i * math.pi / 4;
            final rr = i.isEven ? r : r * 0.3;
            final pt = o + Offset(math.cos(a) * rr, math.sin(a) * rr);
            i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
          }
          canvas.drawPath(path..close(), p);
        }
        star(c, s * 0.28, Paint()..color = scheme.primary);
        star(c.translate(s * 0.28, -s * 0.24), s * 0.1, accent);
        star(c.translate(-s * 0.3, s * 0.22), s * 0.08, accent);
    }
  }

  @override
  bool shouldRepaint(covariant _ArtPainter old) => old.art != art || old.scheme != scheme;
}

/// Lightweight shimmer-free skeleton used while the dashboard loads.
class LoadingBlock extends StatelessWidget {
  const LoadingBlock({super.key, this.height = 120});
  final double height;
  @override
  Widget build(BuildContext context) => Container(
        height: height,
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerLow, borderRadius: BorderRadius.circular(20)),
      );
}

void showSnack(BuildContext context, String message, {SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), action: action));
}

import 'dart:math' as math;

import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:forkcast/features/today/day_screen.dart';
import 'package:material_ui/material_ui.dart';

/// The season as a board: one stone per day, four weeks winding up the page,
/// Fig on today's stone and, while a plateau lasts, the boss at the end.
class SeasonBoard extends StatefulWidget {
  const SeasonBoard({required this.dash, required this.outfit, required this.showFig, super.key});
  final Dashboard dash;
  final FigOutfit outfit;
  final bool showFig;

  @override
  State<SeasonBoard> createState() => _SeasonBoardState();
}

class _SeasonBoardState extends State<SeasonBoard> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: Motion.celebrate);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_in.value > 0 || _in.isAnimating) return;
    Motion.reduced(context) ? _in.value = 1 : _in.forward();
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final d = widget.dash;
    final start = d.game.seasonStart ?? d.today;
    final first = addDays(start, d.game.seasonIndex(d.today) * 28);
    final today = daysBetween(first, d.today).clamp(0, 27);
    final record = d.game.seasonRecords[d.game.seasonIndex(d.today)];
    final boss = d.game.activeBoss;
    return LayoutBuilder(builder: (context, box) {
      final cell = box.maxWidth / 7;
      final stone = math.min(cell - Space.x2, Space.touch + Space.x1);
      final rowH = stone + Space.x5;
      final top = boss == null ? Space.x10 : Space.x20 * 1.5;
      final height = top + rowH * 4;
      Offset at(int i) {
        final row = i ~/ 7;
        final col = row.isEven ? i % 7 : 6 - i % 7;
        return Offset(cell * (col + .5), height - rowH * (row + .5));
      }

      final here = at(today);
      final fig = stone * 1.35;
      return Semantics(
        container: true,
        label: 'Season board, day ${today + 1} of 28. ${record?.w ?? 0} wins, ${record?.d ?? 0} draws, ${record?.l ?? 0} losses',
        child: SizedBox(
          height: height,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: ExcludeSemantics(child: CustomPaint(painter: _PathPainter([for (var i = 0; i < 28; i++) at(i)], today, c, stone)))),
            for (var i = 0; i < 28; i++)
              Positioned(
                left: at(i).dx - stone / 2,
                top: at(i).dy - stone / 2,
                child: _Stone(
                  day: addDays(first, i),
                  number: i + 1,
                  size: stone,
                  result: d.results[dateKey(addDays(first, i))],
                  isToday: i == today,
                  future: i > today,
                  onTap: i > today ? null : () => openDay(context, addDays(first, i)),
                  arrive: CurvedAnimation(parent: _in, curve: Interval(i / 28 * .6, math.min(1, i / 28 * .6 + .4), curve: Motion.spring)),
                ),
              ),
            if (boss != null)
              Positioned(
                left: math.max(0, at(27).dx - Space.x20 * .65),
                top: 0,
                child: ExcludeSemantics(child: BossView(hp: boss.hp / 1000, size: Space.x20 * 1.3)),
              ),
            if (widget.showFig)
              Positioned(
                left: here.dx - fig / 2,
                top: here.dy - fig * .98,
                child: IgnorePointer(child: ExcludeSemantics(child: FigView(mood: d.results[dateKey(d.today)] == MatchResult.win ? FigMood.happy : FigMood.idle, outfit: widget.outfit, size: fig))),
              ),
          ]),
        ),
      );
    });
  }
}

class _Stone extends StatelessWidget {
  const _Stone({required this.day, required this.number, required this.size, required this.result, required this.isToday, required this.future, required this.onTap, required this.arrive});
  final DateTime day;
  final int number;
  final double size;
  final MatchResult? result;
  final bool isToday;
  final bool future;
  final VoidCallback? onTap;
  final Animation<double> arrive;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final r = result == MatchResult.pending ? null : result;
    final win = r == MatchResult.win;
    final face = win ? c.win : r == null ? (isToday ? c.accent : c.bg) : c.surface2;
    final ink = win ? c.bg : r == null ? c.textSecondary : MatchBadge.colorOf(c, r);
    return ScaleTransition(
      scale: arrive,
      child: Pressable(
        onTap: onTap,
        scale: .9,
        semanticLabel: 'Day $number${isToday ? ', today' : ''}: ${r?.label ?? (future ? 'still ahead' : 'no result')}',
        child: CustomPaint(
          painter: _StonePainter(face, future ? c.surface2 : Color.alphaBlend(Colors.black.withValues(alpha: .22), face), future),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: r != null
                  ? Icon(MatchBadge.iconOf(r), size: Sizes.icon, color: ink)
                  : isToday
                      ? null
                      : Text('$number', style: FcType.footnote.semibold.tabular.tint(future ? c.textTertiary : c.textSecondary)),
            ),
          ),
        ),
      ),
    );
  }
}

/// A flat round stone with a visible edge, so the board has some height.
class _StonePainter extends CustomPainter {
  _StonePainter(this.face, this.edge, this.hollow);
  final Color face;
  final Color edge;
  final bool hollow;

  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero);
    // Days ahead are smaller: the walked path should lead the eye.
    final r = size.width / 2 * (hollow ? .72 : 1);
    if (!hollow) canvas.drawCircle(o.translate(0, r * .16), r, Paint()..color = edge);
    canvas.drawCircle(o, r, Paint()..color = face);
    if (hollow) {
      canvas.drawCircle(o, r - 1, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = edge);
    }
  }

  @override
  bool shouldRepaint(covariant _StonePainter old) => old.face != face || old.edge != edge || old.hollow != hollow;
}

class _PathPainter extends CustomPainter {
  _PathPainter(this.points, this.today, this.c, this.stone);
  final List<Offset> points;
  final int today;
  final ForkcastColors c;
  final double stone;

  Path _through(int from, int to) {
    final p = Path()..moveTo(points[from].dx, points[from].dy);
    for (var i = from + 1; i <= to; i++) {
      final a = points[i - 1];
      final b = points[i];
      if ((a.dy - b.dy).abs() < 1) {
        p.lineTo(b.dx, b.dy);
      } else {
        // The turn at the end of a week bows outwards.
        final out = a.dx > points[0].dx + 10 ? stone * .5 : -stone * .5;
        p.cubicTo(a.dx + out, a.dy, b.dx + out, b.dy, b.dx, b.dy);
      }
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stone * .3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = c.surface2;
    canvas.drawPath(_through(0, points.length - 1), p);
    if (today > 0) canvas.drawPath(_through(0, today), p..color = c.border);
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) => old.today != today || old.c != c || old.stone != stone || old.points.first != points.first;
}

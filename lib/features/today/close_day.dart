import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/engine/day_scoring.dart';
import 'package:material_ui/material_ui.dart';

/// Close today, score it, and reveal the result.
Future<void> closeDayAndReveal(BuildContext context, WidgetRef ref, Dashboard before) async {
  await ref.read(dayServiceProvider).closeDay(before.today, at: ref.read(clockProvider)());
  ref.read(appActionsProvider).changed();
  final after = await ref.read(dashboardProvider.future);
  if (after == null || !context.mounted) return;
  unawaited(HapticFeedback.heavyImpact());
  await Navigator.of(context).push(PageRouteBuilder<void>(
    opaque: false,
    barrierDismissible: true,
    barrierColor: Colors.black87,
    pageBuilder: (_, _, _) => ResultReveal(before: before, after: after),
    transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
  ));
  await ref.read(dayServiceProvider).markRevealed(after.today);
}

class ResultReveal extends StatelessWidget {
  const ResultReveal({required this.before, required this.after, super.key});
  final Dashboard before;
  final Dashboard after;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final st = after.status;
    final result = MatchResult.values.asNameMap()[st?.matchResult] ?? MatchResult.pending;
    final json = st?.scoreJson == null ? const <String, dynamic>{} : jsonDecode(st!.scoreJson!) as Map<String, dynamic>;
    final comps = (json['components'] as Map<String, dynamic>? ?? const {}).map((k, v) => MapEntry(k, (v as num).toDouble()));
    final note = json['note'] as String?;
    final color = FcColors.result(result);
    final xpGain = after.game.xp - before.game.xp;
    final rankDelta = after.game.rankPoints - before.game.rankPoints;
    final rankUp = after.game.rank.divisionIndex > before.game.rank.divisionIndex;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.4, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (_, s, child) => Transform.scale(scale: s, child: child),
                child: Semantics(
                  liveRegion: true,
                  label: 'Day result: ${result.label}',
                  child: Text(result.label.toUpperCase(), style: t.textTheme.displayMedium?.copyWith(color: color, fontWeight: FontWeight.w900, letterSpacing: 2)),
                ),
              ),
              const SizedBox(height: 8),
              AnimatedCount(st?.score ?? 0, suffix: ' / 100', style: t.textTheme.titleLarge),
              if (note != null) ...[const SizedBox(height: 8), Text(note, textAlign: TextAlign.center, style: t.textTheme.bodyMedium)],
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    for (final e in DayScoring.weights.entries)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(children: [
                          SizedBox(width: 92, child: Text(_label(e.key), style: t.textTheme.bodySmall)),
                          Expanded(child: ThinBar(value: (comps[e.key] ?? 0) / e.value, color: color)),
                          SizedBox(width: 44, child: Text('${(comps[e.key] ?? 0).round()}/${e.value.round()}', textAlign: TextAlign.right, style: t.textTheme.bodySmall)),
                        ]),
                      ),
                  ]),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                if (xpGain > 0) Pill('+$xpGain XP', icon: Icons.bolt, color: FcColors.gold),
                if (rankDelta != 0) Pill('${rankDelta > 0 ? '+' : ''}$rankDelta rank pts', icon: Icons.military_tech, color: rankDelta > 0 ? FcColors.win : FcColors.loss),
                if (rankUp) Pill('Rank up: ${after.game.rank.label}', icon: Icons.arrow_upward, color: FcColors.violet, filled: true),
                if (after.game.loggingStreak > 1) Pill('${after.game.loggingStreak}-day streak', icon: Icons.local_fire_department),
              ]),
              const SizedBox(height: 24),
              FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Nice')),
            ]),
          ),
        ),
      ),
    );
  }

  static String _label(String k) => switch (k) {
        'calories' => 'Calories',
        'protein' => 'Protein',
        'nutrients' => 'Nutrients',
        'activity' => 'Activity',
        'logging' => 'Logging',
        'weighIn' || 'weigh_in' || 'weighin' => 'Weigh-in',
        _ => k[0].toUpperCase() + k.substring(1),
      };
}

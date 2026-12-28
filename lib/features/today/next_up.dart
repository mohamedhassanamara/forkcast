import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/companion/companion.dart';
import 'package:forkcast/domain/engine/drift_detector.dart';
import 'package:forkcast/domain/engine/gap_fixer.dart';
import 'package:forkcast/domain/engine/quest_generator.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';

/// The one thing worth saying on Today right now.
sealed class NextUp {
  const NextUp();

  /// Picks exactly one, most pressing first. Pure: same dashboard, same answer.
  static NextUp of(Dashboard d) {
    final slots = d.summary.slots;
    if (d.underFuelNote != null) return NextNote(d.underFuelNote!);
    if (d.dayClosed) return const NextChat(FigSituation.dayClosed);
    if (d.restDay) return const NextChat(FigSituation.restDay);
    for (final q in d.quests) {
      final s = q.spec;
      if (q.status == QuestStatus.active && s.windowStart != null && s.windowEnd != null && !d.now.isBefore(s.windowStart!) && d.now.isBefore(s.windowEnd!)) return NextWalk(q);
    }
    final usual = d.usual;
    if (usual != null) return NextUsual(usual.slot, usual.meal);
    final advice = [for (final a in d.advice) if (a.type != AdviceType.keepGoing) a]..sort((a, b) => b.priority.compareTo(a.priority));
    if (advice.isNotEmpty) return NextAdvice(advice.first);
    if (slots.isNotEmpty && d.now.hour >= 17 && d.gaps.isNotEmpty) return NextGap(d.gaps.first);
    if (slots.isNotEmpty && d.now.hour >= 20) return const NextChat(FigSituation.dayReady);
    return NextChat(_mood(d));
  }

  static FigSituation _mood(Dashboard d) {
    if (d.summary.entries.isEmpty) {
      final h = d.now.hour;
      return h < 4 ? FigSituation.lateNight : h < 11 ? FigSituation.morningEmpty : h < 17 ? FigSituation.middayEmpty : FigSituation.eveningEmpty;
    }
    if (d.quests.any((q) => q.status == QuestStatus.done && q.spec.type == QuestType.walk)) return FigSituation.walkDone;
    if (d.targets.proteinG > 0 && d.summary.protein >= d.targets.proteinG) return FigSituation.proteinDone;
    if (d.targets.fiberG > 0 && d.summary.totals.get(NutrientKeys.fiber) >= d.targets.fiberG) return FigSituation.fiberDone;
    if (d.nutrientScore.ratios.values.any((r) => r >= 1)) return FigSituation.jarFilled;
    if (d.weighedInToday && d.summary.entries.length < 3) return FigSituation.weighedIn;
    if (d.game.loggingStreak > 2) return FigSituation.streakGoing;
    return FigSituation.firstMealToday;
  }
}

class NextNote extends NextUp {
  const NextNote(this.text);
  final String text;
}

class NextChat extends NextUp {
  const NextChat(this.situation);
  final FigSituation situation;
}

class NextWalk extends NextUp {
  const NextWalk(this.quest);
  final QuestView quest;
}

class NextUsual extends NextUp {
  const NextUsual(this.slot, this.meal);
  final MealSlot slot;
  final UsualMeal meal;
}

class NextAdvice extends NextUp {
  const NextAdvice(this.advice);
  final EngineAdvice advice;
}

class NextGap extends NextUp {
  const NextGap(this.gap);
  final NutrientGap gap;
}

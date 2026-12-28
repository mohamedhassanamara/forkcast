import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The tours in the hub, in order.
enum TourId { essentials, capture, foods, micros, engine, game, health }

/// Screens a step can ask for. The tour overlay knows how to reach each one
/// inside the sandbox.
enum TourRoute {
  today,
  pantry,
  log,
  progress,
  game,
  settings,
  capturePrompt,
  captureReview,
  recipeComposer,
  healthSettings,
  reminders,
}

/// Every widget a step can highlight. Screens wrap the widget in a
/// `TourAnchor(target: TourTarget.x, …)`; `test/tour/tour_definitions_test.dart`
/// checks that each value is anchored somewhere in lib/.
enum TourTarget {
  todayRing,
  todayMacros,
  todayMicros,
  todayMicroChip,
  pantryShelf,
  pantryTable,
  todayMatch,
  todayProjection,
  todayAddFood,
  todayPaste,
  todayQuests,
  todayCloseDay,
  todayDayMenu,
  revealResult,
  logSearch,
  logFilters,
  logFirstResult,
  logTemplates,
  addGrams,
  addButton,
  promptCopy,
  promptSteps,
  reviewWarning,
  reviewConfidence,
  reviewMatch,
  reviewSaveFood,
  reviewSave,
  recipeCookedWeight,
  recipeIngredients,
  recipeServings,
  progressChart,
  progressStats,
  progressHeatmap,
  progressTdee,
  progressEngineState,
  progressWeeklyReview,
  gameRank,
  gameStreaks,
  gameBoss,
  gameCodex,
  gameAchievements,
  healthConnect,
  healthStatus,
  remindersTypes,
  remindersQuiet,
  settingsBackup,
  settingsTour,
}

/// Things that happen in the app which a `waitFor` step listens for.
enum TourEvent {
  /// Search results are on screen.
  searchResults,

  /// The add-food sheet is open.
  addSheetOpen,

  /// A food was logged since the step started.
  foodLogged,

  /// The capture review screen is open.
  reviewOpened,

  /// A reviewed capture was saved (something logged or saved as a food).
  captureSaved,

  /// Today was closed.
  dayClosed,
}

/// Extra button a step offers on its card, run by the sandbox.
enum TourAction { pasteSample }

enum TourPlacement { above, below, auto }

/// How a step moves on.
sealed class TourAdvance {
  const TourAdvance();
}

/// A Next button.
class TapNext extends TourAdvance {
  const TapNext();
}

/// The user taps the highlighted control.
class TapTarget extends TourAdvance {
  const TapTarget();
}

/// The step ends when [event] happens.
class WaitFor extends TourAdvance {
  const WaitFor(this.event);
  final TourEvent event;
}

typedef TourText = String Function(AppLocalizations l);

@immutable
class TourStep {
  const TourStep({
    required this.id,
    required this.route,
    required this.title,
    required this.body,
    this.target,
    this.illustration,
    this.placement = TourPlacement.auto,
    this.advance = const TapNext(),
    this.action,
    this.checkpoint = true,
    this.interactive,
  });

  final String id;
  final TourRoute route;

  /// Null: a centred card with no spotlight.
  final TourTarget? target;
  final TourText title;
  final TourText body;
  final EmptyArt? illustration;
  final TourPlacement placement;
  final TourAdvance advance;
  final TourAction? action;

  /// Whether the tour can resume at this step on its own. Steps in the middle
  /// of a hands-on flow (a sheet the user opened) are not checkpoints.
  final bool checkpoint;

  /// Whether taps inside the spotlight reach the app. Defaults to
  /// [userDriven]; a Next step can opt in (type a value, then tap Next).
  final bool? interactive;

  /// The user, not the Next button, moves this step on.
  bool get userDriven => advance is! TapNext;

  bool get passThrough => interactive ?? userDriven;
}

@immutable
class TourDef {
  const TourDef({required this.id, required this.icon, required this.minutes, required this.name, required this.summary, required this.steps});
  final TourId id;
  final IconData icon;

  /// Rough duration shown in the hub.
  final double minutes;
  final TourText name;
  final TourText summary;
  final List<TourStep> steps;

  int indexOf(String stepId) => steps.indexWhere((s) => s.id == stepId);

  /// Where to resume after an interruption: the nearest checkpoint at or
  /// before [index] (a half-done "search, pick, add" restarts at search).
  int resumeIndex(int index) {
    var i = index.clamp(0, steps.length - 1);
    while (i > 0 && !steps[i].checkpoint) {
      i--;
    }
    return i;
  }
}

import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/features/tour/tour_models.dart';

/// Every tour, as data. Copy lives in lib/l10n/app_*.arb.
abstract final class Tours {
  static final all = <TourDef>[essentials, capture, foods, micros, engine, game, health];

  static TourDef byId(TourId id) => all.firstWhere((t) => t.id == id);

  static final essentials = TourDef(
    id: TourId.essentials,
    icon: FcIcons.sparkle,
    minutes: 3,
    name: (l) => l.tourEssentialsName,
    summary: (l) => l.tourEssentialsSummary,
    steps: [
      TourStep(id: 'ess.welcome', route: TourRoute.today, title: (l) => l.tEssWelcomeTitle, body: (l) => l.tEssWelcomeBody, illustration: EmptyArt.fig),
      TourStep(id: 'ess.ring', route: TourRoute.today, target: TourTarget.todayRing, title: (l) => l.tEssRingTitle, body: (l) => l.tEssRingBody),
      TourStep(id: 'ess.macros', route: TourRoute.today, target: TourTarget.todayMacros, title: (l) => l.tEssMacrosTitle, body: (l) => l.tEssMacrosBody),
      TourStep(id: 'ess.micros', route: TourRoute.today, target: TourTarget.todayMicros, title: (l) => l.tEssMicrosTitle, body: (l) => l.tEssMicrosBody),
      TourStep(id: 'ess.match', route: TourRoute.today, target: TourTarget.todayMatch, title: (l) => l.tEssMatchTitle, body: (l) => l.tEssMatchBody),
      TourStep(id: 'ess.projection', route: TourRoute.today, target: TourTarget.todayProjection, title: (l) => l.tEssProjectionTitle, body: (l) => l.tEssProjectionBody),
      TourStep(
        id: 'ess.add',
        route: TourRoute.today,
        target: TourTarget.todayAddFood,
        title: (l) => l.tEssAddTitle,
        body: (l) => l.tEssAddBody,
        placement: TourPlacement.above,
        advance: const TapTarget(),
      ),
      TourStep(
        id: 'ess.ways',
        route: TourRoute.log,
        target: TourTarget.logWays,
        title: (l) => l.tEssWaysTitle,
        body: (l) => l.tEssWaysBody,
        placement: TourPlacement.below,
        checkpoint: false,
      ),
      TourStep(
        id: 'ess.search',
        route: TourRoute.log,
        target: TourTarget.logSearch,
        title: (l) => l.tEssSearchTitle,
        body: (l) => l.tEssSearchBody,
        placement: TourPlacement.below,
        advance: const WaitFor(TourEvent.searchResults),
        checkpoint: false,
      ),
      TourStep(
        id: 'ess.pick',
        route: TourRoute.log,
        target: TourTarget.logFirstResult,
        title: (l) => l.tEssPickTitle,
        body: (l) => l.tEssPickBody,
        advance: const TapTarget(),
        checkpoint: false,
      ),
      TourStep(
        id: 'ess.grams',
        route: TourRoute.log,
        target: TourTarget.addGrams,
        title: (l) => l.tEssGramsTitle,
        body: (l) => l.tEssGramsBody,
        placement: TourPlacement.above,
        checkpoint: false,
        interactive: true,
      ),
      TourStep(
        id: 'ess.addIt',
        route: TourRoute.log,
        target: TourTarget.addButton,
        title: (l) => l.tEssAddItTitle,
        body: (l) => l.tEssAddItBody,
        placement: TourPlacement.above,
        advance: const WaitFor(TourEvent.foodLogged),
        checkpoint: false,
      ),
      TourStep(id: 'ess.quests', route: TourRoute.today, target: TourTarget.todayQuests, title: (l) => l.tEssQuestsTitle, body: (l) => l.tEssQuestsBody),
      TourStep(
        id: 'ess.close',
        route: TourRoute.today,
        target: TourTarget.todayCloseDay,
        title: (l) => l.tEssCloseTitle,
        body: (l) => l.tEssCloseBody,
        placement: TourPlacement.above,
        advance: const WaitFor(TourEvent.dayClosed),
      ),
      TourStep(
        id: 'ess.reveal',
        route: TourRoute.today,
        target: TourTarget.revealResult,
        title: (l) => l.tEssRevealTitle,
        body: (l) => l.tEssRevealBody,
        checkpoint: false,
      ),
      TourStep(id: 'ess.next', route: TourRoute.settings, target: TourTarget.settingsTour, title: (l) => l.tEssNextTitle, body: (l) => l.tEssNextBody),
    ],
  );

  static final capture = TourDef(
    id: TourId.capture,
    icon: FcIcons.ai,
    minutes: 2,
    name: (l) => l.tourCaptureName,
    summary: (l) => l.tourCaptureSummary,
    steps: [
      TourStep(
        id: 'cap.prompt',
        route: TourRoute.capturePrompt,
        target: TourTarget.promptCopy,
        title: (l) => l.tCapPromptTitle,
        body: (l) => l.tCapPromptBody,
        placement: TourPlacement.above,
        advance: const TapTarget(),
      ),
      TourStep(id: 'cap.photo', route: TourRoute.capturePrompt, target: TourTarget.promptSteps, title: (l) => l.tCapPhotoTitle, body: (l) => l.tCapPhotoBody),
      TourStep(
        id: 'cap.sample',
        route: TourRoute.today,
        title: (l) => l.tCapSampleTitle,
        body: (l) => l.tCapSampleBody,
        illustration: EmptyArt.plate,
        advance: const WaitFor(TourEvent.reviewOpened),
        action: TourAction.pasteSample,
      ),
      TourStep(id: 'cap.warn', route: TourRoute.captureReview, target: TourTarget.reviewWarning, title: (l) => l.tCapWarnTitle, body: (l) => l.tCapWarnBody),
      TourStep(id: 'cap.conf', route: TourRoute.captureReview, target: TourTarget.reviewConfidence, title: (l) => l.tCapConfTitle, body: (l) => l.tCapConfBody),
      TourStep(id: 'cap.verified', route: TourRoute.captureReview, target: TourTarget.reviewMatch, title: (l) => l.tCapVerifiedTitle, body: (l) => l.tCapVerifiedBody),
      TourStep(id: 'cap.saveFood', route: TourRoute.captureReview, target: TourTarget.reviewSaveFood, title: (l) => l.tCapSaveFoodTitle, body: (l) => l.tCapSaveFoodBody),
      TourStep(
        id: 'cap.save',
        route: TourRoute.captureReview,
        target: TourTarget.reviewSave,
        title: (l) => l.tCapSaveTitle,
        body: (l) => l.tCapSaveBody,
        placement: TourPlacement.above,
        advance: const WaitFor(TourEvent.captureSaved),
      ),
      TourStep(id: 'cap.done', route: TourRoute.today, title: (l) => l.tCapDoneTitle, body: (l) => l.tCapDoneBody, illustration: EmptyArt.fig),
    ],
  );

  static final foods = TourDef(
    id: TourId.foods,
    icon: FcIcons.recipe,
    minutes: 2,
    name: (l) => l.tourFoodsName,
    summary: (l) => l.tourFoodsSummary,
    steps: [
      TourStep(id: 'food.badges', route: TourRoute.log, target: TourTarget.logFilters, title: (l) => l.tFoodBadgesTitle, body: (l) => l.tFoodBadgesBody, placement: TourPlacement.below),
      TourStep(id: 'food.cooked', route: TourRoute.recipeComposer, target: TourTarget.recipeCookedWeight, title: (l) => l.tFoodCookedTitle, body: (l) => l.tFoodCookedBody),
      TourStep(id: 'food.ingredients', route: TourRoute.recipeComposer, target: TourTarget.recipeIngredients, title: (l) => l.tFoodIngredientsTitle, body: (l) => l.tFoodIngredientsBody),
      TourStep(id: 'food.servings', route: TourRoute.recipeComposer, target: TourTarget.recipeServings, title: (l) => l.tFoodServingsTitle, body: (l) => l.tFoodServingsBody),
      TourStep(id: 'food.templates', route: TourRoute.log, target: TourTarget.logTemplates, title: (l) => l.tFoodTemplatesTitle, body: (l) => l.tFoodTemplatesBody),
    ],
  );

  static final micros = TourDef(
    id: TourId.micros,
    icon: FcIcons.carrot,
    minutes: 1.5,
    name: (l) => l.tourMicrosName,
    summary: (l) => l.tourMicrosSummary,
    steps: [
      TourStep(id: 'mic.strip', route: TourRoute.today, target: TourTarget.todayMicros, title: (l) => l.tMicStripTitle, body: (l) => l.tMicStripBody),
      TourStep(id: 'mic.unknown', route: TourRoute.today, target: TourTarget.todayMicroChip, title: (l) => l.tMicUnknownTitle, body: (l) => l.tMicUnknownBody),
      TourStep(id: 'mic.gap', route: TourRoute.pantry, target: TourTarget.pantryShelf, title: (l) => l.tMicGapTitle, body: (l) => l.tMicGapBody),
      TourStep(id: 'mic.limit', route: TourRoute.pantry, target: TourTarget.pantryTable, title: (l) => l.tMicLimitTitle, body: (l) => l.tMicLimitBody, placement: TourPlacement.below),
      TourStep(id: 'mic.heat', route: TourRoute.progress, target: TourTarget.progressHeatmap, title: (l) => l.tMicHeatTitle, body: (l) => l.tMicHeatBody),
      TourStep(id: 'mic.codex', route: TourRoute.game, target: TourTarget.gameCodex, title: (l) => l.tMicCodexTitle, body: (l) => l.tMicCodexBody),
    ],
  );

  static final engine = TourDef(
    id: TourId.engine,
    icon: FcIcons.chart,
    minutes: 2,
    name: (l) => l.tourEngineName,
    summary: (l) => l.tourEngineSummary,
    steps: [
      TourStep(id: 'eng.trend', route: TourRoute.progress, target: TourTarget.progressChart, title: (l) => l.tEngTrendTitle, body: (l) => l.tEngTrendBody),
      TourStep(id: 'eng.jumps', route: TourRoute.progress, target: TourTarget.progressStats, title: (l) => l.tEngJumpsTitle, body: (l) => l.tEngJumpsBody),
      TourStep(id: 'eng.tdee', route: TourRoute.progress, target: TourTarget.progressTdee, title: (l) => l.tEngTdeeTitle, body: (l) => l.tEngTdeeBody),
      TourStep(id: 'eng.drift', route: TourRoute.progress, target: TourTarget.progressEngineState, title: (l) => l.tEngDriftTitle, body: (l) => l.tEngDriftBody),
      TourStep(id: 'eng.walks', route: TourRoute.today, target: TourTarget.todayQuests, title: (l) => l.tEngWalksTitle, body: (l) => l.tEngWalksBody),
      TourStep(id: 'eng.checkin', route: TourRoute.progress, target: TourTarget.progressWeeklyReview, title: (l) => l.tEngCheckinTitle, body: (l) => l.tEngCheckinBody),
    ],
  );

  static final game = TourDef(
    id: TourId.game,
    icon: FcIcons.crown,
    minutes: 1.5,
    name: (l) => l.tourGameName,
    summary: (l) => l.tourGameSummary,
    steps: [
      TourStep(id: 'game.rank', route: TourRoute.game, target: TourTarget.gameRank, title: (l) => l.tGameRankTitle, body: (l) => l.tGameRankBody),
      TourStep(id: 'game.streaks', route: TourRoute.game, target: TourTarget.gameStreaks, title: (l) => l.tGameStreakTitle, body: (l) => l.tGameStreakBody),
      TourStep(id: 'game.boss', route: TourRoute.game, target: TourTarget.gameBoss, title: (l) => l.tGameBossTitle, body: (l) => l.tGameBossBody),
      TourStep(id: 'game.achievements', route: TourRoute.game, target: TourTarget.gameAchievements, title: (l) => l.tGameAchTitle, body: (l) => l.tGameAchBody),
      TourStep(id: 'game.rest', route: TourRoute.today, target: TourTarget.todayDayMenu, title: (l) => l.tGameRestTitle, body: (l) => l.tGameRestBody, placement: TourPlacement.below),
    ],
  );

  static final health = TourDef(
    id: TourId.health,
    icon: FcIcons.health,
    minutes: 1.5,
    name: (l) => l.tourHealthName,
    summary: (l) => l.tourHealthSummary,
    steps: [
      TourStep(id: 'health.connect', route: TourRoute.healthSettings, target: TourTarget.healthConnect, title: (l) => l.tHealthConnectTitle, body: (l) => l.tHealthConnectBody),
      TourStep(id: 'health.status', route: TourRoute.healthSettings, target: TourTarget.healthStatus, title: (l) => l.tHealthStatusTitle, body: (l) => l.tHealthStatusBody),
      TourStep(id: 'health.types', route: TourRoute.reminders, target: TourTarget.remindersTypes, title: (l) => l.tHealthTypesTitle, body: (l) => l.tHealthTypesBody),
      TourStep(id: 'health.quiet', route: TourRoute.reminders, target: TourTarget.remindersQuiet, title: (l) => l.tHealthQuietTitle, body: (l) => l.tHealthQuietBody, placement: TourPlacement.below),
      TourStep(id: 'health.backup', route: TourRoute.settings, target: TourTarget.settingsBackup, title: (l) => l.tHealthBackupTitle, body: (l) => l.tHealthBackupBody),
    ],
  );
}

/// The "?" in a screen's bar starts the tour that covers it, at the first
/// step about that screen.
enum TourHelpTopic {
  captureReview(TourId.capture, 'cap.warn'),
  recipeComposer(TourId.foods, 'food.cooked'),
  progress(TourId.engine, 'eng.trend'),
  game(TourId.game, 'game.rank');

  const TourHelpTopic(this.tour, this.stepId);
  final TourId tour;
  final String stepId;
}

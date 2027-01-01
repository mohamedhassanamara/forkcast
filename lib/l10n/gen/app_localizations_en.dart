// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tourHubTitle => 'Tours';

  @override
  String get tourHubIntro =>
      'Short guided tours. They run on a practice copy with sample data, so nothing you do there touches your own logs.';

  @override
  String tourMinutes(String minutes) {
    return 'About $minutes min';
  }

  @override
  String tourStepsCount(int count) {
    return '$count steps';
  }

  @override
  String get tourCompleted => 'Completed';

  @override
  String tourResumeAt(int step) {
    return 'Continue from step $step';
  }

  @override
  String get tourNext => 'Next';

  @override
  String get tourBack => 'Back';

  @override
  String get tourSkip => 'Skip tour';

  @override
  String get tourDone => 'Done';

  @override
  String tourProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String tourProgressSemantics(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get tourDoItHint => 'Do it on screen to continue.';

  @override
  String get tourBanner => 'Tour mode. Your data is safe.';

  @override
  String get tourPreparing => 'Setting up a practice copy';

  @override
  String get tourPreparingBody =>
      'Sample data only. Your own logs stay as they are.';

  @override
  String get tourOfferTitle => 'Want a 3-minute tour?';

  @override
  String get tourOfferBody =>
      'See the essentials on a practice copy with sample data. You can find every tour later in Settings, under Help.';

  @override
  String get tourOfferStart => 'Start tour';

  @override
  String get tourOfferLater => 'Later';

  @override
  String get tourHintBody => 'The 3-minute tour is ready whenever you are.';

  @override
  String get tourHintAction => 'Take the tour';

  @override
  String get tourHelpLabel => 'Tour for this screen';

  @override
  String get tourDismiss => 'Dismiss';

  @override
  String get settingsHelpHeader => 'Help';

  @override
  String get settingsTakeTour => 'Take a tour';

  @override
  String get settingsTakeTourSub => 'Guided tours on sample data';

  @override
  String get tourCopyNoop => 'Tour mode: nothing was copied';

  @override
  String get tourPasteSample => 'Paste sample lunch';

  @override
  String get tourEssentialsName => 'The essentials';

  @override
  String get tourEssentialsSummary =>
      'Today, logging, quests and closing your day';

  @override
  String get tourCaptureName => 'Paste from AI chat';

  @override
  String get tourCaptureSummary => 'Photo to logged meal in one paste';

  @override
  String get tourFoodsName => 'Foods and recipes';

  @override
  String get tourFoodsSummary =>
      'Where foods come from, cooking and usual meals';

  @override
  String get tourMicrosName => 'The pantry';

  @override
  String get tourMicrosSummary => 'Vitamins and minerals as jars';

  @override
  String get tourEngineName => 'The smart part';

  @override
  String get tourEngineSummary => 'Trend, what you burn and why targets move';

  @override
  String get tourGameName => 'The game';

  @override
  String get tourGameSummary => 'Season, medals, streaks and the Plateau Boss';

  @override
  String get tourHealthName => 'Health and reminders';

  @override
  String get tourHealthSummary => 'Sync, reminders and backups';

  @override
  String get tEssWelcomeTitle => 'Welcome to Forkcast';

  @override
  String get tEssWelcomeBody =>
      'This is a practice copy with 60 days of sample data. Tap freely, your own data stays untouched.';

  @override
  String get tEssRingTitle => 'Your plate today';

  @override
  String get tEssRingBody =>
      'Everything you log lands on the plate. The big number is what you have left, and what you ate is under it.';

  @override
  String get tEssMacrosTitle => 'Protein, carbs and fat';

  @override
  String get tEssMacrosBody =>
      'Each shows what is left, then what you ate. Protein helps you keep muscle.';

  @override
  String get tEssMicrosTitle => 'Your emptiest jars';

  @override
  String get tEssMicrosBody =>
      'Each jar is a vitamin or mineral. Tap one to see what fills it, or open the whole pantry.';

  @override
  String get tEssMatchTitle => 'Every day is a match';

  @override
  String get tEssMatchBody =>
      'A closed day ends as a Win, Draw or Loss. This line tells you where today is heading.';

  @override
  String get tEssProjectionTitle => 'It changes as you eat';

  @override
  String get tEssProjectionBody =>
      'It names the one thing that helps most right now. Log something and it updates.';

  @override
  String get tEssAddTitle => 'Let\'s log a food';

  @override
  String get tEssAddBody => 'Tap the big plus to find a food.';

  @override
  String get tEssSearchTitle => 'Search for yogurt';

  @override
  String get tEssSearchBody =>
      'Tap the search field and type greek yogurt. Typos are fine.';

  @override
  String get tEssPickTitle => 'Pick the food';

  @override
  String get tEssPickBody =>
      'Tap the Greek yogurt. The check mark means the values are verified.';

  @override
  String get tEssGramsTitle => 'Set 150 grams';

  @override
  String get tEssGramsBody =>
      'Push the dial, or tap the number and type 150. Then tap Next.';

  @override
  String get tEssAddItTitle => 'Add it';

  @override
  String get tEssAddItBody => 'Tap Add to log it to this meal.';

  @override
  String get tEssWaysTitle => 'Pick your way in';

  @override
  String get tEssWaysBody =>
      'Take a photo, paste your AI chat\'s answer about a meal, or add just the calories. Let\'s search this time.';

  @override
  String get tEssQuestsTitle => 'Quests and walks';

  @override
  String get tEssQuestsBody =>
      'Small goals earn XP and coins. A walk ticks itself off when Health sees the steps.';

  @override
  String get tEssCloseTitle => 'Close your day';

  @override
  String get tEssCloseBody =>
      'When you\'re done eating, close the day and lift the lid. Try it now.';

  @override
  String get tEssRevealTitle => 'Your match result';

  @override
  String get tEssRevealBody =>
      'Wins come from eating enough, moving and logging honestly. Never from eating as little as possible.';

  @override
  String get tEssNextTitle => 'Where to go next';

  @override
  String get tEssNextBody =>
      'Every tour lives here, under Help. Each one takes about two minutes.';

  @override
  String get tCapPromptTitle => 'Copy the prompt once';

  @override
  String get tCapPromptBody =>
      'It teaches the AI how to answer. In the tour, nothing is copied.';

  @override
  String get tCapPhotoTitle => 'Send a photo';

  @override
  String get tCapPhotoBody =>
      'Send your AI chat a photo of your plate. Then copy its answer and come back.';

  @override
  String get tCapSampleTitle => 'Try a sample lunch';

  @override
  String get tCapSampleBody =>
      'Here is a ready-made reply for a Tunisian lunch: couscous with chicken, bread and olive oil. Tap Paste sample lunch.';

  @override
  String get tCapWarnTitle => 'Only what needs you';

  @override
  String get tCapWarnBody =>
      'Foods that look right stay quiet. This one\'s calories don\'t add up from protein, carbs and fat.';

  @override
  String get tCapConfTitle => 'When the AI wasn\'t sure';

  @override
  String get tCapConfBody =>
      'Check the portion before you save. Forkcast remembers your correction for next time.';

  @override
  String get tCapVerifiedTitle => 'Swap in verified values';

  @override
  String get tCapVerifiedBody =>
      'A measured food matches this one. You see what changes before you swap.';

  @override
  String get tCapSaveFoodTitle => 'Save as a food';

  @override
  String get tCapSaveFoodBody =>
      'Keep a food you\'ll eat again. Then you\'ll find it in search.';

  @override
  String get tCapSaveTitle => 'Save the meal';

  @override
  String get tCapSaveBody => 'Tap the button to log everything you kept.';

  @override
  String get tCapDoneTitle => 'That\'s the whole loop';

  @override
  String get tCapDoneBody =>
      'Photo, copy, paste, save. Good captures need a single tap.';

  @override
  String get tFoodBadgesTitle => 'Where foods come from';

  @override
  String get tFoodBadgesBody =>
      'Verified foods have measured values. My foods are the ones you made or kept, and Tempo foods leave after 24 hours.';

  @override
  String get tFoodCookedTitle => 'Weigh the finished pot';

  @override
  String get tFoodCookedBody =>
      'Water boils off or soaks in, so the cooked weight differs. With it, every portion you weigh is right.';

  @override
  String get tFoodIngredientsTitle => 'Drop in the ingredients';

  @override
  String get tFoodIngredientsBody =>
      'They land in the dish and the totals move. A recipe can even include another recipe.';

  @override
  String get tFoodServingsTitle => 'Servings or grams';

  @override
  String get tFoodServingsBody =>
      'Log a recipe by servings or by the grams on your plate. Both stay accurate.';

  @override
  String get tFoodTemplatesTitle => 'Your meals, one tap';

  @override
  String get tFoodTemplatesBody =>
      'Save a meal you eat often. It waits here, and what you usually eat shows up by itself.';

  @override
  String get tMicStripTitle => 'Lowest jars first';

  @override
  String get tMicStripBody =>
      'Each jar fills toward today\'s target. The emptiest ones stand here.';

  @override
  String get tMicUnknownTitle => 'Unknown is not zero';

  @override
  String get tMicUnknownBody =>
      'Many foods don\'t list every nutrient. Those jars say unknown and are never counted as empty.';

  @override
  String get tMicGapTitle => 'From gap to plate';

  @override
  String get tMicGapBody =>
      'Tap any jar to see the foods and supplements that fill it. The plus logs one right away.';

  @override
  String get tMicLimitTitle => 'Prefer numbers?';

  @override
  String get tMicLimitBody =>
      'This opens every nutrient as a figure. It also warns you above a safe upper limit.';

  @override
  String get tMicHeatTitle => 'Two weeks at a glance';

  @override
  String get tMicHeatBody =>
      'One square a day, stronger when the jar was fuller. Look for patterns, not perfect days.';

  @override
  String get tMicCodexTitle => 'The Codex';

  @override
  String get tMicCodexBody =>
      'Fill a jar on enough days and it earns a lid. Bronze, then silver, then gold.';

  @override
  String get tEngTrendTitle => 'Trend, not daily weight';

  @override
  String get tEngTrendBody =>
      'The dots are your weigh-ins. The line is what your weight is really doing.';

  @override
  String get tEngJumpsTitle => 'Daily jumps don\'t matter';

  @override
  String get tEngJumpsBody =>
      'A kilo up overnight is usually water. Watch the trend over weeks instead.';

  @override
  String get tEngTdeeTitle => 'What you really burn';

  @override
  String get tEngTdeeBody =>
      'Forkcast learns this from your meals and your trend. It also says how sure it is.';

  @override
  String get tEngDriftTitle => 'Every change, explained';

  @override
  String get tEngDriftBody =>
      'When your target moves, you see what changed, why, and which data caused it.';

  @override
  String get tEngWalksTitle => 'Walks before cuts';

  @override
  String get tEngWalksBody =>
      'When you drift, Forkcast suggests walks first. Calories only move if that isn\'t enough.';

  @override
  String get tEngCheckinTitle => 'Your week as a story';

  @override
  String get tEngCheckinBody =>
      'Five short pages, once a week. They end with a plan for the next one.';

  @override
  String get tGameRankTitle => 'Your medal';

  @override
  String get tGameRankBody =>
      'Turn it with your finger. Logging, quests and good days earn the XP for the next one.';

  @override
  String get tGameStreakTitle => 'Streaks and shields';

  @override
  String get tGameStreakBody =>
      'A shield protects your streak on a missed day. After a break, a comeback quest helps you restart.';

  @override
  String get tGameBossTitle => 'The Plateau Boss';

  @override
  String get tGameBossBody =>
      'When your trend stalls, he moves in. Steady days beat him, never eating less.';

  @override
  String get tGameAchTitle => 'Achievements';

  @override
  String get tGameAchBody =>
      'Badges mark milestones along the way. They\'re just for fun.';

  @override
  String get tGameRestTitle => 'Rest or sick day';

  @override
  String get tGameRestBody =>
      'Use this menu to mark a rest or sick day. Your streak stays safe and the day isn\'t scored.';

  @override
  String get tHealthConnectTitle => 'Apple Health, both ways';

  @override
  String get tHealthConnectBody =>
      'Forkcast reads weight, steps, sleep, heart rate and workouts. It writes your meals, water and weigh-ins.';

  @override
  String get tHealthStatusTitle => 'Sync status';

  @override
  String get tHealthStatusBody =>
      'This shows whether Health is connected and when it last synced. Writes that fail retry by themselves.';

  @override
  String get tHealthTypesTitle => 'Pick your reminders';

  @override
  String get tHealthTypesBody =>
      'Turn each nudge on or off: weigh-ins, meals, water, walks, closing the day and check-ins.';

  @override
  String get tHealthQuietTitle => 'Quiet hours, daily cap';

  @override
  String get tHealthQuietBody =>
      'Reminders never arrive during quiet hours, and at most six a day. Ignored ones slow down on their own.';

  @override
  String get tHealthBackupTitle => 'Back up your data';

  @override
  String get tHealthBackupBody =>
      'Export everything to one file you keep. Import it on a new phone.';
}

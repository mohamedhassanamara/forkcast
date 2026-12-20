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
  String get tourBanner => 'Tour mode — your data is safe';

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
  String get tourCaptureName => 'Capture with AI';

  @override
  String get tourCaptureSummary => 'Photo to logged meal in one paste';

  @override
  String get tourFoodsName => 'Foods & recipes';

  @override
  String get tourFoodsSummary => 'Badges, recipes, servings and templates';

  @override
  String get tourMicrosName => 'Micronutrients';

  @override
  String get tourMicrosSummary => 'Vitamins, minerals and honest gaps';

  @override
  String get tourEngineName => 'Weight & the smart engine';

  @override
  String get tourEngineSummary => 'Trend, adaptive TDEE and check-ins';

  @override
  String get tourGameName => 'The game';

  @override
  String get tourGameSummary => 'XP, ranks, streaks and the Plateau Boss';

  @override
  String get tourHealthName => 'Apple Health & reminders';

  @override
  String get tourHealthSummary => 'Sync, reminders and backups';

  @override
  String get tEssWelcomeTitle => 'Welcome to Forkcast';

  @override
  String get tEssWelcomeBody =>
      'This is a practice copy with 60 days of sample data. Tap freely, your own data stays untouched.';

  @override
  String get tEssRingTitle => 'Your calories today';

  @override
  String get tEssRingBody =>
      'The ring fills as you log. The big number is what you have left today.';

  @override
  String get tEssMacrosTitle => 'Protein, carbs and fat';

  @override
  String get tEssMacrosBody =>
      'Each bar shows today\'s grams against your target. Protein helps you keep muscle.';

  @override
  String get tEssMicrosTitle => 'Vitamins and minerals';

  @override
  String get tEssMicrosBody =>
      'The small rings show the nutrients you are lowest on today. Tap the strip for the full table.';

  @override
  String get tEssMatchTitle => 'Every day is a match';

  @override
  String get tEssMatchBody =>
      'A good day ends as a Win, Draw or Loss. The live badge shows where today is heading.';

  @override
  String get tEssProjectionTitle => 'The live projection';

  @override
  String get tEssProjectionBody =>
      'This line guesses today\'s result if you carry on as you are. It updates every time you log.';

  @override
  String get tEssAddTitle => 'Let\'s log a food';

  @override
  String get tEssAddBody => 'Tap Add food to open the food search.';

  @override
  String get tEssSearchTitle => 'Search for yogurt';

  @override
  String get tEssSearchBody => 'Tap the search field and type greek yogurt.';

  @override
  String get tEssPickTitle => 'Pick the food';

  @override
  String get tEssPickBody =>
      'Tap the Greek yogurt result. Its badge shows it comes from verified data.';

  @override
  String get tEssGramsTitle => 'Set 150 grams';

  @override
  String get tEssGramsBody =>
      'Type 150, or use the minus and plus buttons. Then tap Next.';

  @override
  String get tEssAddItTitle => 'Add it';

  @override
  String get tEssAddItBody => 'Tap Add to log it to this meal.';

  @override
  String get tEssPasteTitle => 'Paste capture';

  @override
  String get tEssPasteBody =>
      'Copy a meal reply from any AI chat, then tap Paste. One tap logs the whole meal.';

  @override
  String get tEssQuestsTitle => 'Quests and walks';

  @override
  String get tEssQuestsBody =>
      'Small daily goals earn XP. Walk quests suggest a short walk at a time that suits your day.';

  @override
  String get tEssCloseTitle => 'Close your day';

  @override
  String get tEssCloseBody =>
      'When you\'re done eating, close the day to score it. Try it now.';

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
      'This prompt tells any AI chat how to reply. In the tour, nothing is copied.';

  @override
  String get tCapPhotoTitle => 'Send a photo';

  @override
  String get tCapPhotoBody =>
      'Send a photo of your meal to your AI chat. Then copy its reply and come back.';

  @override
  String get tCapSampleTitle => 'Try a sample lunch';

  @override
  String get tCapSampleBody =>
      'Here is a ready-made reply for a Tunisian lunch: couscous with chicken, bread and olive oil. Tap Paste sample lunch.';

  @override
  String get tCapWarnTitle => 'Warnings worth a look';

  @override
  String get tCapWarnBody =>
      'Forkcast checks the numbers. Here the calories don\'t add up from the protein, carbs and fat.';

  @override
  String get tCapConfTitle => 'How sure the AI was';

  @override
  String get tCapConfBody =>
      'A low score means the AI was unsure. Check the portion before you save.';

  @override
  String get tCapVerifiedTitle => 'Use verified values?';

  @override
  String get tCapVerifiedBody =>
      'When a verified food matches, you can swap in its measured values with one tap.';

  @override
  String get tCapSaveFoodTitle => 'Save as a food';

  @override
  String get tCapSaveFoodBody =>
      'Tap this to keep the item, so you can find it in search later.';

  @override
  String get tCapSaveTitle => 'Save the meal';

  @override
  String get tCapSaveBody => 'Tap the button to log everything you kept.';

  @override
  String get tCapDoneTitle => 'That\'s the whole loop';

  @override
  String get tCapDoneBody =>
      'Photo, paste, review, save. Most meals take under a minute.';

  @override
  String get tFoodBadgesTitle => 'Where foods come from';

  @override
  String get tFoodBadgesBody =>
      'Verified foods use lab data, AI foods come from captures. Mine are the foods you made yourself.';

  @override
  String get tFoodCookedTitle => 'Recipes by cooked weight';

  @override
  String get tFoodCookedBody =>
      'Weigh the pot after cooking. Forkcast spreads the nutrients over that weight.';

  @override
  String get tFoodIngredientsTitle => 'Ingredients by weight';

  @override
  String get tFoodIngredientsBody =>
      'Add foods by grams. A recipe can even include another recipe.';

  @override
  String get tFoodServingsTitle => 'Servings or grams';

  @override
  String get tFoodServingsBody =>
      'Log a recipe by servings or by the grams on your plate. Both stay accurate.';

  @override
  String get tFoodTemplatesTitle => 'Meal templates';

  @override
  String get tFoodTemplatesBody =>
      'Save a meal you eat often. Log it again with one tap.';

  @override
  String get tMicStripTitle => 'The micro strip';

  @override
  String get tMicStripBody =>
      'It puts the nutrients you are lowest on first. That tells you what to add next.';

  @override
  String get tMicUnknownTitle => 'Unknown is not zero';

  @override
  String get tMicUnknownBody =>
      'A faint ring means some foods had no data for that nutrient. Forkcast never counts missing data as zero.';

  @override
  String get tMicGapTitle => 'Fix a gap';

  @override
  String get tMicGapBody =>
      'These foods would close your biggest gap. Tap one to log it.';

  @override
  String get tMicLimitTitle => 'Upper limits';

  @override
  String get tMicLimitBody =>
      'Some nutrients have a safe upper limit, the most you should get daily. The full table warns you if you go over.';

  @override
  String get tMicHeatTitle => 'Two weeks at a glance';

  @override
  String get tMicHeatBody =>
      'The heatmap shows which nutrients you reached each day. Look for patterns, not perfect days.';

  @override
  String get tMicCodexTitle => 'The Codex';

  @override
  String get tMicCodexBody =>
      'Reach a nutrient often and its card levels up. Bronze, then Silver, then Gold.';

  @override
  String get tEngTrendTitle => 'Trend, not daily weight';

  @override
  String get tEngTrendBody =>
      'Dots are your weigh-ins. The line is the trend, which smooths out water and salt swings.';

  @override
  String get tEngJumpsTitle => 'Daily jumps don\'t matter';

  @override
  String get tEngJumpsBody =>
      'A kilo up overnight is usually water. Watch the trend over weeks instead.';

  @override
  String get tEngTdeeTitle => 'Your real daily burn';

  @override
  String get tEngTdeeBody =>
      'TDEE is the energy you use in a day. Forkcast learns yours from your intake and trend, and shows how sure it is.';

  @override
  String get tEngDriftTitle => 'When progress stalls';

  @override
  String get tEngDriftBody =>
      'The engine notices when your trend drifts from the plan. It tells you plainly what it sees.';

  @override
  String get tEngWalksTitle => 'Walks before cuts';

  @override
  String get tEngWalksBody =>
      'When you stall, Forkcast first suggests extra walks. It lowers calories only if that isn\'t enough.';

  @override
  String get tEngCheckinTitle => 'Weekly check-in';

  @override
  String get tEngCheckinBody =>
      'Once a week your targets are reviewed. Everyone responds differently, so changes stay small.';

  @override
  String get tGameRankTitle => 'XP, levels and ranks';

  @override
  String get tGameRankBody =>
      'Logging, quests and good days earn XP. Each rank has divisions, so there\'s always a next step.';

  @override
  String get tGameStreakTitle => 'Streaks and shields';

  @override
  String get tGameStreakBody =>
      'A shield protects your streak on a missed day. After a break, a comeback quest helps you restart.';

  @override
  String get tGameBossTitle => 'The Plateau Boss';

  @override
  String get tGameBossBody =>
      'When your trend stalls, a Boss appears. Steady days beat it, not eating less.';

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
      'Forkcast reads weight, steps, sleep, heart rate and workouts. It writes your meals and weigh-ins.';

  @override
  String get tHealthStatusTitle => 'Sync status';

  @override
  String get tHealthStatusBody =>
      'This shows whether Health is connected and when it last synced. Writes that fail retry by themselves.';

  @override
  String get tHealthTypesTitle => 'Pick your reminders';

  @override
  String get tHealthTypesBody =>
      'Turn each nudge on or off: weigh-ins, meals, walks, closing the day and check-ins.';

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

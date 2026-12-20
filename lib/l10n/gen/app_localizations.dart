import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @tourHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Tours'**
  String get tourHubTitle;

  /// No description provided for @tourHubIntro.
  ///
  /// In en, this message translates to:
  /// **'Short guided tours. They run on a practice copy with sample data, so nothing you do there touches your own logs.'**
  String get tourHubIntro;

  /// No description provided for @tourMinutes.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} min'**
  String tourMinutes(String minutes);

  /// No description provided for @tourStepsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} steps'**
  String tourStepsCount(int count);

  /// No description provided for @tourCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tourCompleted;

  /// No description provided for @tourResumeAt.
  ///
  /// In en, this message translates to:
  /// **'Continue from step {step}'**
  String tourResumeAt(int step);

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tourBack;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip tour'**
  String get tourSkip;

  /// No description provided for @tourDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tourDone;

  /// No description provided for @tourProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String tourProgress(int current, int total);

  /// No description provided for @tourProgressSemantics.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String tourProgressSemantics(int current, int total);

  /// No description provided for @tourDoItHint.
  ///
  /// In en, this message translates to:
  /// **'Do it on screen to continue.'**
  String get tourDoItHint;

  /// No description provided for @tourBanner.
  ///
  /// In en, this message translates to:
  /// **'Tour mode — your data is safe'**
  String get tourBanner;

  /// No description provided for @tourPreparing.
  ///
  /// In en, this message translates to:
  /// **'Setting up a practice copy'**
  String get tourPreparing;

  /// No description provided for @tourPreparingBody.
  ///
  /// In en, this message translates to:
  /// **'Sample data only. Your own logs stay as they are.'**
  String get tourPreparingBody;

  /// No description provided for @tourOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Want a 3-minute tour?'**
  String get tourOfferTitle;

  /// No description provided for @tourOfferBody.
  ///
  /// In en, this message translates to:
  /// **'See the essentials on a practice copy with sample data. You can find every tour later in Settings, under Help.'**
  String get tourOfferBody;

  /// No description provided for @tourOfferStart.
  ///
  /// In en, this message translates to:
  /// **'Start tour'**
  String get tourOfferStart;

  /// No description provided for @tourOfferLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get tourOfferLater;

  /// No description provided for @tourHintBody.
  ///
  /// In en, this message translates to:
  /// **'The 3-minute tour is ready whenever you are.'**
  String get tourHintBody;

  /// No description provided for @tourHintAction.
  ///
  /// In en, this message translates to:
  /// **'Take the tour'**
  String get tourHintAction;

  /// No description provided for @tourHelpLabel.
  ///
  /// In en, this message translates to:
  /// **'Tour for this screen'**
  String get tourHelpLabel;

  /// No description provided for @tourDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get tourDismiss;

  /// No description provided for @settingsHelpHeader.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelpHeader;

  /// No description provided for @settingsTakeTour.
  ///
  /// In en, this message translates to:
  /// **'Take a tour'**
  String get settingsTakeTour;

  /// No description provided for @settingsTakeTourSub.
  ///
  /// In en, this message translates to:
  /// **'Guided tours on sample data'**
  String get settingsTakeTourSub;

  /// No description provided for @tourCopyNoop.
  ///
  /// In en, this message translates to:
  /// **'Tour mode: nothing was copied'**
  String get tourCopyNoop;

  /// No description provided for @tourPasteSample.
  ///
  /// In en, this message translates to:
  /// **'Paste sample lunch'**
  String get tourPasteSample;

  /// No description provided for @tourEssentialsName.
  ///
  /// In en, this message translates to:
  /// **'The essentials'**
  String get tourEssentialsName;

  /// No description provided for @tourEssentialsSummary.
  ///
  /// In en, this message translates to:
  /// **'Today, logging, quests and closing your day'**
  String get tourEssentialsSummary;

  /// No description provided for @tourCaptureName.
  ///
  /// In en, this message translates to:
  /// **'Capture with AI'**
  String get tourCaptureName;

  /// No description provided for @tourCaptureSummary.
  ///
  /// In en, this message translates to:
  /// **'Photo to logged meal in one paste'**
  String get tourCaptureSummary;

  /// No description provided for @tourFoodsName.
  ///
  /// In en, this message translates to:
  /// **'Foods & recipes'**
  String get tourFoodsName;

  /// No description provided for @tourFoodsSummary.
  ///
  /// In en, this message translates to:
  /// **'Badges, recipes, servings and templates'**
  String get tourFoodsSummary;

  /// No description provided for @tourMicrosName.
  ///
  /// In en, this message translates to:
  /// **'Micronutrients'**
  String get tourMicrosName;

  /// No description provided for @tourMicrosSummary.
  ///
  /// In en, this message translates to:
  /// **'Vitamins, minerals and honest gaps'**
  String get tourMicrosSummary;

  /// No description provided for @tourEngineName.
  ///
  /// In en, this message translates to:
  /// **'Weight & the smart engine'**
  String get tourEngineName;

  /// No description provided for @tourEngineSummary.
  ///
  /// In en, this message translates to:
  /// **'Trend, adaptive TDEE and check-ins'**
  String get tourEngineSummary;

  /// No description provided for @tourGameName.
  ///
  /// In en, this message translates to:
  /// **'The game'**
  String get tourGameName;

  /// No description provided for @tourGameSummary.
  ///
  /// In en, this message translates to:
  /// **'XP, ranks, streaks and the Plateau Boss'**
  String get tourGameSummary;

  /// No description provided for @tourHealthName.
  ///
  /// In en, this message translates to:
  /// **'Apple Health & reminders'**
  String get tourHealthName;

  /// No description provided for @tourHealthSummary.
  ///
  /// In en, this message translates to:
  /// **'Sync, reminders and backups'**
  String get tourHealthSummary;

  /// No description provided for @tEssWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Forkcast'**
  String get tEssWelcomeTitle;

  /// No description provided for @tEssWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'This is a practice copy with 60 days of sample data. Tap freely, your own data stays untouched.'**
  String get tEssWelcomeBody;

  /// No description provided for @tEssRingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your calories today'**
  String get tEssRingTitle;

  /// No description provided for @tEssRingBody.
  ///
  /// In en, this message translates to:
  /// **'The ring fills as you log. The big number is what you have left today.'**
  String get tEssRingBody;

  /// No description provided for @tEssMacrosTitle.
  ///
  /// In en, this message translates to:
  /// **'Protein, carbs and fat'**
  String get tEssMacrosTitle;

  /// No description provided for @tEssMacrosBody.
  ///
  /// In en, this message translates to:
  /// **'Each bar shows today\'s grams against your target. Protein helps you keep muscle.'**
  String get tEssMacrosBody;

  /// No description provided for @tEssMicrosTitle.
  ///
  /// In en, this message translates to:
  /// **'Vitamins and minerals'**
  String get tEssMicrosTitle;

  /// No description provided for @tEssMicrosBody.
  ///
  /// In en, this message translates to:
  /// **'The small rings show the nutrients you are lowest on today. Tap the strip for the full table.'**
  String get tEssMicrosBody;

  /// No description provided for @tEssMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Every day is a match'**
  String get tEssMatchTitle;

  /// No description provided for @tEssMatchBody.
  ///
  /// In en, this message translates to:
  /// **'A good day ends as a Win, Draw or Loss. The live badge shows where today is heading.'**
  String get tEssMatchBody;

  /// No description provided for @tEssProjectionTitle.
  ///
  /// In en, this message translates to:
  /// **'The live projection'**
  String get tEssProjectionTitle;

  /// No description provided for @tEssProjectionBody.
  ///
  /// In en, this message translates to:
  /// **'This line guesses today\'s result if you carry on as you are. It updates every time you log.'**
  String get tEssProjectionBody;

  /// No description provided for @tEssAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s log a food'**
  String get tEssAddTitle;

  /// No description provided for @tEssAddBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Add food to open the food search.'**
  String get tEssAddBody;

  /// No description provided for @tEssSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search for yogurt'**
  String get tEssSearchTitle;

  /// No description provided for @tEssSearchBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the search field and type greek yogurt.'**
  String get tEssSearchBody;

  /// No description provided for @tEssPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick the food'**
  String get tEssPickTitle;

  /// No description provided for @tEssPickBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the Greek yogurt result. Its badge shows it comes from verified data.'**
  String get tEssPickBody;

  /// No description provided for @tEssGramsTitle.
  ///
  /// In en, this message translates to:
  /// **'Set 150 grams'**
  String get tEssGramsTitle;

  /// No description provided for @tEssGramsBody.
  ///
  /// In en, this message translates to:
  /// **'Type 150, or use the minus and plus buttons. Then tap Next.'**
  String get tEssGramsBody;

  /// No description provided for @tEssAddItTitle.
  ///
  /// In en, this message translates to:
  /// **'Add it'**
  String get tEssAddItTitle;

  /// No description provided for @tEssAddItBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Add to log it to this meal.'**
  String get tEssAddItBody;

  /// No description provided for @tEssPasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Paste capture'**
  String get tEssPasteTitle;

  /// No description provided for @tEssPasteBody.
  ///
  /// In en, this message translates to:
  /// **'Copy a meal reply from any AI chat, then tap Paste. One tap logs the whole meal.'**
  String get tEssPasteBody;

  /// No description provided for @tEssQuestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quests and walks'**
  String get tEssQuestsTitle;

  /// No description provided for @tEssQuestsBody.
  ///
  /// In en, this message translates to:
  /// **'Small daily goals earn XP. Walk quests suggest a short walk at a time that suits your day.'**
  String get tEssQuestsBody;

  /// No description provided for @tEssCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'Close your day'**
  String get tEssCloseTitle;

  /// No description provided for @tEssCloseBody.
  ///
  /// In en, this message translates to:
  /// **'When you\'re done eating, close the day to score it. Try it now.'**
  String get tEssCloseBody;

  /// No description provided for @tEssRevealTitle.
  ///
  /// In en, this message translates to:
  /// **'Your match result'**
  String get tEssRevealTitle;

  /// No description provided for @tEssRevealBody.
  ///
  /// In en, this message translates to:
  /// **'Wins come from eating enough, moving and logging honestly. Never from eating as little as possible.'**
  String get tEssRevealBody;

  /// No description provided for @tEssNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to go next'**
  String get tEssNextTitle;

  /// No description provided for @tEssNextBody.
  ///
  /// In en, this message translates to:
  /// **'Every tour lives here, under Help. Each one takes about two minutes.'**
  String get tEssNextBody;

  /// No description provided for @tCapPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Copy the prompt once'**
  String get tCapPromptTitle;

  /// No description provided for @tCapPromptBody.
  ///
  /// In en, this message translates to:
  /// **'This prompt tells any AI chat how to reply. In the tour, nothing is copied.'**
  String get tCapPromptBody;

  /// No description provided for @tCapPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a photo'**
  String get tCapPhotoTitle;

  /// No description provided for @tCapPhotoBody.
  ///
  /// In en, this message translates to:
  /// **'Send a photo of your meal to your AI chat. Then copy its reply and come back.'**
  String get tCapPhotoBody;

  /// No description provided for @tCapSampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Try a sample lunch'**
  String get tCapSampleTitle;

  /// No description provided for @tCapSampleBody.
  ///
  /// In en, this message translates to:
  /// **'Here is a ready-made reply for a Tunisian lunch: couscous with chicken, bread and olive oil. Tap Paste sample lunch.'**
  String get tCapSampleBody;

  /// No description provided for @tCapWarnTitle.
  ///
  /// In en, this message translates to:
  /// **'Warnings worth a look'**
  String get tCapWarnTitle;

  /// No description provided for @tCapWarnBody.
  ///
  /// In en, this message translates to:
  /// **'Forkcast checks the numbers. Here the calories don\'t add up from the protein, carbs and fat.'**
  String get tCapWarnBody;

  /// No description provided for @tCapConfTitle.
  ///
  /// In en, this message translates to:
  /// **'How sure the AI was'**
  String get tCapConfTitle;

  /// No description provided for @tCapConfBody.
  ///
  /// In en, this message translates to:
  /// **'A low score means the AI was unsure. Check the portion before you save.'**
  String get tCapConfBody;

  /// No description provided for @tCapVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Use verified values?'**
  String get tCapVerifiedTitle;

  /// No description provided for @tCapVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'When a verified food matches, you can swap in its measured values with one tap.'**
  String get tCapVerifiedBody;

  /// No description provided for @tCapSaveFoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Save as a food'**
  String get tCapSaveFoodTitle;

  /// No description provided for @tCapSaveFoodBody.
  ///
  /// In en, this message translates to:
  /// **'Tap this to keep the item, so you can find it in search later.'**
  String get tCapSaveFoodBody;

  /// No description provided for @tCapSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save the meal'**
  String get tCapSaveTitle;

  /// No description provided for @tCapSaveBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the button to log everything you kept.'**
  String get tCapSaveBody;

  /// No description provided for @tCapDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'That\'s the whole loop'**
  String get tCapDoneTitle;

  /// No description provided for @tCapDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Photo, paste, review, save. Most meals take under a minute.'**
  String get tCapDoneBody;

  /// No description provided for @tFoodBadgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Where foods come from'**
  String get tFoodBadgesTitle;

  /// No description provided for @tFoodBadgesBody.
  ///
  /// In en, this message translates to:
  /// **'Verified foods use lab data, AI foods come from captures. Mine are the foods you made yourself.'**
  String get tFoodBadgesBody;

  /// No description provided for @tFoodCookedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipes by cooked weight'**
  String get tFoodCookedTitle;

  /// No description provided for @tFoodCookedBody.
  ///
  /// In en, this message translates to:
  /// **'Weigh the pot after cooking. Forkcast spreads the nutrients over that weight.'**
  String get tFoodCookedBody;

  /// No description provided for @tFoodIngredientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ingredients by weight'**
  String get tFoodIngredientsTitle;

  /// No description provided for @tFoodIngredientsBody.
  ///
  /// In en, this message translates to:
  /// **'Add foods by grams. A recipe can even include another recipe.'**
  String get tFoodIngredientsBody;

  /// No description provided for @tFoodServingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Servings or grams'**
  String get tFoodServingsTitle;

  /// No description provided for @tFoodServingsBody.
  ///
  /// In en, this message translates to:
  /// **'Log a recipe by servings or by the grams on your plate. Both stay accurate.'**
  String get tFoodServingsBody;

  /// No description provided for @tFoodTemplatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal templates'**
  String get tFoodTemplatesTitle;

  /// No description provided for @tFoodTemplatesBody.
  ///
  /// In en, this message translates to:
  /// **'Save a meal you eat often. Log it again with one tap.'**
  String get tFoodTemplatesBody;

  /// No description provided for @tMicStripTitle.
  ///
  /// In en, this message translates to:
  /// **'The micro strip'**
  String get tMicStripTitle;

  /// No description provided for @tMicStripBody.
  ///
  /// In en, this message translates to:
  /// **'It puts the nutrients you are lowest on first. That tells you what to add next.'**
  String get tMicStripBody;

  /// No description provided for @tMicUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'Unknown is not zero'**
  String get tMicUnknownTitle;

  /// No description provided for @tMicUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'A faint ring means some foods had no data for that nutrient. Forkcast never counts missing data as zero.'**
  String get tMicUnknownBody;

  /// No description provided for @tMicGapTitle.
  ///
  /// In en, this message translates to:
  /// **'Fix a gap'**
  String get tMicGapTitle;

  /// No description provided for @tMicGapBody.
  ///
  /// In en, this message translates to:
  /// **'These foods would close your biggest gap. Tap one to log it.'**
  String get tMicGapBody;

  /// No description provided for @tMicLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Upper limits'**
  String get tMicLimitTitle;

  /// No description provided for @tMicLimitBody.
  ///
  /// In en, this message translates to:
  /// **'Some nutrients have a safe upper limit, the most you should get daily. The full table warns you if you go over.'**
  String get tMicLimitBody;

  /// No description provided for @tMicHeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Two weeks at a glance'**
  String get tMicHeatTitle;

  /// No description provided for @tMicHeatBody.
  ///
  /// In en, this message translates to:
  /// **'The heatmap shows which nutrients you reached each day. Look for patterns, not perfect days.'**
  String get tMicHeatBody;

  /// No description provided for @tMicCodexTitle.
  ///
  /// In en, this message translates to:
  /// **'The Codex'**
  String get tMicCodexTitle;

  /// No description provided for @tMicCodexBody.
  ///
  /// In en, this message translates to:
  /// **'Reach a nutrient often and its card levels up. Bronze, then Silver, then Gold.'**
  String get tMicCodexBody;

  /// No description provided for @tEngTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Trend, not daily weight'**
  String get tEngTrendTitle;

  /// No description provided for @tEngTrendBody.
  ///
  /// In en, this message translates to:
  /// **'Dots are your weigh-ins. The line is the trend, which smooths out water and salt swings.'**
  String get tEngTrendBody;

  /// No description provided for @tEngJumpsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily jumps don\'t matter'**
  String get tEngJumpsTitle;

  /// No description provided for @tEngJumpsBody.
  ///
  /// In en, this message translates to:
  /// **'A kilo up overnight is usually water. Watch the trend over weeks instead.'**
  String get tEngJumpsBody;

  /// No description provided for @tEngTdeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your real daily burn'**
  String get tEngTdeeTitle;

  /// No description provided for @tEngTdeeBody.
  ///
  /// In en, this message translates to:
  /// **'TDEE is the energy you use in a day. Forkcast learns yours from your intake and trend, and shows how sure it is.'**
  String get tEngTdeeBody;

  /// No description provided for @tEngDriftTitle.
  ///
  /// In en, this message translates to:
  /// **'When progress stalls'**
  String get tEngDriftTitle;

  /// No description provided for @tEngDriftBody.
  ///
  /// In en, this message translates to:
  /// **'The engine notices when your trend drifts from the plan. It tells you plainly what it sees.'**
  String get tEngDriftBody;

  /// No description provided for @tEngWalksTitle.
  ///
  /// In en, this message translates to:
  /// **'Walks before cuts'**
  String get tEngWalksTitle;

  /// No description provided for @tEngWalksBody.
  ///
  /// In en, this message translates to:
  /// **'When you stall, Forkcast first suggests extra walks. It lowers calories only if that isn\'t enough.'**
  String get tEngWalksBody;

  /// No description provided for @tEngCheckinTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly check-in'**
  String get tEngCheckinTitle;

  /// No description provided for @tEngCheckinBody.
  ///
  /// In en, this message translates to:
  /// **'Once a week your targets are reviewed. Everyone responds differently, so changes stay small.'**
  String get tEngCheckinBody;

  /// No description provided for @tGameRankTitle.
  ///
  /// In en, this message translates to:
  /// **'XP, levels and ranks'**
  String get tGameRankTitle;

  /// No description provided for @tGameRankBody.
  ///
  /// In en, this message translates to:
  /// **'Logging, quests and good days earn XP. Each rank has divisions, so there\'s always a next step.'**
  String get tGameRankBody;

  /// No description provided for @tGameStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Streaks and shields'**
  String get tGameStreakTitle;

  /// No description provided for @tGameStreakBody.
  ///
  /// In en, this message translates to:
  /// **'A shield protects your streak on a missed day. After a break, a comeback quest helps you restart.'**
  String get tGameStreakBody;

  /// No description provided for @tGameBossTitle.
  ///
  /// In en, this message translates to:
  /// **'The Plateau Boss'**
  String get tGameBossTitle;

  /// No description provided for @tGameBossBody.
  ///
  /// In en, this message translates to:
  /// **'When your trend stalls, a Boss appears. Steady days beat it, not eating less.'**
  String get tGameBossBody;

  /// No description provided for @tGameAchTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get tGameAchTitle;

  /// No description provided for @tGameAchBody.
  ///
  /// In en, this message translates to:
  /// **'Badges mark milestones along the way. They\'re just for fun.'**
  String get tGameAchBody;

  /// No description provided for @tGameRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest or sick day'**
  String get tGameRestTitle;

  /// No description provided for @tGameRestBody.
  ///
  /// In en, this message translates to:
  /// **'Use this menu to mark a rest or sick day. Your streak stays safe and the day isn\'t scored.'**
  String get tGameRestBody;

  /// No description provided for @tHealthConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Apple Health, both ways'**
  String get tHealthConnectTitle;

  /// No description provided for @tHealthConnectBody.
  ///
  /// In en, this message translates to:
  /// **'Forkcast reads weight, steps, sleep, heart rate and workouts. It writes your meals and weigh-ins.'**
  String get tHealthConnectBody;

  /// No description provided for @tHealthStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync status'**
  String get tHealthStatusTitle;

  /// No description provided for @tHealthStatusBody.
  ///
  /// In en, this message translates to:
  /// **'This shows whether Health is connected and when it last synced. Writes that fail retry by themselves.'**
  String get tHealthStatusBody;

  /// No description provided for @tHealthTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick your reminders'**
  String get tHealthTypesTitle;

  /// No description provided for @tHealthTypesBody.
  ///
  /// In en, this message translates to:
  /// **'Turn each nudge on or off: weigh-ins, meals, walks, closing the day and check-ins.'**
  String get tHealthTypesBody;

  /// No description provided for @tHealthQuietTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours, daily cap'**
  String get tHealthQuietTitle;

  /// No description provided for @tHealthQuietBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders never arrive during quiet hours, and at most six a day. Ignored ones slow down on their own.'**
  String get tHealthQuietBody;

  /// No description provided for @tHealthBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up your data'**
  String get tHealthBackupTitle;

  /// No description provided for @tHealthBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Export everything to one file you keep. Import it on a new phone.'**
  String get tHealthBackupBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

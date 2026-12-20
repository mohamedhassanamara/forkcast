// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get tourHubTitle => 'Visites guidées';

  @override
  String get tourHubIntro =>
      'De courtes visites guidées. Elles utilisent une copie d\'essai avec des données d\'exemple, vos propres journaux restent intacts.';

  @override
  String tourMinutes(String minutes) {
    return 'Environ $minutes min';
  }

  @override
  String tourStepsCount(int count) {
    return '$count étapes';
  }

  @override
  String get tourCompleted => 'Terminée';

  @override
  String tourResumeAt(int step) {
    return 'Reprendre à l\'étape $step';
  }

  @override
  String get tourNext => 'Suivant';

  @override
  String get tourBack => 'Retour';

  @override
  String get tourSkip => 'Quitter la visite';

  @override
  String get tourDone => 'Terminer';

  @override
  String tourProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String tourProgressSemantics(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get tourDoItHint => 'Faites-le à l\'écran pour continuer.';

  @override
  String get tourBanner => 'Mode visite — vos données sont protégées';

  @override
  String get tourPreparing => 'Préparation d\'une copie d\'essai';

  @override
  String get tourPreparingBody =>
      'Données d\'exemple uniquement. Vos journaux restent tels quels.';

  @override
  String get tourOfferTitle => 'Une visite de 3 minutes ?';

  @override
  String get tourOfferBody =>
      'Découvrez l\'essentiel sur une copie d\'essai avec des données d\'exemple. Toutes les visites sont ensuite dans Réglages, rubrique Aide.';

  @override
  String get tourOfferStart => 'Commencer';

  @override
  String get tourOfferLater => 'Plus tard';

  @override
  String get tourHintBody =>
      'La visite de 3 minutes vous attend quand vous voulez.';

  @override
  String get tourHintAction => 'Faire la visite';

  @override
  String get tourHelpLabel => 'Visite de cet écran';

  @override
  String get tourDismiss => 'Fermer';

  @override
  String get settingsHelpHeader => 'Aide';

  @override
  String get settingsTakeTour => 'Faire une visite';

  @override
  String get settingsTakeTourSub =>
      'Visites guidées sur des données d\'exemple';

  @override
  String get tourCopyNoop => 'Mode visite : rien n\'a été copié';

  @override
  String get tourPasteSample => 'Coller le déjeuner exemple';

  @override
  String get tourEssentialsName => 'L\'essentiel';

  @override
  String get tourEssentialsSummary =>
      'Aujourd\'hui, saisie, quêtes et clôture de la journée';

  @override
  String get tourCaptureName => 'Saisie par IA';

  @override
  String get tourCaptureSummary =>
      'De la photo au repas enregistré en un collage';

  @override
  String get tourFoodsName => 'Aliments et recettes';

  @override
  String get tourFoodsSummary => 'Badges, recettes, portions et modèles';

  @override
  String get tourMicrosName => 'Micronutriments';

  @override
  String get tourMicrosSummary => 'Vitamines, minéraux et manques honnêtes';

  @override
  String get tourEngineName => 'Poids et moteur adaptatif';

  @override
  String get tourEngineSummary => 'Tendance, dépense adaptative et bilans';

  @override
  String get tourGameName => 'Le jeu';

  @override
  String get tourGameSummary => 'XP, rangs, séries et le Boss du plateau';

  @override
  String get tourHealthName => 'Santé Apple et rappels';

  @override
  String get tourHealthSummary => 'Synchronisation, rappels et sauvegardes';

  @override
  String get tEssWelcomeTitle => 'Bienvenue dans Forkcast';

  @override
  String get tEssWelcomeBody =>
      'Ceci est une copie d\'essai avec 60 jours de données d\'exemple. Touchez librement, vos données restent intactes.';

  @override
  String get tEssRingTitle => 'Vos calories du jour';

  @override
  String get tEssRingBody =>
      'L\'anneau se remplit au fil de vos saisies. Le grand nombre indique ce qu\'il vous reste aujourd\'hui.';

  @override
  String get tEssMacrosTitle => 'Protéines, glucides, lipides';

  @override
  String get tEssMacrosBody =>
      'Chaque barre compare les grammes du jour à votre objectif. Les protéines aident à garder du muscle.';

  @override
  String get tEssMicrosTitle => 'Vitamines et minéraux';

  @override
  String get tEssMicrosBody =>
      'Les petits anneaux montrent les nutriments les plus bas aujourd\'hui. Touchez la bande pour le tableau complet.';

  @override
  String get tEssMatchTitle => 'Chaque jour est un match';

  @override
  String get tEssMatchBody =>
      'Une journée se termine en victoire, nul ou défaite. Le badge en direct montre la tendance du jour.';

  @override
  String get tEssProjectionTitle => 'La projection en direct';

  @override
  String get tEssProjectionBody =>
      'Cette ligne estime le résultat du jour si vous continuez ainsi. Elle se met à jour à chaque saisie.';

  @override
  String get tEssAddTitle => 'Saisissons un aliment';

  @override
  String get tEssAddBody => 'Touchez Add food pour ouvrir la recherche.';

  @override
  String get tEssSearchTitle => 'Cherchez un yaourt';

  @override
  String get tEssSearchBody =>
      'Touchez le champ de recherche et tapez greek yogurt.';

  @override
  String get tEssPickTitle => 'Choisissez l\'aliment';

  @override
  String get tEssPickBody =>
      'Touchez le résultat Greek yogurt. Son badge indique des données vérifiées.';

  @override
  String get tEssGramsTitle => 'Réglez 150 grammes';

  @override
  String get tEssGramsBody =>
      'Tapez 150, ou utilisez les boutons moins et plus. Puis touchez Suivant.';

  @override
  String get tEssAddItTitle => 'Ajoutez-le';

  @override
  String get tEssAddItBody => 'Touchez Add pour l\'ajouter à ce repas.';

  @override
  String get tEssPasteTitle => 'Coller une saisie';

  @override
  String get tEssPasteBody =>
      'Copiez la réponse d\'une IA à propos d\'un repas, puis touchez Paste. Un geste enregistre tout le repas.';

  @override
  String get tEssQuestsTitle => 'Quêtes et marches';

  @override
  String get tEssQuestsBody =>
      'De petits objectifs quotidiens rapportent de l\'XP. Les quêtes de marche proposent une courte marche au bon moment.';

  @override
  String get tEssCloseTitle => 'Clôturez votre journée';

  @override
  String get tEssCloseBody =>
      'Quand vous avez fini de manger, clôturez la journée pour la noter. Essayez maintenant.';

  @override
  String get tEssRevealTitle => 'Le résultat du match';

  @override
  String get tEssRevealBody =>
      'On gagne en mangeant assez, en bougeant et en saisissant honnêtement. Jamais en mangeant le moins possible.';

  @override
  String get tEssNextTitle => 'Et ensuite ?';

  @override
  String get tEssNextBody =>
      'Toutes les visites sont ici, rubrique Aide. Chacune dure environ deux minutes.';

  @override
  String get tCapPromptTitle => 'Copiez le prompt une fois';

  @override
  String get tCapPromptBody =>
      'Ce prompt explique à toute IA comment répondre. Pendant la visite, rien n\'est copié.';

  @override
  String get tCapPhotoTitle => 'Envoyez une photo';

  @override
  String get tCapPhotoBody =>
      'Envoyez une photo de votre repas à votre IA. Copiez ensuite sa réponse et revenez.';

  @override
  String get tCapSampleTitle => 'Essayez un déjeuner exemple';

  @override
  String get tCapSampleBody =>
      'Voici une réponse toute prête pour un déjeuner tunisien : couscous au poulet, pain et huile d\'olive. Touchez Coller le déjeuner exemple.';

  @override
  String get tCapWarnTitle => 'Des alertes à vérifier';

  @override
  String get tCapWarnBody =>
      'Forkcast vérifie les chiffres. Ici, les calories ne correspondent pas aux protéines, glucides et lipides.';

  @override
  String get tCapConfTitle => 'La confiance de l\'IA';

  @override
  String get tCapConfBody =>
      'Un score bas signifie que l\'IA hésitait. Vérifiez la portion avant d\'enregistrer.';

  @override
  String get tCapVerifiedTitle => 'Valeurs vérifiées ?';

  @override
  String get tCapVerifiedBody =>
      'Si un aliment vérifié correspond, vous pouvez reprendre ses valeurs mesurées d\'un geste.';

  @override
  String get tCapSaveFoodTitle => 'Enregistrer comme aliment';

  @override
  String get tCapSaveFoodBody =>
      'Activez cette option pour retrouver l\'aliment plus tard dans la recherche.';

  @override
  String get tCapSaveTitle => 'Enregistrez le repas';

  @override
  String get tCapSaveBody =>
      'Touchez le bouton pour enregistrer tout ce que vous gardez.';

  @override
  String get tCapDoneTitle => 'La boucle est bouclée';

  @override
  String get tCapDoneBody =>
      'Photo, collage, vérification, enregistrement. La plupart des repas prennent moins d\'une minute.';

  @override
  String get tFoodBadgesTitle => 'D\'où viennent les aliments';

  @override
  String get tFoodBadgesBody =>
      'Les aliments vérifiés viennent de mesures en laboratoire, les aliments IA de vos saisies. Mine regroupe ceux que vous avez créés.';

  @override
  String get tFoodCookedTitle => 'Recettes au poids cuit';

  @override
  String get tFoodCookedBody =>
      'Pesez la marmite après cuisson. Forkcast répartit les nutriments sur ce poids.';

  @override
  String get tFoodIngredientsTitle => 'Ingrédients au poids';

  @override
  String get tFoodIngredientsBody =>
      'Ajoutez les aliments en grammes. Une recette peut même en contenir une autre.';

  @override
  String get tFoodServingsTitle => 'Portions ou grammes';

  @override
  String get tFoodServingsBody =>
      'Saisissez une recette en portions ou en grammes dans l\'assiette. Les deux restent exacts.';

  @override
  String get tFoodTemplatesTitle => 'Modèles de repas';

  @override
  String get tFoodTemplatesBody =>
      'Enregistrez un repas fréquent. Saisissez-le à nouveau d\'un geste.';

  @override
  String get tMicStripTitle => 'La bande des micros';

  @override
  String get tMicStripBody =>
      'Elle place en premier les nutriments les plus bas. Vous savez quoi ajouter ensuite.';

  @override
  String get tMicUnknownTitle => 'Inconnu n\'est pas zéro';

  @override
  String get tMicUnknownBody =>
      'Un anneau pâle signifie que certains aliments n\'avaient pas de donnée. Forkcast ne compte jamais une donnée manquante comme zéro.';

  @override
  String get tMicGapTitle => 'Combler un manque';

  @override
  String get tMicGapBody =>
      'Ces aliments combleraient votre plus gros manque. Touchez-en un pour le saisir.';

  @override
  String get tMicLimitTitle => 'Limites supérieures';

  @override
  String get tMicLimitBody =>
      'Certains nutriments ont une limite sûre, le maximum conseillé par jour. Le tableau complet vous prévient si vous la dépassez.';

  @override
  String get tMicHeatTitle => 'Deux semaines d\'un coup d\'œil';

  @override
  String get tMicHeatBody =>
      'La carte montre les nutriments atteints chaque jour. Cherchez des tendances, pas des journées parfaites.';

  @override
  String get tMicCodexTitle => 'Le Codex';

  @override
  String get tMicCodexBody =>
      'Atteignez souvent un nutriment et sa carte monte de niveau. Bronze, puis Argent, puis Or.';

  @override
  String get tEngTrendTitle => 'La tendance, pas la pesée';

  @override
  String get tEngTrendBody =>
      'Les points sont vos pesées. La ligne est la tendance, qui lisse l\'eau et le sel.';

  @override
  String get tEngJumpsTitle => 'Les sauts quotidiens comptent peu';

  @override
  String get tEngJumpsBody =>
      'Un kilo de plus en une nuit, c\'est souvent de l\'eau. Suivez plutôt la tendance sur des semaines.';

  @override
  String get tEngTdeeTitle => 'Votre dépense réelle';

  @override
  String get tEngTdeeBody =>
      'La dépense énergétique totale est l\'énergie utilisée par jour. Forkcast l\'apprend de vos apports et de la tendance, et indique sa confiance.';

  @override
  String get tEngDriftTitle => 'Quand ça stagne';

  @override
  String get tEngDriftBody =>
      'Le moteur remarque quand la tendance s\'écarte du plan. Il vous dit simplement ce qu\'il voit.';

  @override
  String get tEngWalksTitle => 'Marcher avant de couper';

  @override
  String get tEngWalksBody =>
      'En cas de stagnation, Forkcast propose d\'abord des marches. Il ne baisse les calories que si cela ne suffit pas.';

  @override
  String get tEngCheckinTitle => 'Le bilan hebdomadaire';

  @override
  String get tEngCheckinBody =>
      'Une fois par semaine, vos objectifs sont revus. Chacun réagit différemment, donc les changements restent petits.';

  @override
  String get tGameRankTitle => 'XP, niveaux et rangs';

  @override
  String get tGameRankBody =>
      'Saisir, réussir des quêtes et de bonnes journées rapporte de l\'XP. Chaque rang a des divisions, il y a toujours une suite.';

  @override
  String get tGameStreakTitle => 'Séries et boucliers';

  @override
  String get tGameStreakBody =>
      'Un bouclier protège votre série un jour manqué. Après une pause, une quête de retour aide à repartir.';

  @override
  String get tGameBossTitle => 'Le Boss du plateau';

  @override
  String get tGameBossBody =>
      'Quand la tendance stagne, un Boss apparaît. Des journées régulières le battent, pas manger moins.';

  @override
  String get tGameAchTitle => 'Succès';

  @override
  String get tGameAchBody =>
      'Des badges marquent les étapes. Ils sont juste pour le plaisir.';

  @override
  String get tGameRestTitle => 'Repos ou maladie';

  @override
  String get tGameRestBody =>
      'Ce menu marque un jour de repos ou de maladie. Votre série est protégée et la journée n\'est pas notée.';

  @override
  String get tHealthConnectTitle => 'Santé Apple, dans les deux sens';

  @override
  String get tHealthConnectBody =>
      'Forkcast lit le poids, les pas, le sommeil, le cœur et les entraînements. Il écrit vos repas et vos pesées.';

  @override
  String get tHealthStatusTitle => 'État de synchronisation';

  @override
  String get tHealthStatusBody =>
      'Vous voyez si Santé est connectée et quand elle a été synchronisée. Les écritures échouées réessaient seules.';

  @override
  String get tHealthTypesTitle => 'Choisissez vos rappels';

  @override
  String get tHealthTypesBody =>
      'Activez ou non chaque rappel : pesée, repas, marche, clôture de journée et bilan.';

  @override
  String get tHealthQuietTitle => 'Heures calmes, limite';

  @override
  String get tHealthQuietBody =>
      'Aucun rappel pendant les heures calmes, et six par jour au maximum. Ceux que vous ignorez ralentissent seuls.';

  @override
  String get tHealthBackupTitle => 'Sauvegardez vos données';

  @override
  String get tHealthBackupBody =>
      'Exportez tout dans un fichier que vous gardez. Importez-le sur un nouveau téléphone.';
}

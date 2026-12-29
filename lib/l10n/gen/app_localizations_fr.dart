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
  String get tourBanner => 'Mode visite. Vos données sont protégées.';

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
  String get tourCaptureName => 'Coller depuis le chat IA';

  @override
  String get tourCaptureSummary =>
      'De la photo au repas enregistré en un collage';

  @override
  String get tourFoodsName => 'Aliments et recettes';

  @override
  String get tourFoodsSummary =>
      'Origine des aliments, cuisine et repas habituels';

  @override
  String get tourMicrosName => 'Le garde-manger';

  @override
  String get tourMicrosSummary => 'Vitamines et minéraux en bocaux';

  @override
  String get tourEngineName => 'Le moteur';

  @override
  String get tourEngineSummary =>
      'Tendance, dépense et changements d\'objectif';

  @override
  String get tourGameName => 'Le jeu';

  @override
  String get tourGameSummary => 'Saison, médailles, séries et Boss du plateau';

  @override
  String get tourHealthName => 'Santé et rappels';

  @override
  String get tourHealthSummary => 'Synchronisation, rappels et sauvegardes';

  @override
  String get tEssWelcomeTitle => 'Bienvenue dans Forkcast';

  @override
  String get tEssWelcomeBody =>
      'Ceci est une copie d\'essai avec 60 jours de données d\'exemple. Touchez librement, vos données restent intactes.';

  @override
  String get tEssRingTitle => 'Votre assiette du jour';

  @override
  String get tEssRingBody =>
      'Tout ce que vous saisissez arrive dans l\'assiette. Le grand nombre indique ce qu\'il vous reste, et ce que vous avez mangé est juste dessous.';

  @override
  String get tEssMacrosTitle => 'Protéines, glucides, lipides';

  @override
  String get tEssMacrosBody =>
      'Chacun montre ce qu\'il reste, puis ce que vous avez mangé. Les protéines aident à garder du muscle.';

  @override
  String get tEssMicrosTitle => 'Vos bocaux les plus vides';

  @override
  String get tEssMicrosBody =>
      'Chaque bocal est une vitamine ou un minéral. Touchez-en un pour voir ce qui le remplit, ou ouvrez tout le garde-manger.';

  @override
  String get tEssMatchTitle => 'Chaque jour est un match';

  @override
  String get tEssMatchBody =>
      'Une journée close finit en victoire, nul ou défaite. Cette ligne indique où va la journée.';

  @override
  String get tEssProjectionTitle => 'Elle suit vos repas';

  @override
  String get tEssProjectionBody =>
      'Elle nomme ce qui aide le plus maintenant. Elle change à chaque saisie.';

  @override
  String get tEssAddTitle => 'Saisissons un aliment';

  @override
  String get tEssAddBody => 'Touchez le grand plus pour chercher un aliment.';

  @override
  String get tEssSearchTitle => 'Cherchez un yaourt';

  @override
  String get tEssSearchBody =>
      'Touchez la recherche et tapez greek yogurt. Les fautes de frappe passent.';

  @override
  String get tEssPickTitle => 'Choisissez l\'aliment';

  @override
  String get tEssPickBody =>
      'Touchez le Greek yogurt. La coche signale des valeurs vérifiées.';

  @override
  String get tEssGramsTitle => 'Réglez 150 grammes';

  @override
  String get tEssGramsBody =>
      'Faites glisser la molette, ou touchez le nombre et tapez 150. Puis touchez Suivant.';

  @override
  String get tEssAddItTitle => 'Ajoutez-le';

  @override
  String get tEssAddItBody => 'Touchez Add pour l\'ajouter à ce repas.';

  @override
  String get tEssPasteTitle => 'Coller tout un repas';

  @override
  String get tEssPasteBody =>
      'Copiez la réponse de votre chat IA sur un repas, puis touchez ici. Tous les aliments arrivent d\'un coup.';

  @override
  String get tEssQuestsTitle => 'Quêtes et marches';

  @override
  String get tEssQuestsBody =>
      'De petits objectifs rapportent de l\'XP et des pièces. Une marche se valide seule quand Santé voit les pas.';

  @override
  String get tEssCloseTitle => 'Clôturez votre journée';

  @override
  String get tEssCloseBody =>
      'Quand vous avez fini de manger, clôturez la journée et soulevez la cloche. Essayez maintenant.';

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
      'Il apprend à l\'IA comment répondre. Pendant la visite, rien n\'est copié.';

  @override
  String get tCapPhotoTitle => 'Envoyez une photo';

  @override
  String get tCapPhotoBody =>
      'Envoyez à votre chat IA une photo de votre assiette. Copiez sa réponse, puis revenez.';

  @override
  String get tCapSampleTitle => 'Essayez un déjeuner exemple';

  @override
  String get tCapSampleBody =>
      'Voici une réponse toute prête pour un déjeuner tunisien : couscous au poulet, pain et huile d\'olive. Touchez Coller le déjeuner exemple.';

  @override
  String get tCapWarnTitle => 'Seulement l\'essentiel';

  @override
  String get tCapWarnBody =>
      'Les aliments corrects restent discrets. Ici, les calories ne correspondent pas aux protéines, glucides et lipides.';

  @override
  String get tCapConfTitle => 'Quand l\'IA hésite';

  @override
  String get tCapConfBody =>
      'Vérifiez la portion avant d\'enregistrer. Forkcast retient votre correction pour la prochaine fois.';

  @override
  String get tCapVerifiedTitle => 'Prendre les valeurs vérifiées';

  @override
  String get tCapVerifiedBody =>
      'Un aliment mesuré correspond. Vous voyez ce qui change avant de remplacer.';

  @override
  String get tCapSaveFoodTitle => 'Enregistrer comme aliment';

  @override
  String get tCapSaveFoodBody =>
      'Gardez un aliment que vous remangerez. Vous le retrouverez dans la recherche.';

  @override
  String get tCapSaveTitle => 'Enregistrez le repas';

  @override
  String get tCapSaveBody =>
      'Touchez le bouton pour enregistrer tout ce que vous gardez.';

  @override
  String get tCapDoneTitle => 'La boucle est bouclée';

  @override
  String get tCapDoneBody =>
      'Photo, copier, coller, enregistrer. Une bonne saisie ne demande qu\'un geste.';

  @override
  String get tFoodBadgesTitle => 'D\'où viennent les aliments';

  @override
  String get tFoodBadgesBody =>
      'Les aliments vérifiés ont des valeurs mesurées. My foods regroupe ceux que vous avez créés ou gardés, et ceux de Tempo partent après 24 heures.';

  @override
  String get tFoodCookedTitle => 'Pesez le plat fini';

  @override
  String get tFoodCookedBody =>
      'L\'eau s\'évapore ou s\'absorbe, le poids cuit change donc. Avec lui, chaque portion pesée est juste.';

  @override
  String get tFoodIngredientsTitle => 'Ajoutez les ingrédients';

  @override
  String get tFoodIngredientsBody =>
      'Ils arrivent dans le plat et les totaux bougent. Une recette peut en contenir une autre.';

  @override
  String get tFoodServingsTitle => 'Portions ou grammes';

  @override
  String get tFoodServingsBody =>
      'Saisissez une recette en portions ou en grammes dans l\'assiette. Les deux restent exacts.';

  @override
  String get tFoodTemplatesTitle => 'Vos repas en un geste';

  @override
  String get tFoodTemplatesBody =>
      'Enregistrez un repas fréquent. Il attend ici, et vos habitudes apparaissent seules.';

  @override
  String get tMicStripTitle => 'Les plus vides d\'abord';

  @override
  String get tMicStripBody =>
      'Chaque bocal se remplit vers l\'objectif du jour. Les plus vides sont ici.';

  @override
  String get tMicUnknownTitle => 'Inconnu n\'est pas zéro';

  @override
  String get tMicUnknownBody =>
      'Beaucoup d\'aliments ne listent pas tout. Ces bocaux indiquent inconnu, jamais vide.';

  @override
  String get tMicGapTitle => 'Du manque à l\'assiette';

  @override
  String get tMicGapBody =>
      'Touchez un bocal pour voir les aliments et compléments qui le remplissent. Le plus en enregistre un aussitôt.';

  @override
  String get tMicLimitTitle => 'Plutôt des chiffres ?';

  @override
  String get tMicLimitBody =>
      'Ceci ouvre chaque nutriment en chiffres. Une alerte signale aussi les limites dépassées.';

  @override
  String get tMicHeatTitle => 'Deux semaines d\'un coup d\'œil';

  @override
  String get tMicHeatBody =>
      'Un carré par jour, plus intense si le bocal était plein. Cherchez des habitudes, pas la perfection.';

  @override
  String get tMicCodexTitle => 'Le Codex';

  @override
  String get tMicCodexBody =>
      'Remplissez un bocal assez de jours et il gagne un couvercle. Bronze, argent, puis or.';

  @override
  String get tEngTrendTitle => 'La tendance, pas la pesée';

  @override
  String get tEngTrendBody =>
      'Les points sont vos pesées. La ligne montre ce que fait vraiment votre poids.';

  @override
  String get tEngJumpsTitle => 'Les sauts quotidiens comptent peu';

  @override
  String get tEngJumpsBody =>
      'Un kilo de plus en une nuit, c\'est souvent de l\'eau. Suivez plutôt la tendance sur des semaines.';

  @override
  String get tEngTdeeTitle => 'Votre vraie dépense';

  @override
  String get tEngTdeeBody =>
      'Forkcast l\'apprend de vos repas et de votre tendance. Il indique aussi sa certitude.';

  @override
  String get tEngDriftTitle => 'Chaque changement, expliqué';

  @override
  String get tEngDriftBody =>
      'Quand votre objectif bouge, vous voyez quoi, pourquoi et à cause de quelles données.';

  @override
  String get tEngWalksTitle => 'Marcher avant de couper';

  @override
  String get tEngWalksBody =>
      'Si vous déviez, Forkcast propose d\'abord des marches. Les calories ne bougent que si cela ne suffit pas.';

  @override
  String get tEngCheckinTitle => 'Votre semaine en récit';

  @override
  String get tEngCheckinBody =>
      'Cinq pages courtes, une fois par semaine. Elles finissent par un plan pour la suivante.';

  @override
  String get tGameRankTitle => 'Votre médaille';

  @override
  String get tGameRankBody =>
      'Tournez-la du doigt. Saisies, quêtes et bonnes journées rapportent l\'XP de la suivante.';

  @override
  String get tGameStreakTitle => 'Séries et boucliers';

  @override
  String get tGameStreakBody =>
      'Un bouclier protège votre série un jour manqué. Après une pause, une quête de retour aide à repartir.';

  @override
  String get tGameBossTitle => 'Le Boss du plateau';

  @override
  String get tGameBossBody =>
      'Quand la tendance stagne, il s\'installe. Des journées régulières le battent, jamais manger moins.';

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
  String get tHealthConnectTitle => 'Santé Apple, double sens';

  @override
  String get tHealthConnectBody =>
      'Forkcast lit le poids, les pas, le sommeil, le cœur et les entraînements. Il écrit vos repas, votre eau et vos pesées.';

  @override
  String get tHealthStatusTitle => 'État de synchronisation';

  @override
  String get tHealthStatusBody =>
      'Vous voyez si Santé est connectée et quand elle a été synchronisée. Les écritures échouées réessaient seules.';

  @override
  String get tHealthTypesTitle => 'Choisissez vos rappels';

  @override
  String get tHealthTypesBody =>
      'Activez ou non chaque rappel : pesée, repas, eau, marche, clôture de journée et bilan.';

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

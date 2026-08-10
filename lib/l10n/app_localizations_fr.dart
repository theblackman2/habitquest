// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Dayforge';

  @override
  String get today => 'Aujourd’hui';

  @override
  String get calendar => 'Calendrier';

  @override
  String get add => 'Ajouter';

  @override
  String get progress => 'Progrès';

  @override
  String get profile => 'Profil';

  @override
  String get habit => 'Habitude';

  @override
  String get completeHabit => 'Terminer l’habitude';

  @override
  String get quest => 'Quête';

  @override
  String get dailyQuestTitle => 'Quête du jour';

  @override
  String get questCompleteThreeTitle => 'Prendre de l’élan';

  @override
  String questCompleteThreeDescription(int target) {
    return 'Terminez $target habitudes aujourd’hui.';
  }

  @override
  String get questCompleteTwoTitle => 'Deux pas en avant';

  @override
  String questCompleteTwoDescription(int target) {
    return 'Terminez $target habitudes aujourd’hui.';
  }

  @override
  String get questCompleteHardTitle => 'Relever un défi';

  @override
  String get questCompleteHardDescription =>
      'Terminez une habitude difficile aujourd’hui.';

  @override
  String questProgress(int current, int target) {
    return '$current / $target';
  }

  @override
  String questXpReward(int xp) {
    return '+$xp XP';
  }

  @override
  String get questCompleted => 'Quête terminée';

  @override
  String get appStartupError => 'Dayforge n’a pas pu démarrer.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get routeUnavailable => 'Cette destination n’est pas disponible.';

  @override
  String get goHome => 'Retour à l’accueil';

  @override
  String get componentGallery => 'Galerie de composants';

  @override
  String get primaryAction => 'Action principale';

  @override
  String get secondaryAction => 'Action secondaire';

  @override
  String get destructiveAction => 'Supprimer';

  @override
  String get loading => 'Chargement';

  @override
  String get dailyProgress => 'Progression du jour';

  @override
  String dailyHabitsCompleted(int completed, int total) {
    return '$completed habitudes terminées sur $total';
  }

  @override
  String dailyCompletionPercent(int percent) {
    return '$percent % terminé';
  }

  @override
  String get dailyProgressStart =>
      'Chaque pas compte. Commencez quand vous êtes prêt.';

  @override
  String get dailyProgressKeepGoing => 'Bon début — poursuivez votre quête.';

  @override
  String get dailyProgressAlmostThere => 'Vous y êtes presque !';

  @override
  String get dailyProgressPerfect =>
      'Journée parfaite — toutes les quêtes sont terminées !';

  @override
  String habitDayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Série de $count jours',
      one: 'Série de 1 jour',
    );
    return '$_temp0';
  }

  @override
  String habitWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Série de $count semaines',
      one: 'Série de 1 semaine',
    );
    return '$_temp0';
  }

  @override
  String habitMonthStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Série de $count mois',
      one: 'Série de 1 mois',
    );
    return '$_temp0';
  }

  @override
  String get perfectDayStreak => 'Série de journées parfaites';

  @override
  String perfectDayStreakValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count journées parfaites',
      one: '1 journée parfaite',
    );
    return '$_temp0';
  }

  @override
  String get badgeUnlockedTitle => 'Badge débloqué !';

  @override
  String get levelUpTitle => 'Niveau supérieur !';

  @override
  String levelUpDescription(int level) {
    return 'Vous avez atteint le niveau $level.';
  }

  @override
  String get perfectDayTitle => 'Journée parfaite !';

  @override
  String get perfectDayDescription =>
      'Vous avez terminé toutes les habitudes prévues aujourd’hui.';

  @override
  String get celebrationContinue => 'Continuer';

  @override
  String get hapticsTitle => 'Retour haptique';

  @override
  String get hapticsDescription =>
      'Utiliser une vibration légère lorsqu’une habitude est terminée.';

  @override
  String get soundTitle => 'Sons de réussite';

  @override
  String get soundDescription =>
      'Jouer un bref son système lorsqu’une habitude est terminée.';

  @override
  String get completionRecorded => 'Habitude terminée';

  @override
  String get completionUndone => 'Validation annulée';

  @override
  String habitNumericProgress(String value, String target, String unit) {
    return '$value sur $target $unit';
  }

  @override
  String habitTimedProgress(String value, String target) {
    return '$value sur $target';
  }

  @override
  String get goodMorning => 'Bonjour';

  @override
  String get goodAfternoon => 'Bon après-midi';

  @override
  String get goodEvening => 'Bonsoir';

  @override
  String get morningSection => 'Matin';

  @override
  String get afternoonSection => 'Après-midi';

  @override
  String get eveningSection => 'Soir';

  @override
  String get anytimeSection => 'À tout moment';

  @override
  String get experienceProgress => 'Progression de l’expérience';

  @override
  String levelSummary(int level, String title) {
    return 'Niveau $level — $title';
  }

  @override
  String levelXpProgress(String current, String required) {
    return '$current / $required XP';
  }

  @override
  String get levelBeginner => 'Débutant';

  @override
  String get levelExplorer => 'Explorateur';

  @override
  String get levelBuilder => 'Bâtisseur';

  @override
  String get levelAchiever => 'Performeur';

  @override
  String get levelChampion => 'Champion';

  @override
  String get levelMaster => 'Maître';

  @override
  String get levelLegend => 'Légende';

  @override
  String get xpHabitCompletion => 'Habitude terminée';

  @override
  String get xpDailyQuest => 'Quête du jour terminée';

  @override
  String get emptyStateTitle => 'Votre aventure commence ici';

  @override
  String get emptyStateDescription =>
      'Créez votre première habitude et commencez à gagner de l’XP.';

  @override
  String get errorStateTitle => 'Un problème est survenu';

  @override
  String get errorStateDescription =>
      'Vos données sont en sécurité. Réessayez l’action.';

  @override
  String get categoryHealth => 'Santé';

  @override
  String get categoryFitness => 'Forme physique';

  @override
  String get categoryStudy => 'Études';

  @override
  String get categoryWork => 'Travail';

  @override
  String get categoryPersonal => 'Personnel';

  @override
  String get categoryFinance => 'Finances';

  @override
  String get categoryMindfulness => 'Pleine conscience';

  @override
  String get categorySocial => 'Social';

  @override
  String get categoryCreativity => 'Créativité';

  @override
  String get categoryOther => 'Autre';

  @override
  String get achievementFirstStepTitle => 'Premier pas';

  @override
  String get achievementFirstStepDescription =>
      'Terminez votre première habitude.';

  @override
  String get achievementThreeDayTitle => 'Série de trois jours';

  @override
  String get achievementThreeDayDescription =>
      'Maintenez une habitude pendant trois occurrences prévues.';

  @override
  String get achievementSevenDayTitle => 'Série de sept jours';

  @override
  String get achievementSevenDayDescription =>
      'Maintenez une habitude pendant sept occurrences prévues.';

  @override
  String get achievementPerfectDayTitle => 'Première journée parfaite';

  @override
  String get achievementPerfectDayDescription =>
      'Terminez toutes les habitudes prévues pour une journée.';

  @override
  String get achievementLevelFiveTitle => 'Toujours plus fort';

  @override
  String get achievementLevelFiveDescription => 'Atteignez le niveau 5.';

  @override
  String get achievementBackupTitle => 'Gardien des progrès';

  @override
  String get achievementBackupDescription =>
      'Exportez votre première sauvegarde.';

  @override
  String get splashTagline => 'De petits pas, des progrès épiques';

  @override
  String get onboardingWelcomeTitle => 'Créez des habitudes durables';

  @override
  String get onboardingWelcomeDescription =>
      'Transformez de petites actions quotidiennes en progrès durables et en aventure personnelle.';

  @override
  String get continueAction => 'Continuer';

  @override
  String get onboardingGameTitle => 'Faites évoluer votre vie';

  @override
  String get onboardingGameDescription =>
      'Terminez des habitudes, gagnez de l’XP, développez vos séries et débloquez des succès à votre rythme.';

  @override
  String get onboardingPrivacyTitle => 'Vos progrès vous appartiennent';

  @override
  String get onboardingPrivacyDescription =>
      'Tout fonctionne hors ligne et reste sur votre appareil, sauf si vous choisissez d’exporter ou de partager.';

  @override
  String get worksOffline => 'Fonctionne hors ligne';

  @override
  String get skipAction => 'Passer';

  @override
  String get backAction => 'Retour';

  @override
  String get nextAction => 'Suivant';

  @override
  String get startSetupAction => 'Personnaliser ma quête';

  @override
  String onboardingStep(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get personalizeTitle => 'Personnalisez Dayforge';

  @override
  String get personalizeDescription =>
      'Choisissez l’apparence de votre quête et l’organisation des semaines. Vous pourrez modifier ces choix plus tard.';

  @override
  String get languageTitle => 'Langue';

  @override
  String get followDevice => 'Appareil';

  @override
  String get english => 'Anglais';

  @override
  String get french => 'Français';

  @override
  String get appearanceTitle => 'Apparence';

  @override
  String get followSystem => 'Système';

  @override
  String get lightMode => 'Clair';

  @override
  String get darkMode => 'Sombre';

  @override
  String get accentColor => 'Couleur d’accent';

  @override
  String accentColorOption(String color) {
    return 'Accent $color';
  }

  @override
  String get weekStartsOn => 'La semaine commence le';

  @override
  String get monday => 'Lundi';

  @override
  String get sunday => 'Dimanche';

  @override
  String get reminderSetupTitle => 'Rappel quotidien';

  @override
  String get reminderSetupHeadline =>
      'Un rappel en douceur, si vous le souhaitez';

  @override
  String get reminderSetupDescription =>
      'Dayforge fonctionne entièrement sans notifications. Activez un rappel quotidien seulement s’il vous aide.';

  @override
  String get dailyReminder => 'Me rappeler chaque jour';

  @override
  String get dailyReminderDescription =>
      'Une notification locale résume ce qu’il reste à faire.';

  @override
  String get reminderTime => 'Heure du rappel';

  @override
  String get notificationPermissionTitle => 'Vous gardez le contrôle';

  @override
  String get notificationPermissionEducation =>
      'L’autorisation système est demandée uniquement lorsqu’un rappel doit être programmé. En cas de refus, toutes les fonctions de suivi restent disponibles.';

  @override
  String get notificationActionComplete => 'Terminer';

  @override
  String get notificationActionSnooze => 'Reporter';

  @override
  String get notificationActionOpen => 'Ouvrir';

  @override
  String get allowNotifications => 'Autoriser les notifications';

  @override
  String get notificationPermissionGrantedTitle => 'Notifications activées';

  @override
  String get notificationPermissionGrantedDescription =>
      'Dayforge peut envoyer les rappels que vous choisissez.';

  @override
  String get notificationPermissionDeniedTitle => 'Notifications désactivées';

  @override
  String get notificationPermissionDeniedDescription =>
      'Activez les notifications dans les réglages de l’appareil pour recevoir vos rappels programmés.';

  @override
  String get openDeviceSettings => 'Ouvrir les réglages de l’appareil';

  @override
  String get notificationPermissionUnavailableTitle =>
      'Notifications indisponibles';

  @override
  String get notificationPermissionUnavailableDescription =>
      'Les contrôles de notification ne sont pas disponibles sur cet appareil, mais le suivi des habitudes fonctionne toujours.';

  @override
  String get dailyReminderNotificationTitle =>
      'Votre quête Dayforge vous attend';

  @override
  String get dailyReminderNotificationBody =>
      'Consultez les habitudes du jour et poursuivez votre quête.';

  @override
  String get reminderChannelName => 'Rappels d’habitudes';

  @override
  String get reminderChannelDescription =>
      'Rappels que vous programmez dans Dayforge';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get firstHabitTitle => 'Commencez votre première quête';

  @override
  String get firstHabitDescription =>
      'Créez une petite habitude maintenant, ou explorez Dayforge et ajoutez-la quand vous serez prêt.';

  @override
  String get firstHabitTip =>
      'Une habitude de deux minutes est un excellent point de départ.';

  @override
  String get createFirstHabit => 'Créer ma première habitude';

  @override
  String get exploreFirst => 'Explorer d\'abord';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get reducedMotionTitle => 'Réduire les animations';

  @override
  String get reducedMotionDescription =>
      'Utiliser des transitions immédiates et moins d\'animations.';

  @override
  String get habitPreferencesTitle => 'Préférences des habitudes';

  @override
  String get historicalEditingTitle => 'Modifier les entrées passées';

  @override
  String get historicalEditingDescription =>
      'Définit jusqu\'à quelle date les suivis peuvent être modifiés.';

  @override
  String get lastSevenDays => '7 derniers jours';

  @override
  String get allHistory => 'Tout l\'historique';

  @override
  String get historicalEditingDisabled => 'Ne pas autoriser';

  @override
  String get localDataPrivacyNote =>
      'Vos paramètres et vos habitudes restent sur cet appareil, sauf si vous choisissez de les exporter.';

  @override
  String get backupTitle => 'Sauvegarde et restauration';

  @override
  String get backupFileTypeLabel => 'Sauvegarde Dayforge';

  @override
  String get backupDescription =>
      'Exportez vos données locales ou examinez une sauvegarde avant de la restaurer.';

  @override
  String get exportBackup => 'Exporter la sauvegarde';

  @override
  String get inspectBackup => 'Examiner une sauvegarde';

  @override
  String get backupSaved => 'Sauvegarde enregistrée.';

  @override
  String get backupReadError =>
      'Cette sauvegarde ne peut pas être lue en toute sécurité.';

  @override
  String get backupUnsupportedVersion =>
      'Cette sauvegarde a été créée par une version plus récente de Dayforge.';

  @override
  String get backupPreview => 'Aperçu de la sauvegarde';

  @override
  String backupRecords(int count) {
    return '$count enregistrements';
  }

  @override
  String get backupIntegrityValid => 'Somme de contrôle vérifiée';

  @override
  String get backupIntegrityInvalid => 'La somme de contrôle ne correspond pas';

  @override
  String get restoreBackup => 'Restaurer la sauvegarde';

  @override
  String get restoreBackupWarning =>
      'Cette action remplace toutes les données Dayforge actuelles. Si une ligne échoue, rien ne sera modifié.';

  @override
  String get backupRestored => 'Sauvegarde restaurée.';

  @override
  String get createHabitTitle => 'Créer une habitude';

  @override
  String get editHabitTitle => 'Modifier l\'habitude';

  @override
  String get habitNameLabel => 'Nom de l\'habitude';

  @override
  String get habitNameHint => 'Lire pendant 10 minutes';

  @override
  String get habitNameRequired => 'Saisissez le nom de l\'habitude.';

  @override
  String get descriptionOptional => 'Description (facultative)';

  @override
  String get difficultyTitle => 'Difficulté';

  @override
  String get difficultyEasy => 'Facile';

  @override
  String get difficultyMedium => 'Moyenne';

  @override
  String get difficultyHard => 'Difficile';

  @override
  String get selectedDaysTitle => 'Choisir des jours précis';

  @override
  String get selectedDaysDescription =>
      'L\'habitude apparaît uniquement les jours sélectionnés.';

  @override
  String get everyDayDescription => 'L\'habitude apparaît tous les jours.';

  @override
  String get selectOneDay => 'Sélectionnez au moins un jour.';

  @override
  String get createHabitAction => 'Créer l\'habitude';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get completeToday => 'Terminer aujourd\'hui';

  @override
  String get habitCompleted => 'Habitude terminée !';

  @override
  String get habitNotDue => 'Cette habitude n\'est pas prévue aujourd\'hui.';

  @override
  String get habitNotFound => 'Habitude introuvable.';

  @override
  String get chooseTrackingType => 'Comment voulez-vous la suivre ?';

  @override
  String get binaryHabit => 'Oui ou non';

  @override
  String get binaryHabitDescription =>
      'Marquez l\'habitude comme terminée en un geste.';

  @override
  String get numericHabit => 'Nombre ou quantité';

  @override
  String get numericHabitDescription =>
      'Progressez vers un objectif quotidien.';

  @override
  String get createNumericHabit => 'Créer une habitude numérique';

  @override
  String get targetValue => 'Objectif';

  @override
  String get unitLabel => 'Unité';

  @override
  String get positiveNumberRequired => 'Saisissez un nombre supérieur à zéro.';

  @override
  String get unitRequired => 'Saisissez une unité.';

  @override
  String get addProgress => 'Ajouter une progression';

  @override
  String get recordProgress => 'Enregistrer la progression';

  @override
  String numericTarget(double target, String unit) {
    return 'Objectif : $target $unit';
  }

  @override
  String get nonNegativeNumberRequired =>
      'Saisissez zéro ou un nombre positif.';

  @override
  String get saveProgress => 'Enregistrer la progression';

  @override
  String get timedHabit => 'Minuteur';

  @override
  String get timedHabitDescription =>
      'Suivez votre temps de concentration vers un objectif.';

  @override
  String get createTimedHabit => 'Créer une habitude chronométrée';

  @override
  String get targetMinutes => 'Minutes ciblées';

  @override
  String get startTimer => 'Démarrer le minuteur';

  @override
  String get pauseTimer => 'Pause';

  @override
  String get resumeTimer => 'Reprendre';

  @override
  String get finishTimer => 'Terminer la session';

  @override
  String elapsedTime(String time) {
    return 'Temps écoulé $time';
  }

  @override
  String get avoidanceHabit => 'Éviter quelque chose';

  @override
  String get avoidanceHabitDescription =>
      'Confirmez une journée réussie sans ce comportement.';

  @override
  String get createAvoidanceHabit => 'Créer une habitude d\'évitement';

  @override
  String get avoidanceNameLabel => 'Comportement à éviter';

  @override
  String get avoidanceNameHint => 'Pas de boissons sucrées';

  @override
  String get iAvoidedIt => 'Je l\'ai évité aujourd\'hui';

  @override
  String get confirmAvoidanceTitle => 'Confirmer la réussite du jour ?';

  @override
  String get confirmAvoidanceDescription =>
      'Confirmez uniquement après avoir évité ce comportement pendant toute la journée.';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get confirmSuccessAction => 'Confirmer la réussite';

  @override
  String get avoidanceSuccessRecorded => 'Réussite d\'évitement enregistrée.';

  @override
  String get manageEntry => 'Gérer l\'entrée';

  @override
  String get entryNote => 'Note';

  @override
  String get markComplete => 'Terminer';

  @override
  String get skipEntry => 'Ignorer';

  @override
  String get markFailed => 'Marquer comme manquée';

  @override
  String get saveNote => 'Enregistrer la note';

  @override
  String get undoEntry => 'Annuler l\'entrée';

  @override
  String get pauseHabit => 'Mettre l\'habitude en pause';

  @override
  String get resumeHabit => 'Reprendre l\'habitude';

  @override
  String get archiveHabit => 'Archiver l\'habitude';

  @override
  String get restoreHabit => 'Restaurer l\'habitude';

  @override
  String get deleteHabit => 'Supprimer l\'habitude';

  @override
  String get deleteHabitTitle => 'Supprimer cette habitude ?';

  @override
  String get deleteHabitDescription =>
      'L\'habitude est retirée des listes actives. Vous pouvez annuler immédiatement.';

  @override
  String get habitDeleted => 'Habitude supprimée.';

  @override
  String get undoAction => 'Annuler';

  @override
  String get habitLibrary => 'Bibliothèque d\'habitudes';

  @override
  String get habitLibraryDescription =>
      'Recherchez, filtrez et gérez toutes vos habitudes.';

  @override
  String get searchHabits => 'Rechercher des habitudes';

  @override
  String get allHabits => 'Tous les types';

  @override
  String get statusFilter => 'Statut';

  @override
  String get anyStatus => 'Tous les statuts';

  @override
  String get statusActive => 'Active';

  @override
  String get statusPaused => 'En pause';

  @override
  String get statusArchived => 'Archivée';

  @override
  String get statusDeleted => 'Supprimée';

  @override
  String get noHabitsFound => 'Aucune habitude trouvée';

  @override
  String get adjustHabitFilters =>
      'Essayez une autre recherche ou un autre filtre.';

  @override
  String get trackingType => 'Type de suivi';

  @override
  String get habitStatus => 'Statut';

  @override
  String get scheduleLabel => 'Planification';

  @override
  String get scheduleDaily => 'Tous les jours';

  @override
  String get scheduleSelectedDays => 'Jours sélectionnés';

  @override
  String get scheduleWeekdays => 'Jours de semaine';

  @override
  String get scheduleWeekends => 'Week-ends';

  @override
  String get scheduleInterval => 'Tous les quelques jours';

  @override
  String get scheduleSpecificDates => 'Dates précises';

  @override
  String get schedulePeriodQuota => 'Objectif hebdomadaire ou mensuel';

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get calendarLegend => 'Légende de progression du calendrier';

  @override
  String get completedDay => 'Terminée';

  @override
  String get partialDay => 'Partielle';

  @override
  String get missedDay => 'Manquée';

  @override
  String calendarDayNoActivity(String date) {
    return '$date : aucune habitude planifiée';
  }

  @override
  String calendarDayProgress(String date, int percentage, int scheduled) {
    return '$date : $percentage % terminés sur $scheduled habitudes planifiées';
  }

  @override
  String get monthlyView => 'Mois';

  @override
  String get weeklyView => 'Semaine';

  @override
  String get previousWeek => 'Semaine précédente';

  @override
  String get nextWeek => 'Semaine suivante';

  @override
  String weekDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String selectedDayTitle(String date) {
    return 'Habitudes du $date';
  }

  @override
  String get noScheduledHabitsDay =>
      'Aucune habitude n’était planifiée ce jour-là.';

  @override
  String get historyEditingUnavailable =>
      'Ce jour est en dehors de votre période de modification de l’historique.';

  @override
  String get historyCompleted => 'Terminée';

  @override
  String get historyPartial => 'Partiellement terminée';

  @override
  String get historySkipped => 'Ignorée';

  @override
  String get historyMissed => 'Manquée';

  @override
  String get historyPending => 'Non terminée';

  @override
  String get habitHistoryTitle => 'Historique de l’habitude';

  @override
  String get lastTwelveWeeks => '12 dernières semaines';

  @override
  String get recentEntries => 'Entrées récentes';

  @override
  String get noHabitHistory =>
      'Terminez ou ignorez l’habitude aujourd’hui pour commencer votre historique.';

  @override
  String get habitHeatmapLabel =>
      'Carte de progression de l’habitude sur douze semaines';

  @override
  String habitHeatmapDay(String date, String state) {
    return '$date : $state';
  }

  @override
  String get heatmapUnscheduled => 'Non planifiée';

  @override
  String get heatmapPaused => 'En pause';

  @override
  String historyEntryAmount(String value, String unit) {
    return '$value $unit';
  }

  @override
  String historyEntryMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get statisticsOverviewTitle => 'Votre progression en un coup d’œil';

  @override
  String get statisticsOverviewDescription =>
      'Un résumé local des habitudes et des étapes que vous avez enregistrées.';

  @override
  String get activeHabitsStatistic => 'Habitudes actives';

  @override
  String get totalCompletionsStatistic => 'Total des réussites';

  @override
  String get weekCompletionsStatistic => 'Réussites cette semaine';

  @override
  String get totalXpStatistic => 'XP totaux';

  @override
  String get trackedDaysStatistic => 'Jours avec activité';

  @override
  String get habitCompletionRate => 'Taux de réussite';

  @override
  String get currentStreakStatistic => 'Série actuelle';

  @override
  String get completionChartTitle => 'Tendance des réussites';

  @override
  String get timeRangeLabel => 'Période';

  @override
  String get lastThirtyDays => '30 derniers jours';

  @override
  String get noCompletionData =>
      'Aucune donnée de réussite pour cette période.';

  @override
  String completionChartSummary(int count, String range) {
    return '$count réussites sur les $range';
  }

  @override
  String get loadMoreEntries => 'Charger plus d’entrées';
}

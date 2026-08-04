// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'HabitQuest';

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
  String get appStartupError => 'HabitQuest n’a pas pu démarrer.';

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
  String get experienceProgress => 'Progression de l’expérience';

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
}

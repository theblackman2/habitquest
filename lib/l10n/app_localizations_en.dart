// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'HabitQuest';

  @override
  String get today => 'Today';

  @override
  String get calendar => 'Calendar';

  @override
  String get add => 'Add';

  @override
  String get progress => 'Progress';

  @override
  String get profile => 'Profile';

  @override
  String get habit => 'Habit';

  @override
  String get completeHabit => 'Complete habit';

  @override
  String get quest => 'Quest';

  @override
  String get appStartupError => 'HabitQuest could not start.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get routeUnavailable => 'This destination is unavailable.';

  @override
  String get goHome => 'Go home';
}

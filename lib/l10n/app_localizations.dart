import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Dayforge'**
  String get appName;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @habit.
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get habit;

  /// No description provided for @completeHabit.
  ///
  /// In en, this message translates to:
  /// **'Complete habit'**
  String get completeHabit;

  /// No description provided for @quest.
  ///
  /// In en, this message translates to:
  /// **'Quest'**
  String get quest;

  /// No description provided for @dailyQuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily quest'**
  String get dailyQuestTitle;

  /// No description provided for @questCompleteThreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Build momentum'**
  String get questCompleteThreeTitle;

  /// No description provided for @questCompleteThreeDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete {target} habits today.'**
  String questCompleteThreeDescription(int target);

  /// No description provided for @questCompleteTwoTitle.
  ///
  /// In en, this message translates to:
  /// **'Two steps forward'**
  String get questCompleteTwoTitle;

  /// No description provided for @questCompleteTwoDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete {target} habits today.'**
  String questCompleteTwoDescription(int target);

  /// No description provided for @questCompleteHardTitle.
  ///
  /// In en, this message translates to:
  /// **'Face a challenge'**
  String get questCompleteHardTitle;

  /// No description provided for @questCompleteHardDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete one hard habit today.'**
  String get questCompleteHardDescription;

  /// No description provided for @questProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {target}'**
  String questProgress(int current, int target);

  /// No description provided for @questXpReward.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String questXpReward(int xp);

  /// No description provided for @questCompleted.
  ///
  /// In en, this message translates to:
  /// **'Quest complete'**
  String get questCompleted;

  /// No description provided for @appStartupError.
  ///
  /// In en, this message translates to:
  /// **'Dayforge could not start.'**
  String get appStartupError;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @routeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This destination is unavailable.'**
  String get routeUnavailable;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go home'**
  String get goHome;

  /// No description provided for @componentGallery.
  ///
  /// In en, this message translates to:
  /// **'Component gallery'**
  String get componentGallery;

  /// No description provided for @primaryAction.
  ///
  /// In en, this message translates to:
  /// **'Primary action'**
  String get primaryAction;

  /// No description provided for @secondaryAction.
  ///
  /// In en, this message translates to:
  /// **'Secondary action'**
  String get secondaryAction;

  /// No description provided for @destructiveAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get destructiveAction;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @dailyProgress.
  ///
  /// In en, this message translates to:
  /// **'Daily progress'**
  String get dailyProgress;

  /// No description provided for @dailyHabitsCompleted.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} habits completed'**
  String dailyHabitsCompleted(int completed, int total);

  /// No description provided for @dailyCompletionPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String dailyCompletionPercent(int percent);

  /// No description provided for @dailyProgressStart.
  ///
  /// In en, this message translates to:
  /// **'Every step counts. Start when you\'re ready.'**
  String get dailyProgressStart;

  /// No description provided for @dailyProgressKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Good start — keep your quest moving.'**
  String get dailyProgressKeepGoing;

  /// No description provided for @dailyProgressAlmostThere.
  ///
  /// In en, this message translates to:
  /// **'You\'re almost there!'**
  String get dailyProgressAlmostThere;

  /// No description provided for @dailyProgressPerfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect day — every quest is complete!'**
  String get dailyProgressPerfect;

  /// No description provided for @habitDayStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1-day streak} other {{count}-day streak}}'**
  String habitDayStreak(int count);

  /// No description provided for @habitWeekStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 week streak} other {{count} week streak}}'**
  String habitWeekStreak(int count);

  /// No description provided for @habitMonthStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 month streak} other {{count} month streak}}'**
  String habitMonthStreak(int count);

  /// No description provided for @perfectDayStreak.
  ///
  /// In en, this message translates to:
  /// **'Perfect-day streak'**
  String get perfectDayStreak;

  /// No description provided for @perfectDayStreakValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 perfect day} other {{count} perfect days}}'**
  String perfectDayStreakValue(int count);

  /// No description provided for @badgeUnlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Badge unlocked!'**
  String get badgeUnlockedTitle;

  /// No description provided for @levelUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Level up!'**
  String get levelUpTitle;

  /// No description provided for @levelUpDescription.
  ///
  /// In en, this message translates to:
  /// **'You reached level {level}.'**
  String levelUpDescription(int level);

  /// No description provided for @perfectDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Perfect day!'**
  String get perfectDayTitle;

  /// No description provided for @perfectDayDescription.
  ///
  /// In en, this message translates to:
  /// **'You completed every habit scheduled for today.'**
  String get perfectDayDescription;

  /// No description provided for @celebrationContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get celebrationContinue;

  /// No description provided for @hapticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get hapticsTitle;

  /// No description provided for @hapticsDescription.
  ///
  /// In en, this message translates to:
  /// **'Use a gentle vibration when a habit is completed.'**
  String get hapticsDescription;

  /// No description provided for @soundTitle.
  ///
  /// In en, this message translates to:
  /// **'Completion sounds'**
  String get soundTitle;

  /// No description provided for @soundDescription.
  ///
  /// In en, this message translates to:
  /// **'Play a short system sound when a habit is completed.'**
  String get soundDescription;

  /// No description provided for @completionRecorded.
  ///
  /// In en, this message translates to:
  /// **'Habit completed'**
  String get completionRecorded;

  /// No description provided for @completionUndone.
  ///
  /// In en, this message translates to:
  /// **'Completion undone'**
  String get completionUndone;

  /// No description provided for @habitNumericProgress.
  ///
  /// In en, this message translates to:
  /// **'{value} of {target} {unit}'**
  String habitNumericProgress(String value, String target, String unit);

  /// No description provided for @habitTimedProgress.
  ///
  /// In en, this message translates to:
  /// **'{value} of {target}'**
  String habitTimedProgress(String value, String target);

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @morningSection.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morningSection;

  /// No description provided for @afternoonSection.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoonSection;

  /// No description provided for @eveningSection.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get eveningSection;

  /// No description provided for @anytimeSection.
  ///
  /// In en, this message translates to:
  /// **'Anytime'**
  String get anytimeSection;

  /// No description provided for @experienceProgress.
  ///
  /// In en, this message translates to:
  /// **'Experience progress'**
  String get experienceProgress;

  /// No description provided for @levelSummary.
  ///
  /// In en, this message translates to:
  /// **'Level {level} — {title}'**
  String levelSummary(int level, String title);

  /// No description provided for @levelXpProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {required} XP'**
  String levelXpProgress(String current, String required);

  /// No description provided for @levelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelBeginner;

  /// No description provided for @levelExplorer.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get levelExplorer;

  /// No description provided for @levelBuilder.
  ///
  /// In en, this message translates to:
  /// **'Builder'**
  String get levelBuilder;

  /// No description provided for @levelAchiever.
  ///
  /// In en, this message translates to:
  /// **'Achiever'**
  String get levelAchiever;

  /// No description provided for @levelChampion.
  ///
  /// In en, this message translates to:
  /// **'Champion'**
  String get levelChampion;

  /// No description provided for @levelMaster.
  ///
  /// In en, this message translates to:
  /// **'Master'**
  String get levelMaster;

  /// No description provided for @levelLegend.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get levelLegend;

  /// No description provided for @xpHabitCompletion.
  ///
  /// In en, this message translates to:
  /// **'Habit completed'**
  String get xpHabitCompletion;

  /// No description provided for @xpDailyQuest.
  ///
  /// In en, this message translates to:
  /// **'Daily quest completed'**
  String get xpDailyQuest;

  /// No description provided for @emptyStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Your journey starts here'**
  String get emptyStateTitle;

  /// No description provided for @emptyStateDescription.
  ///
  /// In en, this message translates to:
  /// **'Create your first habit and start earning XP.'**
  String get emptyStateDescription;

  /// No description provided for @errorStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorStateTitle;

  /// No description provided for @errorStateDescription.
  ///
  /// In en, this message translates to:
  /// **'Your data is safe. Try the action again.'**
  String get errorStateDescription;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// No description provided for @categoryFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get categoryFitness;

  /// No description provided for @categoryStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get categoryStudy;

  /// No description provided for @categoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get categoryWork;

  /// No description provided for @categoryPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get categoryPersonal;

  /// No description provided for @categoryFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get categoryFinance;

  /// No description provided for @categoryMindfulness.
  ///
  /// In en, this message translates to:
  /// **'Mindfulness'**
  String get categoryMindfulness;

  /// No description provided for @categorySocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get categorySocial;

  /// No description provided for @categoryCreativity.
  ///
  /// In en, this message translates to:
  /// **'Creativity'**
  String get categoryCreativity;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @achievementFirstStepTitle.
  ///
  /// In en, this message translates to:
  /// **'First Step'**
  String get achievementFirstStepTitle;

  /// No description provided for @achievementFirstStepDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete your first habit.'**
  String get achievementFirstStepDescription;

  /// No description provided for @achievementThreeDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Three-Day Streak'**
  String get achievementThreeDayTitle;

  /// No description provided for @achievementThreeDayDescription.
  ///
  /// In en, this message translates to:
  /// **'Maintain a habit for three scheduled occurrences.'**
  String get achievementThreeDayDescription;

  /// No description provided for @achievementSevenDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Seven-Day Streak'**
  String get achievementSevenDayTitle;

  /// No description provided for @achievementSevenDayDescription.
  ///
  /// In en, this message translates to:
  /// **'Maintain a habit for seven scheduled occurrences.'**
  String get achievementSevenDayDescription;

  /// No description provided for @achievementPerfectDayTitle.
  ///
  /// In en, this message translates to:
  /// **'First Perfect Day'**
  String get achievementPerfectDayTitle;

  /// No description provided for @achievementPerfectDayDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete every habit scheduled for one day.'**
  String get achievementPerfectDayDescription;

  /// No description provided for @achievementLevelFiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Growing Stronger'**
  String get achievementLevelFiveTitle;

  /// No description provided for @achievementLevelFiveDescription.
  ///
  /// In en, this message translates to:
  /// **'Reach level 5.'**
  String get achievementLevelFiveDescription;

  /// No description provided for @achievementBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress Keeper'**
  String get achievementBackupTitle;

  /// No description provided for @achievementBackupDescription.
  ///
  /// In en, this message translates to:
  /// **'Export your first backup.'**
  String get achievementBackupDescription;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Small steps, epic progress'**
  String get splashTagline;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Build habits that stick'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Turn small daily actions into lasting progress and a personal adventure.'**
  String get onboardingWelcomeDescription;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @onboardingGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Level up your life'**
  String get onboardingGameTitle;

  /// No description provided for @onboardingGameDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete habits, earn XP, build streaks, and unlock achievements at your own pace.'**
  String get onboardingGameDescription;

  /// No description provided for @onboardingPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress belongs to you'**
  String get onboardingPrivacyTitle;

  /// No description provided for @onboardingPrivacyDescription.
  ///
  /// In en, this message translates to:
  /// **'Everything works offline and stays on your device unless you choose to export or share it.'**
  String get onboardingPrivacyDescription;

  /// No description provided for @worksOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get worksOffline;

  /// No description provided for @skipAction.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipAction;

  /// No description provided for @backAction.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backAction;

  /// No description provided for @nextAction.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextAction;

  /// No description provided for @startSetupAction.
  ///
  /// In en, this message translates to:
  /// **'Personalize my quest'**
  String get startSetupAction;

  /// No description provided for @onboardingStep.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStep(int current, int total);

  /// No description provided for @personalizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Make Dayforge yours'**
  String get personalizeTitle;

  /// No description provided for @personalizeDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how your quest looks and how weeks are organized. You can change these later.'**
  String get personalizeDescription;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @followDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get followDevice;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @followSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get followSystem;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightMode;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkMode;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentColor;

  /// No description provided for @accentColorOption.
  ///
  /// In en, this message translates to:
  /// **'{color} accent'**
  String accentColorOption(String color);

  /// No description provided for @weekStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Week starts on'**
  String get weekStartsOn;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @reminderSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminderSetupTitle;

  /// No description provided for @reminderSetupHeadline.
  ///
  /// In en, this message translates to:
  /// **'A gentle nudge, when you want it'**
  String get reminderSetupHeadline;

  /// No description provided for @reminderSetupDescription.
  ///
  /// In en, this message translates to:
  /// **'Dayforge works fully without notifications. Enable a daily reminder only if it helps your routine.'**
  String get reminderSetupDescription;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Remind me each day'**
  String get dailyReminder;

  /// No description provided for @dailyReminderDescription.
  ///
  /// In en, this message translates to:
  /// **'A local notification summarizes what remains.'**
  String get dailyReminderDescription;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @notificationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'You stay in control'**
  String get notificationPermissionTitle;

  /// No description provided for @notificationPermissionEducation.
  ///
  /// In en, this message translates to:
  /// **'System permission is requested only when a reminder is ready to be scheduled. If you decline, every tracking feature still works.'**
  String get notificationPermissionEducation;

  /// No description provided for @notificationActionComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get notificationActionComplete;

  /// No description provided for @notificationActionSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get notificationActionSnooze;

  /// No description provided for @notificationActionOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notificationActionOpen;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotifications;

  /// No description provided for @notificationPermissionGrantedTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled'**
  String get notificationPermissionGrantedTitle;

  /// No description provided for @notificationPermissionGrantedDescription.
  ///
  /// In en, this message translates to:
  /// **'Dayforge can deliver the reminders you choose.'**
  String get notificationPermissionGrantedDescription;

  /// No description provided for @notificationPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notificationPermissionDeniedTitle;

  /// No description provided for @notificationPermissionDeniedDescription.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications in device settings to receive your scheduled reminders.'**
  String get notificationPermissionDeniedDescription;

  /// No description provided for @openDeviceSettings.
  ///
  /// In en, this message translates to:
  /// **'Open device settings'**
  String get openDeviceSettings;

  /// No description provided for @notificationPermissionUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications unavailable'**
  String get notificationPermissionUnavailableTitle;

  /// No description provided for @notificationPermissionUnavailableDescription.
  ///
  /// In en, this message translates to:
  /// **'Notification controls are not available on this device, but habit tracking still works.'**
  String get notificationPermissionUnavailableDescription;

  /// No description provided for @dailyReminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Dayforge awaits'**
  String get dailyReminderNotificationTitle;

  /// No description provided for @dailyReminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Check today’s habits and keep your quest moving.'**
  String get dailyReminderNotificationBody;

  /// No description provided for @reminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Habit reminders'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders scheduled by you in Dayforge'**
  String get reminderChannelDescription;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @firstHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Begin your first quest'**
  String get firstHabitTitle;

  /// No description provided for @firstHabitDescription.
  ///
  /// In en, this message translates to:
  /// **'Create one small habit now, or explore Dayforge and add it when you are ready.'**
  String get firstHabitDescription;

  /// No description provided for @firstHabitTip.
  ///
  /// In en, this message translates to:
  /// **'A habit that takes two minutes is a great place to start.'**
  String get firstHabitTip;

  /// No description provided for @createFirstHabit.
  ///
  /// In en, this message translates to:
  /// **'Create my first habit'**
  String get createFirstHabit;

  /// No description provided for @exploreFirst.
  ///
  /// In en, this message translates to:
  /// **'Explore first'**
  String get exploreFirst;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @reducedMotionTitle.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reducedMotionTitle;

  /// No description provided for @reducedMotionDescription.
  ///
  /// In en, this message translates to:
  /// **'Use immediate transitions and fewer animations.'**
  String get reducedMotionDescription;

  /// No description provided for @habitPreferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Habit preferences'**
  String get habitPreferencesTitle;

  /// No description provided for @historicalEditingTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit past entries'**
  String get historicalEditingTitle;

  /// No description provided for @historicalEditingDescription.
  ///
  /// In en, this message translates to:
  /// **'Controls how far back completion records can be changed.'**
  String get historicalEditingDescription;

  /// No description provided for @lastSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get lastSevenDays;

  /// No description provided for @allHistory.
  ///
  /// In en, this message translates to:
  /// **'All history'**
  String get allHistory;

  /// No description provided for @historicalEditingDisabled.
  ///
  /// In en, this message translates to:
  /// **'Do not allow'**
  String get historicalEditingDisabled;

  /// No description provided for @localDataPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your settings and habit data stay on this device unless you explicitly export them.'**
  String get localDataPrivacyNote;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get backupTitle;

  /// No description provided for @backupFileTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Dayforge backup'**
  String get backupFileTypeLabel;

  /// No description provided for @backupDescription.
  ///
  /// In en, this message translates to:
  /// **'Export your local data or inspect a backup before restoring it.'**
  String get backupDescription;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get exportBackup;

  /// No description provided for @inspectBackup.
  ///
  /// In en, this message translates to:
  /// **'Inspect backup'**
  String get inspectBackup;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupSaved;

  /// No description provided for @backupReadError.
  ///
  /// In en, this message translates to:
  /// **'This backup could not be read safely.'**
  String get backupReadError;

  /// No description provided for @backupUnsupportedVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was created by a newer Dayforge version.'**
  String get backupUnsupportedVersion;

  /// No description provided for @backupPreview.
  ///
  /// In en, this message translates to:
  /// **'Backup preview'**
  String get backupPreview;

  /// No description provided for @backupRecords.
  ///
  /// In en, this message translates to:
  /// **'{count} records'**
  String backupRecords(int count);

  /// No description provided for @backupIntegrityValid.
  ///
  /// In en, this message translates to:
  /// **'Checksum verified'**
  String get backupIntegrityValid;

  /// No description provided for @backupIntegrityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Checksum does not match'**
  String get backupIntegrityInvalid;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restoreBackup;

  /// No description provided for @restoreBackupWarning.
  ///
  /// In en, this message translates to:
  /// **'This replaces all current Dayforge data. If any row fails, nothing will be changed.'**
  String get restoreBackupWarning;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get backupRestored;

  /// No description provided for @createHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a habit'**
  String get createHabitTitle;

  /// No description provided for @editHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get editHabitTitle;

  /// No description provided for @habitNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitNameLabel;

  /// No description provided for @habitNameHint.
  ///
  /// In en, this message translates to:
  /// **'Read for 10 minutes'**
  String get habitNameHint;

  /// No description provided for @habitNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a habit name.'**
  String get habitNameRequired;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @difficultyTitle.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficultyTitle;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @selectedDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose specific days'**
  String get selectedDaysTitle;

  /// No description provided for @selectedDaysDescription.
  ///
  /// In en, this message translates to:
  /// **'The habit appears only on your selected days.'**
  String get selectedDaysDescription;

  /// No description provided for @everyDayDescription.
  ///
  /// In en, this message translates to:
  /// **'The habit appears every day.'**
  String get everyDayDescription;

  /// No description provided for @selectOneDay.
  ///
  /// In en, this message translates to:
  /// **'Select at least one day.'**
  String get selectOneDay;

  /// No description provided for @createHabitAction.
  ///
  /// In en, this message translates to:
  /// **'Create habit'**
  String get createHabitAction;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @completeToday.
  ///
  /// In en, this message translates to:
  /// **'Complete today'**
  String get completeToday;

  /// No description provided for @habitCompleted.
  ///
  /// In en, this message translates to:
  /// **'Habit completed!'**
  String get habitCompleted;

  /// No description provided for @habitNotDue.
  ///
  /// In en, this message translates to:
  /// **'This habit is not scheduled for today.'**
  String get habitNotDue;

  /// No description provided for @habitNotFound.
  ///
  /// In en, this message translates to:
  /// **'Habit not found.'**
  String get habitNotFound;

  /// No description provided for @chooseTrackingType.
  ///
  /// In en, this message translates to:
  /// **'How do you want to track it?'**
  String get chooseTrackingType;

  /// No description provided for @binaryHabit.
  ///
  /// In en, this message translates to:
  /// **'Yes or no'**
  String get binaryHabit;

  /// No description provided for @binaryHabitDescription.
  ///
  /// In en, this message translates to:
  /// **'Mark the habit complete with one tap.'**
  String get binaryHabitDescription;

  /// No description provided for @numericHabit.
  ///
  /// In en, this message translates to:
  /// **'Number or amount'**
  String get numericHabit;

  /// No description provided for @numericHabitDescription.
  ///
  /// In en, this message translates to:
  /// **'Build progress toward a daily target.'**
  String get numericHabitDescription;

  /// No description provided for @createNumericHabit.
  ///
  /// In en, this message translates to:
  /// **'Create a numeric habit'**
  String get createNumericHabit;

  /// No description provided for @targetValue.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get targetValue;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @positiveNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a number greater than zero.'**
  String get positiveNumberRequired;

  /// No description provided for @unitRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a unit.'**
  String get unitRequired;

  /// No description provided for @addProgress.
  ///
  /// In en, this message translates to:
  /// **'Add progress'**
  String get addProgress;

  /// No description provided for @recordProgress.
  ///
  /// In en, this message translates to:
  /// **'Record progress'**
  String get recordProgress;

  /// No description provided for @numericTarget.
  ///
  /// In en, this message translates to:
  /// **'Target: {target} {unit}'**
  String numericTarget(double target, String unit);

  /// No description provided for @nonNegativeNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter zero or a positive number.'**
  String get nonNegativeNumberRequired;

  /// No description provided for @saveProgress.
  ///
  /// In en, this message translates to:
  /// **'Save progress'**
  String get saveProgress;

  /// No description provided for @timedHabit.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timedHabit;

  /// No description provided for @timedHabitDescription.
  ///
  /// In en, this message translates to:
  /// **'Track focused time toward a duration target.'**
  String get timedHabitDescription;

  /// No description provided for @createTimedHabit.
  ///
  /// In en, this message translates to:
  /// **'Create a timed habit'**
  String get createTimedHabit;

  /// No description provided for @targetMinutes.
  ///
  /// In en, this message translates to:
  /// **'Target minutes'**
  String get targetMinutes;

  /// No description provided for @startTimer.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get startTimer;

  /// No description provided for @pauseTimer.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseTimer;

  /// No description provided for @resumeTimer.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeTimer;

  /// No description provided for @finishTimer.
  ///
  /// In en, this message translates to:
  /// **'Finish session'**
  String get finishTimer;

  /// No description provided for @elapsedTime.
  ///
  /// In en, this message translates to:
  /// **'Elapsed time {time}'**
  String elapsedTime(String time);

  /// No description provided for @avoidanceHabit.
  ///
  /// In en, this message translates to:
  /// **'Avoid something'**
  String get avoidanceHabit;

  /// No description provided for @avoidanceHabitDescription.
  ///
  /// In en, this message translates to:
  /// **'Confirm a successful day without the behavior.'**
  String get avoidanceHabitDescription;

  /// No description provided for @createAvoidanceHabit.
  ///
  /// In en, this message translates to:
  /// **'Create an avoidance habit'**
  String get createAvoidanceHabit;

  /// No description provided for @avoidanceNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Behavior to avoid'**
  String get avoidanceNameLabel;

  /// No description provided for @avoidanceNameHint.
  ///
  /// In en, this message translates to:
  /// **'No sugary drinks'**
  String get avoidanceNameHint;

  /// No description provided for @iAvoidedIt.
  ///
  /// In en, this message translates to:
  /// **'I avoided it today'**
  String get iAvoidedIt;

  /// No description provided for @confirmAvoidanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm today\'s success?'**
  String get confirmAvoidanceTitle;

  /// No description provided for @confirmAvoidanceDescription.
  ///
  /// In en, this message translates to:
  /// **'Only confirm after you successfully avoided this behavior for today.'**
  String get confirmAvoidanceDescription;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @confirmSuccessAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm success'**
  String get confirmSuccessAction;

  /// No description provided for @avoidanceSuccessRecorded.
  ///
  /// In en, this message translates to:
  /// **'Avoidance success recorded.'**
  String get avoidanceSuccessRecorded;

  /// No description provided for @manageEntry.
  ///
  /// In en, this message translates to:
  /// **'Manage entry'**
  String get manageEntry;

  /// No description provided for @entryNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get entryNote;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get markComplete;

  /// No description provided for @skipEntry.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipEntry;

  /// No description provided for @markFailed.
  ///
  /// In en, this message translates to:
  /// **'Mark missed'**
  String get markFailed;

  /// No description provided for @saveNote.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get saveNote;

  /// No description provided for @undoEntry.
  ///
  /// In en, this message translates to:
  /// **'Undo entry'**
  String get undoEntry;

  /// No description provided for @pauseHabit.
  ///
  /// In en, this message translates to:
  /// **'Pause habit'**
  String get pauseHabit;

  /// No description provided for @resumeHabit.
  ///
  /// In en, this message translates to:
  /// **'Resume habit'**
  String get resumeHabit;

  /// No description provided for @archiveHabit.
  ///
  /// In en, this message translates to:
  /// **'Archive habit'**
  String get archiveHabit;

  /// No description provided for @restoreHabit.
  ///
  /// In en, this message translates to:
  /// **'Restore habit'**
  String get restoreHabit;

  /// No description provided for @deleteHabit.
  ///
  /// In en, this message translates to:
  /// **'Delete habit'**
  String get deleteHabit;

  /// No description provided for @deleteHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this habit?'**
  String get deleteHabitTitle;

  /// No description provided for @deleteHabitDescription.
  ///
  /// In en, this message translates to:
  /// **'The habit is removed from your active lists. You can undo immediately.'**
  String get deleteHabitDescription;

  /// No description provided for @habitDeleted.
  ///
  /// In en, this message translates to:
  /// **'Habit deleted.'**
  String get habitDeleted;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @habitLibrary.
  ///
  /// In en, this message translates to:
  /// **'Habit library'**
  String get habitLibrary;

  /// No description provided for @habitLibraryDescription.
  ///
  /// In en, this message translates to:
  /// **'Search, filter, and manage every habit.'**
  String get habitLibraryDescription;

  /// No description provided for @searchHabits.
  ///
  /// In en, this message translates to:
  /// **'Search habits'**
  String get searchHabits;

  /// No description provided for @allHabits.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allHabits;

  /// No description provided for @statusFilter.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusFilter;

  /// No description provided for @anyStatus.
  ///
  /// In en, this message translates to:
  /// **'Any status'**
  String get anyStatus;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get statusArchived;

  /// No description provided for @statusDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get statusDeleted;

  /// No description provided for @noHabitsFound.
  ///
  /// In en, this message translates to:
  /// **'No habits found'**
  String get noHabitsFound;

  /// No description provided for @adjustHabitFilters.
  ///
  /// In en, this message translates to:
  /// **'Try another search or filter.'**
  String get adjustHabitFilters;

  /// No description provided for @trackingType.
  ///
  /// In en, this message translates to:
  /// **'Tracking type'**
  String get trackingType;

  /// No description provided for @habitStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get habitStatus;

  /// No description provided for @scheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleLabel;

  /// No description provided for @scheduleDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get scheduleDaily;

  /// No description provided for @scheduleSelectedDays.
  ///
  /// In en, this message translates to:
  /// **'Selected days'**
  String get scheduleSelectedDays;

  /// No description provided for @scheduleWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get scheduleWeekdays;

  /// No description provided for @scheduleWeekends.
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get scheduleWeekends;

  /// No description provided for @scheduleInterval.
  ///
  /// In en, this message translates to:
  /// **'Every few days'**
  String get scheduleInterval;

  /// No description provided for @scheduleSpecificDates.
  ///
  /// In en, this message translates to:
  /// **'Specific dates'**
  String get scheduleSpecificDates;

  /// No description provided for @schedulePeriodQuota.
  ///
  /// In en, this message translates to:
  /// **'Weekly or monthly goal'**
  String get schedulePeriodQuota;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @calendarLegend.
  ///
  /// In en, this message translates to:
  /// **'Calendar completion legend'**
  String get calendarLegend;

  /// No description provided for @completedDay.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedDay;

  /// No description provided for @partialDay.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get partialDay;

  /// No description provided for @missedDay.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missedDay;

  /// No description provided for @calendarDayNoActivity.
  ///
  /// In en, this message translates to:
  /// **'{date}: no habits scheduled'**
  String calendarDayNoActivity(String date);

  /// No description provided for @calendarDayProgress.
  ///
  /// In en, this message translates to:
  /// **'{date}: {percentage}% complete across {scheduled} scheduled habits'**
  String calendarDayProgress(String date, int percentage, int scheduled);

  /// No description provided for @monthlyView.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthlyView;

  /// No description provided for @weeklyView.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get weeklyView;

  /// No description provided for @previousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @weekDateRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String weekDateRange(String start, String end);

  /// No description provided for @selectedDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Habits for {date}'**
  String selectedDayTitle(String date);

  /// No description provided for @noScheduledHabitsDay.
  ///
  /// In en, this message translates to:
  /// **'No habits were scheduled for this day.'**
  String get noScheduledHabitsDay;

  /// No description provided for @historyEditingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This day is outside your historical-editing window.'**
  String get historyEditingUnavailable;

  /// No description provided for @historyCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get historyCompleted;

  /// No description provided for @historyPartial.
  ///
  /// In en, this message translates to:
  /// **'Partially completed'**
  String get historyPartial;

  /// No description provided for @historySkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get historySkipped;

  /// No description provided for @historyMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get historyMissed;

  /// No description provided for @historyPending.
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get historyPending;

  /// No description provided for @habitHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Habit history'**
  String get habitHistoryTitle;

  /// No description provided for @lastTwelveWeeks.
  ///
  /// In en, this message translates to:
  /// **'Last 12 weeks'**
  String get lastTwelveWeeks;

  /// No description provided for @recentEntries.
  ///
  /// In en, this message translates to:
  /// **'Recent entries'**
  String get recentEntries;

  /// No description provided for @noHabitHistory.
  ///
  /// In en, this message translates to:
  /// **'Complete or skip today to start building your history.'**
  String get noHabitHistory;

  /// No description provided for @habitHeatmapLabel.
  ///
  /// In en, this message translates to:
  /// **'Twelve-week habit completion heatmap'**
  String get habitHeatmapLabel;

  /// No description provided for @habitHeatmapDay.
  ///
  /// In en, this message translates to:
  /// **'{date}: {state}'**
  String habitHeatmapDay(String date, String state);

  /// No description provided for @heatmapUnscheduled.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled'**
  String get heatmapUnscheduled;

  /// No description provided for @heatmapPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get heatmapPaused;

  /// No description provided for @historyEntryAmount.
  ///
  /// In en, this message translates to:
  /// **'{value} {unit}'**
  String historyEntryAmount(String value, String unit);

  /// No description provided for @historyEntryMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String historyEntryMinutes(int minutes);

  /// No description provided for @statisticsOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress at a glance'**
  String get statisticsOverviewTitle;

  /// No description provided for @statisticsOverviewDescription.
  ///
  /// In en, this message translates to:
  /// **'A local summary of the habits and milestones you have recorded.'**
  String get statisticsOverviewDescription;

  /// No description provided for @activeHabitsStatistic.
  ///
  /// In en, this message translates to:
  /// **'Active habits'**
  String get activeHabitsStatistic;

  /// No description provided for @totalCompletionsStatistic.
  ///
  /// In en, this message translates to:
  /// **'Total completions'**
  String get totalCompletionsStatistic;

  /// No description provided for @weekCompletionsStatistic.
  ///
  /// In en, this message translates to:
  /// **'Completed this week'**
  String get weekCompletionsStatistic;

  /// No description provided for @totalXpStatistic.
  ///
  /// In en, this message translates to:
  /// **'Total XP'**
  String get totalXpStatistic;

  /// No description provided for @trackedDaysStatistic.
  ///
  /// In en, this message translates to:
  /// **'Days with activity'**
  String get trackedDaysStatistic;

  /// No description provided for @habitCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get habitCompletionRate;

  /// No description provided for @currentStreakStatistic.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreakStatistic;

  /// No description provided for @completionChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Completion trend'**
  String get completionChartTitle;

  /// No description provided for @timeRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time range'**
  String get timeRangeLabel;

  /// No description provided for @lastThirtyDays.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get lastThirtyDays;

  /// No description provided for @noCompletionData.
  ///
  /// In en, this message translates to:
  /// **'No completion data for this range.'**
  String get noCompletionData;

  /// No description provided for @completionChartSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} completions in the {range}'**
  String completionChartSummary(int count, String range);

  /// No description provided for @loadMoreEntries.
  ///
  /// In en, this message translates to:
  /// **'Load more entries'**
  String get loadMoreEntries;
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

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Dayforge';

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
  String get dailyQuestTitle => 'Daily quest';

  @override
  String get questCompleteThreeTitle => 'Build momentum';

  @override
  String questCompleteThreeDescription(int target) {
    return 'Complete $target habits today.';
  }

  @override
  String get questCompleteTwoTitle => 'Two steps forward';

  @override
  String questCompleteTwoDescription(int target) {
    return 'Complete $target habits today.';
  }

  @override
  String get questCompleteHardTitle => 'Face a challenge';

  @override
  String get questCompleteHardDescription => 'Complete one hard habit today.';

  @override
  String questProgress(int current, int target) {
    return '$current / $target';
  }

  @override
  String questXpReward(int xp) {
    return '+$xp XP';
  }

  @override
  String get questCompleted => 'Quest complete';

  @override
  String get appStartupError => 'Dayforge could not start.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get routeUnavailable => 'This destination is unavailable.';

  @override
  String get goHome => 'Go home';

  @override
  String get componentGallery => 'Component gallery';

  @override
  String get primaryAction => 'Primary action';

  @override
  String get secondaryAction => 'Secondary action';

  @override
  String get destructiveAction => 'Delete';

  @override
  String get loading => 'Loading';

  @override
  String get dailyProgress => 'Daily progress';

  @override
  String dailyHabitsCompleted(int completed, int total) {
    return '$completed of $total habits completed';
  }

  @override
  String dailyCompletionPercent(int percent) {
    return '$percent% complete';
  }

  @override
  String get dailyProgressStart =>
      'Every step counts. Start when you\'re ready.';

  @override
  String get dailyProgressKeepGoing => 'Good start — keep your quest moving.';

  @override
  String get dailyProgressAlmostThere => 'You\'re almost there!';

  @override
  String get dailyProgressPerfect => 'Perfect day — every quest is complete!';

  @override
  String habitDayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String habitWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count week streak',
      one: '1 week streak',
    );
    return '$_temp0';
  }

  @override
  String habitMonthStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count month streak',
      one: '1 month streak',
    );
    return '$_temp0';
  }

  @override
  String get perfectDayStreak => 'Perfect-day streak';

  @override
  String perfectDayStreakValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perfect days',
      one: '1 perfect day',
    );
    return '$_temp0';
  }

  @override
  String get badgeUnlockedTitle => 'Badge unlocked!';

  @override
  String get levelUpTitle => 'Level up!';

  @override
  String levelUpDescription(int level) {
    return 'You reached level $level.';
  }

  @override
  String get perfectDayTitle => 'Perfect day!';

  @override
  String get perfectDayDescription =>
      'You completed every habit scheduled for today.';

  @override
  String get celebrationContinue => 'Continue';

  @override
  String get hapticsTitle => 'Haptic feedback';

  @override
  String get hapticsDescription =>
      'Use a gentle vibration when a habit is completed.';

  @override
  String get soundTitle => 'Completion sounds';

  @override
  String get soundDescription =>
      'Play a short system sound when a habit is completed.';

  @override
  String get completionRecorded => 'Habit completed';

  @override
  String get completionUndone => 'Completion undone';

  @override
  String habitNumericProgress(String value, String target, String unit) {
    return '$value of $target $unit';
  }

  @override
  String habitTimedProgress(String value, String target) {
    return '$value of $target';
  }

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get morningSection => 'Morning';

  @override
  String get afternoonSection => 'Afternoon';

  @override
  String get eveningSection => 'Evening';

  @override
  String get anytimeSection => 'Anytime';

  @override
  String get experienceProgress => 'Experience progress';

  @override
  String levelSummary(int level, String title) {
    return 'Level $level — $title';
  }

  @override
  String levelXpProgress(String current, String required) {
    return '$current / $required XP';
  }

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelExplorer => 'Explorer';

  @override
  String get levelBuilder => 'Builder';

  @override
  String get levelAchiever => 'Achiever';

  @override
  String get levelChampion => 'Champion';

  @override
  String get levelMaster => 'Master';

  @override
  String get levelLegend => 'Legend';

  @override
  String get xpHabitCompletion => 'Habit completed';

  @override
  String get xpDailyQuest => 'Daily quest completed';

  @override
  String get emptyStateTitle => 'Your journey starts here';

  @override
  String get emptyStateDescription =>
      'Create your first habit and start earning XP.';

  @override
  String get errorStateTitle => 'Something went wrong';

  @override
  String get errorStateDescription =>
      'Your data is safe. Try the action again.';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryFitness => 'Fitness';

  @override
  String get categoryStudy => 'Study';

  @override
  String get categoryWork => 'Work';

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get categoryFinance => 'Finance';

  @override
  String get categoryMindfulness => 'Mindfulness';

  @override
  String get categorySocial => 'Social';

  @override
  String get categoryCreativity => 'Creativity';

  @override
  String get categoryOther => 'Other';

  @override
  String get achievementFirstStepTitle => 'First Step';

  @override
  String get achievementFirstStepDescription => 'Complete your first habit.';

  @override
  String get achievementThreeDayTitle => 'Three-Day Streak';

  @override
  String get achievementThreeDayDescription =>
      'Maintain a habit for three scheduled occurrences.';

  @override
  String get achievementSevenDayTitle => 'Seven-Day Streak';

  @override
  String get achievementSevenDayDescription =>
      'Maintain a habit for seven scheduled occurrences.';

  @override
  String get achievementPerfectDayTitle => 'First Perfect Day';

  @override
  String get achievementPerfectDayDescription =>
      'Complete every habit scheduled for one day.';

  @override
  String get achievementLevelFiveTitle => 'Growing Stronger';

  @override
  String get achievementLevelFiveDescription => 'Reach level 5.';

  @override
  String get achievementBackupTitle => 'Progress Keeper';

  @override
  String get achievementBackupDescription => 'Export your first backup.';

  @override
  String get splashTagline => 'Small steps, epic progress';

  @override
  String get onboardingWelcomeTitle => 'Build habits that stick';

  @override
  String get onboardingWelcomeDescription =>
      'Turn small daily actions into lasting progress and a personal adventure.';

  @override
  String get continueAction => 'Continue';

  @override
  String get onboardingGameTitle => 'Level up your life';

  @override
  String get onboardingGameDescription =>
      'Complete habits, earn XP, build streaks, and unlock achievements at your own pace.';

  @override
  String get onboardingPrivacyTitle => 'Your progress belongs to you';

  @override
  String get onboardingPrivacyDescription =>
      'Everything works offline and stays on your device unless you choose to export or share it.';

  @override
  String get worksOffline => 'Works offline';

  @override
  String get skipAction => 'Skip';

  @override
  String get backAction => 'Back';

  @override
  String get nextAction => 'Next';

  @override
  String get startSetupAction => 'Personalize my quest';

  @override
  String onboardingStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get personalizeTitle => 'Make Dayforge yours';

  @override
  String get personalizeDescription =>
      'Choose how your quest looks and how weeks are organized. You can change these later.';

  @override
  String get languageTitle => 'Language';

  @override
  String get followDevice => 'Device';

  @override
  String get english => 'English';

  @override
  String get french => 'French';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get followSystem => 'System';

  @override
  String get lightMode => 'Light';

  @override
  String get darkMode => 'Dark';

  @override
  String get accentColor => 'Accent color';

  @override
  String accentColorOption(String color) {
    return '$color accent';
  }

  @override
  String get weekStartsOn => 'Week starts on';

  @override
  String get monday => 'Monday';

  @override
  String get sunday => 'Sunday';

  @override
  String get reminderSetupTitle => 'Daily reminder';

  @override
  String get reminderSetupHeadline => 'A gentle nudge, when you want it';

  @override
  String get reminderSetupDescription =>
      'Dayforge works fully without notifications. Enable a daily reminder only if it helps your routine.';

  @override
  String get dailyReminder => 'Remind me each day';

  @override
  String get dailyReminderDescription =>
      'A local notification summarizes what remains.';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get notificationPermissionTitle => 'You stay in control';

  @override
  String get notificationPermissionEducation =>
      'System permission is requested only when a reminder is ready to be scheduled. If you decline, every tracking feature still works.';

  @override
  String get notificationActionComplete => 'Complete';

  @override
  String get notificationActionSnooze => 'Snooze';

  @override
  String get notificationActionOpen => 'Open';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get notificationPermissionGrantedTitle => 'Notifications enabled';

  @override
  String get notificationPermissionGrantedDescription =>
      'Dayforge can deliver the reminders you choose.';

  @override
  String get notificationPermissionDeniedTitle => 'Notifications are off';

  @override
  String get notificationPermissionDeniedDescription =>
      'Enable notifications in device settings to receive your scheduled reminders.';

  @override
  String get openDeviceSettings => 'Open device settings';

  @override
  String get notificationPermissionUnavailableTitle =>
      'Notifications unavailable';

  @override
  String get notificationPermissionUnavailableDescription =>
      'Notification controls are not available on this device, but habit tracking still works.';

  @override
  String get dailyReminderNotificationTitle => 'Your Dayforge awaits';

  @override
  String get dailyReminderNotificationBody =>
      'Check today’s habits and keep your quest moving.';

  @override
  String get reminderChannelName => 'Habit reminders';

  @override
  String get reminderChannelDescription =>
      'Reminders scheduled by you in Dayforge';

  @override
  String get notNow => 'Not now';

  @override
  String get firstHabitTitle => 'Begin your first quest';

  @override
  String get firstHabitDescription =>
      'Create one small habit now, or explore Dayforge and add it when you are ready.';

  @override
  String get firstHabitTip =>
      'A habit that takes two minutes is a great place to start.';

  @override
  String get createFirstHabit => 'Create my first habit';

  @override
  String get exploreFirst => 'Explore first';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get reducedMotionTitle => 'Reduce motion';

  @override
  String get reducedMotionDescription =>
      'Use immediate transitions and fewer animations.';

  @override
  String get habitPreferencesTitle => 'Habit preferences';

  @override
  String get historicalEditingTitle => 'Edit past entries';

  @override
  String get historicalEditingDescription =>
      'Controls how far back completion records can be changed.';

  @override
  String get lastSevenDays => 'Last 7 days';

  @override
  String get allHistory => 'All history';

  @override
  String get historicalEditingDisabled => 'Do not allow';

  @override
  String get localDataPrivacyNote =>
      'Your settings and habit data stay on this device unless you explicitly export them.';

  @override
  String get backupTitle => 'Backup and restore';

  @override
  String get backupFileTypeLabel => 'Dayforge backup';

  @override
  String get backupDescription =>
      'Export your local data or inspect a backup before restoring it.';

  @override
  String get exportBackup => 'Export backup';

  @override
  String get inspectBackup => 'Inspect backup';

  @override
  String get backupSaved => 'Backup saved.';

  @override
  String get backupReadError => 'This backup could not be read safely.';

  @override
  String get backupUnsupportedVersion =>
      'This backup was created by a newer Dayforge version.';

  @override
  String get backupPreview => 'Backup preview';

  @override
  String backupRecords(int count) {
    return '$count records';
  }

  @override
  String get backupIntegrityValid => 'Checksum verified';

  @override
  String get backupIntegrityInvalid => 'Checksum does not match';

  @override
  String get restoreBackup => 'Restore backup';

  @override
  String get restoreBackupWarning =>
      'This replaces all current Dayforge data. If any row fails, nothing will be changed.';

  @override
  String get backupRestored => 'Backup restored.';

  @override
  String get createHabitTitle => 'Create a habit';

  @override
  String get editHabitTitle => 'Edit habit';

  @override
  String get habitNameLabel => 'Habit name';

  @override
  String get habitNameHint => 'Read for 10 minutes';

  @override
  String get habitNameRequired => 'Enter a habit name.';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get difficultyTitle => 'Difficulty';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get selectedDaysTitle => 'Choose specific days';

  @override
  String get selectedDaysDescription =>
      'The habit appears only on your selected days.';

  @override
  String get everyDayDescription => 'The habit appears every day.';

  @override
  String get selectOneDay => 'Select at least one day.';

  @override
  String get createHabitAction => 'Create habit';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get completeToday => 'Complete today';

  @override
  String get habitCompleted => 'Habit completed!';

  @override
  String get habitNotDue => 'This habit is not scheduled for today.';

  @override
  String get habitNotFound => 'Habit not found.';

  @override
  String get chooseTrackingType => 'How do you want to track it?';

  @override
  String get binaryHabit => 'Yes or no';

  @override
  String get binaryHabitDescription => 'Mark the habit complete with one tap.';

  @override
  String get numericHabit => 'Number or amount';

  @override
  String get numericHabitDescription => 'Build progress toward a daily target.';

  @override
  String get createNumericHabit => 'Create a numeric habit';

  @override
  String get targetValue => 'Target';

  @override
  String get unitLabel => 'Unit';

  @override
  String get positiveNumberRequired => 'Enter a number greater than zero.';

  @override
  String get unitRequired => 'Enter a unit.';

  @override
  String get addProgress => 'Add progress';

  @override
  String get recordProgress => 'Record progress';

  @override
  String numericTarget(double target, String unit) {
    return 'Target: $target $unit';
  }

  @override
  String get nonNegativeNumberRequired => 'Enter zero or a positive number.';

  @override
  String get saveProgress => 'Save progress';

  @override
  String get timedHabit => 'Timer';

  @override
  String get timedHabitDescription =>
      'Track focused time toward a duration target.';

  @override
  String get createTimedHabit => 'Create a timed habit';

  @override
  String get targetMinutes => 'Target minutes';

  @override
  String get startTimer => 'Start timer';

  @override
  String get pauseTimer => 'Pause';

  @override
  String get resumeTimer => 'Resume';

  @override
  String get finishTimer => 'Finish session';

  @override
  String elapsedTime(String time) {
    return 'Elapsed time $time';
  }

  @override
  String get avoidanceHabit => 'Avoid something';

  @override
  String get avoidanceHabitDescription =>
      'Confirm a successful day without the behavior.';

  @override
  String get createAvoidanceHabit => 'Create an avoidance habit';

  @override
  String get avoidanceNameLabel => 'Behavior to avoid';

  @override
  String get avoidanceNameHint => 'No sugary drinks';

  @override
  String get iAvoidedIt => 'I avoided it today';

  @override
  String get confirmAvoidanceTitle => 'Confirm today\'s success?';

  @override
  String get confirmAvoidanceDescription =>
      'Only confirm after you successfully avoided this behavior for today.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get confirmSuccessAction => 'Confirm success';

  @override
  String get avoidanceSuccessRecorded => 'Avoidance success recorded.';

  @override
  String get manageEntry => 'Manage entry';

  @override
  String get entryNote => 'Note';

  @override
  String get markComplete => 'Complete';

  @override
  String get skipEntry => 'Skip';

  @override
  String get markFailed => 'Mark missed';

  @override
  String get saveNote => 'Save note';

  @override
  String get undoEntry => 'Undo entry';

  @override
  String get pauseHabit => 'Pause habit';

  @override
  String get resumeHabit => 'Resume habit';

  @override
  String get archiveHabit => 'Archive habit';

  @override
  String get restoreHabit => 'Restore habit';

  @override
  String get deleteHabit => 'Delete habit';

  @override
  String get deleteHabitTitle => 'Delete this habit?';

  @override
  String get deleteHabitDescription =>
      'The habit is removed from your active lists. You can undo immediately.';

  @override
  String get habitDeleted => 'Habit deleted.';

  @override
  String get undoAction => 'Undo';

  @override
  String get habitLibrary => 'Habit library';

  @override
  String get habitLibraryDescription =>
      'Search, filter, and manage every habit.';

  @override
  String get searchHabits => 'Search habits';

  @override
  String get allHabits => 'All types';

  @override
  String get statusFilter => 'Status';

  @override
  String get anyStatus => 'Any status';

  @override
  String get statusActive => 'Active';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusArchived => 'Archived';

  @override
  String get statusDeleted => 'Deleted';

  @override
  String get noHabitsFound => 'No habits found';

  @override
  String get adjustHabitFilters => 'Try another search or filter.';

  @override
  String get trackingType => 'Tracking type';

  @override
  String get habitStatus => 'Status';

  @override
  String get scheduleLabel => 'Schedule';

  @override
  String get scheduleDaily => 'Every day';

  @override
  String get scheduleSelectedDays => 'Selected days';

  @override
  String get scheduleWeekdays => 'Weekdays';

  @override
  String get scheduleWeekends => 'Weekends';

  @override
  String get scheduleInterval => 'Every few days';

  @override
  String get scheduleSpecificDates => 'Specific dates';

  @override
  String get schedulePeriodQuota => 'Weekly or monthly goal';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get calendarLegend => 'Calendar completion legend';

  @override
  String get completedDay => 'Completed';

  @override
  String get partialDay => 'Partial';

  @override
  String get missedDay => 'Missed';

  @override
  String calendarDayNoActivity(String date) {
    return '$date: no habits scheduled';
  }

  @override
  String calendarDayProgress(String date, int percentage, int scheduled) {
    return '$date: $percentage% complete across $scheduled scheduled habits';
  }

  @override
  String get monthlyView => 'Month';

  @override
  String get weeklyView => 'Week';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String weekDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String selectedDayTitle(String date) {
    return 'Habits for $date';
  }

  @override
  String get noScheduledHabitsDay => 'No habits were scheduled for this day.';

  @override
  String get historyEditingUnavailable =>
      'This day is outside your historical-editing window.';

  @override
  String get historyCompleted => 'Completed';

  @override
  String get historyPartial => 'Partially completed';

  @override
  String get historySkipped => 'Skipped';

  @override
  String get historyMissed => 'Missed';

  @override
  String get historyPending => 'Not completed';

  @override
  String get habitHistoryTitle => 'Habit history';

  @override
  String get lastTwelveWeeks => 'Last 12 weeks';

  @override
  String get recentEntries => 'Recent entries';

  @override
  String get noHabitHistory =>
      'Complete or skip today to start building your history.';

  @override
  String get habitHeatmapLabel => 'Twelve-week habit completion heatmap';

  @override
  String habitHeatmapDay(String date, String state) {
    return '$date: $state';
  }

  @override
  String get heatmapUnscheduled => 'Not scheduled';

  @override
  String get heatmapPaused => 'Paused';

  @override
  String historyEntryAmount(String value, String unit) {
    return '$value $unit';
  }

  @override
  String historyEntryMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get statisticsOverviewTitle => 'Your progress at a glance';

  @override
  String get statisticsOverviewDescription =>
      'A local summary of the habits and milestones you have recorded.';

  @override
  String get activeHabitsStatistic => 'Active habits';

  @override
  String get totalCompletionsStatistic => 'Total completions';

  @override
  String get weekCompletionsStatistic => 'Completed this week';

  @override
  String get totalXpStatistic => 'Total XP';

  @override
  String get trackedDaysStatistic => 'Days with activity';

  @override
  String get habitCompletionRate => 'Completion rate';

  @override
  String get currentStreakStatistic => 'Current streak';

  @override
  String get completionChartTitle => 'Completion trend';

  @override
  String get timeRangeLabel => 'Time range';

  @override
  String get lastThirtyDays => 'Last 30 days';

  @override
  String get noCompletionData => 'No completion data for this range.';

  @override
  String completionChartSummary(int count, String range) {
    return '$count completions in the $range';
  }

  @override
  String get loadMoreEntries => 'Load more entries';
}

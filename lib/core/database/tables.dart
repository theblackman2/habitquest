import 'package:drift/drift.dart';

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get nameKey => text().nullable()();
  TextColumn get customName => text().nullable()();
  TextColumn get iconCode => text()();
  IntColumn get colorValue => integer()();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get type => text()();
  TextColumn get categoryId => text().nullable().references(
    Categories,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get iconCode => text()();
  IntColumn get colorValue => integer()();
  TextColumn get difficulty => text()();
  TextColumn get targetValue => text().nullable()();
  TextColumn get unit => text().nullable()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();
  TextColumn get status => text()();
  BoolColumn get shareName => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class HabitSchedules extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();
  TextColumn get scheduleType => text()();
  IntColumn get intervalValue => integer().nullable()();
  IntColumn get timesPerPeriod => integer().nullable()();
  TextColumn get periodType => text().nullable()();
  IntColumn get preferredMinuteOfDay => integer().nullable()();
  TextColumn get timezoneId => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ScheduleWeekdays extends Table {
  TextColumn get scheduleId =>
      text().references(HabitSchedules, #id, onDelete: KeyAction.cascade)();
  IntColumn get weekday => integer()();

  @override
  Set<Column<Object>> get primaryKey => {scheduleId, weekday};
}

class ScheduleDates extends Table {
  TextColumn get scheduleId =>
      text().references(HabitSchedules, #id, onDelete: KeyAction.cascade)();
  TextColumn get scheduledDate => text()();

  @override
  Set<Column<Object>> get primaryKey => {scheduleId, scheduledDate};
}

class HabitPausePeriods extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class HabitEntries extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();
  TextColumn get scheduledDate => text()();
  TextColumn get status => text()();
  TextColumn get numericValue => text().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['UNIQUE(habit_id, scheduled_date)'];
}

class TimerSessions extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();
  TextColumn get entryId => text().nullable().references(
    HabitEntries,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get pausedAt => dateTime().nullable()();
  IntColumn get accumulatedSeconds =>
      integer().withDefault(const Constant(0))();
  TextColumn get status => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Reminders extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().nullable().references(Habits, #id, onDelete: KeyAction.cascade)();
  TextColumn get reminderType => text()();
  IntColumn get minuteOfDay => integer()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get notificationId => integer().unique()();
  TextColumn get title => text().nullable()();
  TextColumn get sound => text().nullable()();
  BoolColumn get vibration => boolean().withDefault(const Constant(true))();
  IntColumn get snoozeMinutes => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ExperienceTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get sourceKey => text().unique()();
  TextColumn get sourceType => text()();
  TextColumn get sourceId => text().nullable()();
  IntColumn get amount => integer()();
  TextColumn get descriptionKey => text()();
  DateTimeColumn get earnedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Achievements extends Table {
  TextColumn get id => text()();
  TextColumn get category => text()();
  TextColumn get rarity => text()();
  TextColumn get titleKey => text()();
  TextColumn get descriptionKey => text()();
  IntColumn get targetValue => integer().nullable()();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class UserAchievements extends Table {
  TextColumn get id => text()();
  TextColumn get achievementId =>
      text().references(Achievements, #id, onDelete: KeyAction.cascade)();
  IntColumn get currentProgress => integer().withDefault(const Constant(0))();
  DateTimeColumn get unlockedAt => dateTime().nullable()();
  BoolColumn get isSeen => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {achievementId},
  ];
}

class Challenges extends Table {
  TextColumn get id => text()();
  TextColumn get templateId => text().nullable()();
  TextColumn get titleKey => text()();
  TextColumn get descriptionKey => text()();
  TextColumn get challengeType => text()();
  IntColumn get targetValue => integer()();
  IntColumn get currentValue => integer().withDefault(const Constant(0))();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  IntColumn get rewardXp => integer()();
  TextColumn get status => text()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class QuestInstances extends Table {
  TextColumn get id => text()();
  TextColumn get templateId => text()();
  TextColumn get logicalDate => text()();
  IntColumn get targetValue => integer()();
  IntColumn get currentValue => integer().withDefault(const Constant(0))();
  IntColumn get rewardXp => integer()();
  TextColumn get status => text()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {templateId, logicalDate},
  ];
}

class ApplicationSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

class WidgetSyncJobs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get reason => text()();
  TextColumn get payload => text().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get completedAt => dateTime().nullable()();
}

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart' as db;
import '../../achievements/application/achievement_metrics_calculator.dart';
import '../../achievements/data/drift_achievement_service.dart';
import '../../achievements/domain/achievement.dart';
import '../../gamification/data/drift_gamification_service.dart';
import '../../gamification/domain/gamification_service.dart';
import '../../quests/data/drift_quest_service.dart';
import '../../quests/domain/daily_quest.dart';
import '../../settings/application/habit_preferences_controller.dart';
import '../domain/habit_models.dart' as domain;

final class DriftHabitRepository implements domain.HabitRepository {
  DriftHabitRepository(
    this.database, {
    GamificationService? gamification,
    QuestService? quests,
    AchievementService? achievements,
    AchievementMetricsCalculator? achievementMetrics,
    this.weekStart = WeekStart.monday,
  }) : _gamification = gamification ?? DriftGamificationService(database),
       _quests = quests ?? DriftQuestService(database),
       _achievements = achievements ?? DriftAchievementService(database),
       _achievementMetrics =
           achievementMetrics ?? AchievementMetricsCalculator();

  final db.AppDatabase database;
  final GamificationService _gamification;
  final QuestService _quests;
  final AchievementService _achievements;
  final AchievementMetricsCalculator _achievementMetrics;
  final WeekStart weekStart;

  @override
  Stream<List<domain.HabitAggregate>> watchActive() {
    final query = database.select(database.habits)
      ..where((row) => row.status.equals(domain.HabitStatus.active.name))
      ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]);
    return query.watch().asyncMap((rows) async {
      final aggregates = <domain.HabitAggregate>[];
      for (final row in rows) {
        final habit = _mapHabit(row);
        final schedule = await _loadSchedule(habit);
        if (schedule != null) {
          aggregates.add(
            domain.HabitAggregate(habit: habit, schedule: schedule),
          );
        }
      }
      return aggregates;
    });
  }

  @override
  Stream<List<domain.HabitAggregate>> watchAll() {
    final query = database.select(database.habits)
      ..where((row) => row.status.isNotValue(domain.HabitStatus.deleted.name))
      ..orderBy([(row) => OrderingTerm.asc(row.name)]);
    return query.watch().asyncMap((rows) async {
      final values = <domain.HabitAggregate>[];
      for (final row in rows) {
        final habit = _mapHabit(row);
        final schedule = await _loadSchedule(habit);
        if (schedule != null) {
          values.add(domain.HabitAggregate(habit: habit, schedule: schedule));
        }
      }
      return values;
    });
  }

  @override
  Stream<List<domain.HabitEntry>> watchEntriesBetween(
    domain.LocalDate startDate,
    domain.LocalDate endDate,
  ) {
    final query = database.select(database.habitEntries)
      ..where(
        (row) =>
            row.scheduledDate.isBiggerOrEqualValue(
              startDate.toIso8601String(),
            ) &
            row.scheduledDate.isSmallerOrEqualValue(endDate.toIso8601String()),
      )
      ..orderBy([(row) => OrderingTerm.asc(row.scheduledDate)]);
    return query.watch().map((rows) => rows.map(_mapEntry).toList());
  }

  @override
  Stream<List<domain.HabitPausePeriod>> watchPausePeriodsFor(
    domain.LocalDate date,
  ) {
    final value = date.toIso8601String();
    final query = database.select(database.habitPausePeriods)
      ..where(
        (row) =>
            row.startDate.isSmallerOrEqualValue(value) &
            (row.endDate.isNull() | row.endDate.isBiggerOrEqualValue(value)),
      );
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => domain.HabitPausePeriod(
              id: row.id,
              habitId: row.habitId,
              startDate: domain.LocalDate.parse(row.startDate),
              endDate: row.endDate == null
                  ? null
                  : domain.LocalDate.parse(row.endDate!),
              createdAt: row.createdAt.toUtc(),
            ),
          )
          .toList(),
    );
  }

  @override
  Stream<List<domain.HabitEntry>> watchAllEntries() {
    final query = database.select(database.habitEntries)
      ..orderBy([(row) => OrderingTerm.desc(row.scheduledDate)]);
    return query.watch().map((rows) => rows.map(_mapEntry).toList());
  }

  @override
  Stream<List<domain.HabitEntry>> watchEntriesForHabit(String habitId) {
    final query = database.select(database.habitEntries)
      ..where((row) => row.habitId.equals(habitId))
      ..orderBy([(row) => OrderingTerm.desc(row.scheduledDate)]);
    return query.watch().map((rows) => rows.map(_mapEntry).toList());
  }

  @override
  Future<List<domain.HabitEntry>> loadEntriesPage({
    required String habitId,
    required int offset,
    required int limit,
  }) async {
    if (offset < 0 || limit < 1) throw ArgumentError('Invalid page bounds');
    final query = database.select(database.habitEntries)
      ..where((row) => row.habitId.equals(habitId))
      ..orderBy([(row) => OrderingTerm.desc(row.scheduledDate)])
      ..limit(limit, offset: offset);
    return (await query.get()).map(_mapEntry).toList(growable: false);
  }

  @override
  Stream<List<domain.HabitPausePeriod>> watchAllPausePeriods() {
    return database
        .select(database.habitPausePeriods)
        .watch()
        .map(
          (rows) => rows
              .map(
                (row) => domain.HabitPausePeriod(
                  id: row.id,
                  habitId: row.habitId,
                  startDate: domain.LocalDate.parse(row.startDate),
                  endDate: row.endDate == null
                      ? null
                      : domain.LocalDate.parse(row.endDate!),
                  createdAt: row.createdAt.toUtc(),
                ),
              )
              .toList(),
        );
  }

  @override
  Future<domain.HabitAggregate?> findById(String habitId) async {
    final row = await (database.select(
      database.habits,
    )..where((habit) => habit.id.equals(habitId))).getSingleOrNull();
    if (row == null) return null;
    final habit = _mapHabit(row);
    final schedule = await _loadSchedule(habit);
    if (schedule == null) return null;
    return domain.HabitAggregate(habit: habit, schedule: schedule);
  }

  @override
  Future<domain.HabitEntry?> findEntry(
    String habitId,
    domain.LocalDate logicalDate,
  ) async {
    final row =
        await (database.select(database.habitEntries)..where(
              (entry) =>
                  entry.habitId.equals(habitId) &
                  entry.scheduledDate.equals(logicalDate.toIso8601String()),
            ))
            .getSingleOrNull();
    return row == null ? null : _mapEntry(row);
  }

  @override
  Future<void> saveEntry(domain.HabitEntry entry) {
    return database.transaction(() async {
      final habit = await (database.select(
        database.habits,
      )..where((row) => row.id.equals(entry.habitId))).getSingleOrNull();
      if (habit == null) throw StateError('Habit not found');
      final existing =
          await (database.select(database.habitEntries)..where(
                (row) =>
                    row.habitId.equals(entry.habitId) &
                    row.scheduledDate.equals(
                      entry.logicalDate.toIso8601String(),
                    ),
              ))
              .getSingleOrNull();
      final id = existing?.id ?? entry.id;
      await database
          .into(database.habitEntries)
          .insertOnConflictUpdate(
            db.HabitEntriesCompanion.insert(
              id: id,
              habitId: entry.habitId,
              scheduledDate: entry.logicalDate.toIso8601String(),
              status: entry.status.name,
              numericValue: Value(entry.numericValue?.toString()),
              durationSeconds: Value(entry.durationSeconds),
              note: Value(entry.note),
              completedAt: Value(entry.completedAt),
              createdAt: Value(existing?.createdAt ?? entry.createdAt),
              updatedAt: Value(entry.updatedAt),
            ),
          );
      if (entry.status == domain.HabitEntryStatus.completed) {
        await _awardCompletion(habit, entry.logicalDate, entry.updatedAt);
      }
      await _queueEntryRefresh(
        entry.habitId,
        entry.logicalDate,
        entry.updatedAt,
      );
    });
  }

  @override
  Future<void> deleteEntry(
    String habitId,
    domain.LocalDate logicalDate,
    DateTime changedAt,
  ) {
    return database.transaction(() async {
      final existing =
          await (database.select(database.habitEntries)..where(
                (row) =>
                    row.habitId.equals(habitId) &
                    row.scheduledDate.equals(logicalDate.toIso8601String()),
              ))
              .getSingleOrNull();
      final habit = await (database.select(
        database.habits,
      )..where((row) => row.id.equals(habitId))).getSingleOrNull();
      await (database.delete(database.habitEntries)..where(
            (row) =>
                row.habitId.equals(habitId) &
                row.scheduledDate.equals(logicalDate.toIso8601String()),
          ))
          .go();
      if (existing?.status == domain.HabitEntryStatus.completed.name &&
          habit != null) {
        await _gamification.revokeHabitCompletion(
          habitId: habitId,
          logicalDate: logicalDate,
        );
        await _quests.revokeHabitCompletion(logicalDate: logicalDate);
      }
      await _queueEntryRefresh(habitId, logicalDate, changedAt);
    });
  }

  @override
  Future<void> pauseHabit(domain.HabitPausePeriod pause, DateTime updatedAt) {
    return database.transaction(() async {
      final open =
          await (database.select(database.habitPausePeriods)..where(
                (row) =>
                    row.habitId.equals(pause.habitId) & row.endDate.isNull(),
              ))
              .getSingleOrNull();
      if (open != null) throw StateError('Habit is already paused');
      await database
          .into(database.habitPausePeriods)
          .insert(
            db.HabitPausePeriodsCompanion.insert(
              id: pause.id,
              habitId: pause.habitId,
              startDate: pause.startDate.toIso8601String(),
              createdAt: Value(pause.createdAt),
            ),
          );
      await (database.update(
        database.habits,
      )..where((row) => row.id.equals(pause.habitId))).write(
        db.HabitsCompanion(
          status: Value(domain.HabitStatus.paused.name),
          updatedAt: Value(updatedAt),
        ),
      );
    });
  }

  @override
  Future<void> resumeHabit(
    String habitId,
    domain.LocalDate resumeDate,
    DateTime updatedAt,
  ) {
    return database.transaction(() async {
      final open =
          await (database.select(database.habitPausePeriods)..where(
                (row) => row.habitId.equals(habitId) & row.endDate.isNull(),
              ))
              .getSingleOrNull();
      if (open == null) throw StateError('Habit is not paused');
      final start = domain.LocalDate.parse(open.startDate);
      if (resumeDate.isBefore(start)) {
        throw StateError('Resume date precedes pause');
      }
      if (resumeDate == start) {
        await (database.delete(
          database.habitPausePeriods,
        )..where((row) => row.id.equals(open.id))).go();
      } else {
        await (database.update(
          database.habitPausePeriods,
        )..where((row) => row.id.equals(open.id))).write(
          db.HabitPausePeriodsCompanion(
            endDate: Value(resumeDate.addDays(-1).toIso8601String()),
          ),
        );
      }
      await (database.update(
        database.habits,
      )..where((row) => row.id.equals(habitId))).write(
        db.HabitsCompanion(
          status: Value(domain.HabitStatus.active.name),
          updatedAt: Value(updatedAt),
        ),
      );
    });
  }

  @override
  Future<void> setHabitStatus(
    String habitId,
    domain.HabitStatus status,
    DateTime updatedAt,
  ) {
    final archivedAt = status == domain.HabitStatus.archived ? updatedAt : null;
    final deletedAt = status == domain.HabitStatus.deleted ? updatedAt : null;
    return (database.update(
      database.habits,
    )..where((row) => row.id.equals(habitId))).write(
      db.HabitsCompanion(
        status: Value(status.name),
        archivedAt: Value(archivedAt),
        deletedAt: Value(deletedAt),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<void> _queueEntryRefresh(
    String habitId,
    domain.LocalDate date,
    DateTime createdAt,
  ) {
    return database
        .into(database.widgetSyncJobs)
        .insert(
          db.WidgetSyncJobsCompanion.insert(
            reason: 'habitEntryChanged',
            payload: Value('$habitId|${date.toIso8601String()}'),
            createdAt: Value(createdAt),
          ),
        );
  }

  @override
  Future<void> save(domain.HabitAggregate aggregate) {
    final habit = aggregate.habit;
    final schedule = aggregate.schedule;
    if (habit.id != schedule.habitId) {
      throw ArgumentError('Habit and schedule ids do not match');
    }
    return database.transaction(() async {
      await database
          .into(database.habits)
          .insertOnConflictUpdate(
            db.HabitsCompanion.insert(
              id: habit.id,
              name: habit.name,
              description: Value(habit.description),
              type: habit.type.name,
              categoryId: Value(habit.categoryId),
              iconCode: habit.iconCode,
              colorValue: habit.colorValue,
              difficulty: habit.difficulty.name,
              targetValue: Value(habit.targetValue?.toString()),
              unit: Value(habit.unit),
              startDate: habit.startDate.toIso8601String(),
              endDate: Value(habit.endDate?.toIso8601String()),
              status: habit.status.name,
              shareName: Value(habit.shareName),
              createdAt: Value(habit.createdAt),
              updatedAt: Value(habit.updatedAt),
              archivedAt: Value(habit.archivedAt),
              deletedAt: Value(habit.deletedAt),
            ),
          );
      await database
          .into(database.habitSchedules)
          .insertOnConflictUpdate(
            db.HabitSchedulesCompanion.insert(
              id: schedule.id,
              habitId: schedule.habitId,
              scheduleType: schedule.type.name,
              intervalValue: Value(schedule.intervalDays),
              timesPerPeriod: Value(schedule.timesPerPeriod),
              periodType: Value(schedule.period?.name),
              preferredMinuteOfDay: Value(schedule.preferredMinuteOfDay),
              timezoneId: schedule.timezoneId,
              updatedAt: Value(habit.updatedAt),
            ),
          );
      await (database.delete(
        database.scheduleWeekdays,
      )..where((row) => row.scheduleId.equals(schedule.id))).go();
      await (database.delete(
        database.scheduleDates,
      )..where((row) => row.scheduleId.equals(schedule.id))).go();
      for (final weekday in schedule.weekdays) {
        await database
            .into(database.scheduleWeekdays)
            .insert(
              db.ScheduleWeekdaysCompanion.insert(
                scheduleId: schedule.id,
                weekday: weekday,
              ),
            );
      }
      for (final date in schedule.dates) {
        await database
            .into(database.scheduleDates)
            .insert(
              db.ScheduleDatesCompanion.insert(
                scheduleId: schedule.id,
                scheduledDate: date.toIso8601String(),
              ),
            );
      }
    });
  }

  @override
  Future<domain.HabitEntry> completeBinary({
    required String habitId,
    required String entryId,
    required domain.LocalDate logicalDate,
    required DateTime completedAt,
  }) {
    return _completeBooleanHabit(
      habitId: habitId,
      entryId: entryId,
      logicalDate: logicalDate,
      completedAt: completedAt,
      expectedType: domain.HabitType.binary,
    );
  }

  @override
  Future<domain.HabitEntry> confirmAvoidanceSuccess({
    required String habitId,
    required String entryId,
    required domain.LocalDate logicalDate,
    required DateTime confirmedAt,
  }) {
    return _completeBooleanHabit(
      habitId: habitId,
      entryId: entryId,
      logicalDate: logicalDate,
      completedAt: confirmedAt,
      expectedType: domain.HabitType.avoidance,
    );
  }

  Future<domain.HabitEntry> _completeBooleanHabit({
    required String habitId,
    required String entryId,
    required domain.LocalDate logicalDate,
    required DateTime completedAt,
    required domain.HabitType expectedType,
  }) {
    if (!completedAt.isUtc) {
      throw ArgumentError.value(completedAt, 'completedAt', 'Must use UTC');
    }
    return database.transaction(() async {
      final habit = await (database.select(
        database.habits,
      )..where((row) => row.id.equals(habitId))).getSingleOrNull();
      if (habit == null) {
        throw StateError('Habit not found');
      }
      if (habit.type != expectedType.name) {
        throw StateError('Habit type does not support this completion');
      }
      final date = logicalDate.toIso8601String();
      final existing =
          await (database.select(database.habitEntries)..where(
                (row) =>
                    row.habitId.equals(habitId) &
                    row.scheduledDate.equals(date),
              ))
              .getSingleOrNull();
      if (existing?.status == domain.HabitEntryStatus.completed.name) {
        await _awardCompletion(habit, logicalDate, completedAt);
        return _mapEntry(existing!);
      }
      if (existing == null) {
        await database
            .into(database.habitEntries)
            .insert(
              db.HabitEntriesCompanion.insert(
                id: entryId,
                habitId: habitId,
                scheduledDate: date,
                status: domain.HabitEntryStatus.completed.name,
                completedAt: Value(completedAt),
                createdAt: Value(completedAt),
                updatedAt: Value(completedAt),
              ),
            );
      } else {
        await (database.update(
          database.habitEntries,
        )..where((row) => row.id.equals(existing.id))).write(
          db.HabitEntriesCompanion(
            status: Value(domain.HabitEntryStatus.completed.name),
            numericValue: const Value(null),
            durationSeconds: const Value(null),
            completedAt: Value(completedAt),
            updatedAt: Value(completedAt),
          ),
        );
      }
      await _awardCompletion(habit, logicalDate, completedAt);
      await database
          .into(database.widgetSyncJobs)
          .insert(
            db.WidgetSyncJobsCompanion.insert(
              reason: 'habitCompletion',
              payload: Value('$habitId|$date'),
              createdAt: Value(completedAt),
            ),
          );
      final saved =
          await (database.select(database.habitEntries)..where(
                (row) =>
                    row.habitId.equals(habitId) &
                    row.scheduledDate.equals(date),
              ))
              .getSingle();
      return _mapEntry(saved);
    });
  }

  @override
  Future<domain.HabitEntry> recordNumeric({
    required String habitId,
    required String entryId,
    required domain.LocalDate logicalDate,
    required double value,
    required DateTime recordedAt,
  }) {
    if (!recordedAt.isUtc) {
      throw ArgumentError.value(recordedAt, 'recordedAt', 'Must use UTC');
    }
    if (!value.isFinite || value < 0) {
      throw ArgumentError.value(
        value,
        'value',
        'Must be finite and non-negative',
      );
    }
    return database.transaction(() async {
      final habit = await (database.select(
        database.habits,
      )..where((row) => row.id.equals(habitId))).getSingleOrNull();
      if (habit == null) throw StateError('Habit not found');
      if (habit.type != domain.HabitType.numeric.name) {
        throw StateError('Habit is not numeric');
      }
      final target = double.parse(habit.targetValue!);
      final status = value >= target
          ? domain.HabitEntryStatus.completed
          : domain.HabitEntryStatus.partial;
      final date = logicalDate.toIso8601String();
      final existing =
          await (database.select(database.habitEntries)..where(
                (row) =>
                    row.habitId.equals(habitId) &
                    row.scheduledDate.equals(date),
              ))
              .getSingleOrNull();
      if (existing != null &&
          existing.numericValue == value.toString() &&
          existing.status == status.name) {
        if (status == domain.HabitEntryStatus.completed) {
          await _awardCompletion(habit, logicalDate, recordedAt);
        }
        return _mapEntry(existing);
      }
      if (existing == null) {
        await database
            .into(database.habitEntries)
            .insert(
              db.HabitEntriesCompanion.insert(
                id: entryId,
                habitId: habitId,
                scheduledDate: date,
                status: status.name,
                numericValue: Value(value.toString()),
                completedAt: Value(
                  status == domain.HabitEntryStatus.completed
                      ? recordedAt
                      : null,
                ),
                createdAt: Value(recordedAt),
                updatedAt: Value(recordedAt),
              ),
            );
      } else {
        await (database.update(
          database.habitEntries,
        )..where((row) => row.id.equals(existing.id))).write(
          db.HabitEntriesCompanion(
            status: Value(status.name),
            numericValue: Value(value.toString()),
            durationSeconds: const Value(null),
            completedAt: Value(
              status == domain.HabitEntryStatus.completed ? recordedAt : null,
            ),
            updatedAt: Value(recordedAt),
          ),
        );
      }
      if (status == domain.HabitEntryStatus.completed) {
        await _awardCompletion(habit, logicalDate, recordedAt);
      }
      await database
          .into(database.widgetSyncJobs)
          .insert(
            db.WidgetSyncJobsCompanion.insert(
              reason: 'habitProgress',
              payload: Value('$habitId|$date'),
              createdAt: Value(recordedAt),
            ),
          );
      final saved =
          await (database.select(database.habitEntries)..where(
                (row) =>
                    row.habitId.equals(habitId) &
                    row.scheduledDate.equals(date),
              ))
              .getSingle();
      return _mapEntry(saved);
    });
  }

  domain.Habit _mapHabit(db.Habit row) {
    return domain.Habit(
      id: row.id,
      name: row.name,
      description: row.description,
      type: _enumByName(domain.HabitType.values, row.type),
      categoryId: row.categoryId,
      iconCode: row.iconCode,
      colorValue: row.colorValue,
      difficulty: _enumByName(domain.HabitDifficulty.values, row.difficulty),
      targetValue: row.targetValue == null
          ? null
          : double.parse(row.targetValue!),
      unit: row.unit,
      startDate: domain.LocalDate.parse(row.startDate),
      endDate: row.endDate == null
          ? null
          : domain.LocalDate.parse(row.endDate!),
      status: _enumByName(domain.HabitStatus.values, row.status),
      shareName: row.shareName,
      createdAt: row.createdAt.toUtc(),
      updatedAt: row.updatedAt.toUtc(),
      archivedAt: row.archivedAt?.toUtc(),
      deletedAt: row.deletedAt?.toUtc(),
    );
  }

  Future<domain.HabitSchedule?> _loadSchedule(domain.Habit habit) async {
    final row =
        await (database.select(database.habitSchedules)
              ..where((schedule) => schedule.habitId.equals(habit.id)))
            .getSingleOrNull();
    if (row == null) return null;
    final weekdays =
        (await (database.select(
              database.scheduleWeekdays,
            )..where((day) => day.scheduleId.equals(row.id))).get())
            .map((value) => value.weekday)
            .toSet();
    final dates =
        (await (database.select(
              database.scheduleDates,
            )..where((date) => date.scheduleId.equals(row.id))).get())
            .map((value) => domain.LocalDate.parse(value.scheduledDate))
            .toSet();

    return switch (_enumByName(
      domain.HabitScheduleType.values,
      row.scheduleType,
    )) {
      domain.HabitScheduleType.daily => domain.HabitSchedule.daily(
        id: row.id,
        habitId: row.habitId,
        timezoneId: row.timezoneId,
        preferredMinuteOfDay: row.preferredMinuteOfDay,
      ),
      domain.HabitScheduleType.selectedDays =>
        domain.HabitSchedule.selectedDays(
          id: row.id,
          habitId: row.habitId,
          timezoneId: row.timezoneId,
          weekdays: weekdays,
          preferredMinuteOfDay: row.preferredMinuteOfDay,
        ),
      domain.HabitScheduleType.weekdays => domain.HabitSchedule.weekdays(
        id: row.id,
        habitId: row.habitId,
        timezoneId: row.timezoneId,
      ),
      domain.HabitScheduleType.weekends => domain.HabitSchedule.weekends(
        id: row.id,
        habitId: row.habitId,
        timezoneId: row.timezoneId,
      ),
      domain.HabitScheduleType.interval => domain.HabitSchedule.interval(
        id: row.id,
        habitId: row.habitId,
        timezoneId: row.timezoneId,
        intervalDays: row.intervalValue!,
        anchorDate: habit.startDate,
      ),
      domain.HabitScheduleType.specificDates =>
        domain.HabitSchedule.specificDates(
          id: row.id,
          habitId: row.habitId,
          timezoneId: row.timezoneId,
          dates: dates,
        ),
      domain.HabitScheduleType.periodQuota => domain.HabitSchedule.periodQuota(
        id: row.id,
        habitId: row.habitId,
        timezoneId: row.timezoneId,
        timesPerPeriod: row.timesPerPeriod!,
        period: _enumByName(domain.SchedulePeriod.values, row.periodType!),
      ),
    };
  }

  domain.HabitEntry _mapEntry(db.HabitEntry row) {
    return domain.HabitEntry(
      id: row.id,
      habitId: row.habitId,
      logicalDate: domain.LocalDate.parse(row.scheduledDate),
      status: _enumByName(domain.HabitEntryStatus.values, row.status),
      numericValue: row.numericValue == null
          ? null
          : double.parse(row.numericValue!),
      durationSeconds: row.durationSeconds,
      note: row.note,
      completedAt: row.completedAt?.toUtc(),
      createdAt: row.createdAt.toUtc(),
      updatedAt: row.updatedAt.toUtc(),
    );
  }

  Future<void> _awardCompletion(
    db.Habit habit,
    domain.LocalDate logicalDate,
    DateTime earnedAt,
  ) async {
    final difficulty = _enumByName(
      domain.HabitDifficulty.values,
      habit.difficulty,
    );
    final awarded = await _gamification.awardHabitCompletion(
      habitId: habit.id,
      difficulty: difficulty,
      logicalDate: logicalDate,
      earnedAt: earnedAt,
    );
    if (awarded > 0) {
      await _quests.recordHabitCompletion(
        habitId: habit.id,
        difficulty: difficulty,
        logicalDate: logicalDate,
        completedAt: earnedAt,
      );
      final metrics = await _achievementMetrics.calculate(
        habits: this,
        gamification: _gamification,
        habitId: habit.id,
        logicalDate: logicalDate,
        weekStart: weekStart,
      );
      await _achievements.recordProgress(
        metrics: metrics,
        recordedAt: earnedAt,
      );
    }
  }
}

T _enumByName<T extends Enum>(List<T> values, String name) {
  return values.firstWhere(
    (value) => value.name == name,
    orElse: () => throw FormatException('Unknown ${T.toString()} value', name),
  );
}

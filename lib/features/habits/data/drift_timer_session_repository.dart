import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart' as db;
import '../../gamification/data/drift_gamification_service.dart';
import '../../gamification/domain/gamification_service.dart';
import '../../quests/data/drift_quest_service.dart';
import '../../quests/domain/daily_quest.dart';
import '../domain/habit_models.dart';

final class DriftTimerSessionRepository implements TimerSessionRepository {
  DriftTimerSessionRepository(
    this.database, {
    GamificationService? gamification,
    QuestService? quests,
  }) : _gamification = gamification ?? DriftGamificationService(database),
       _quests = quests ?? DriftQuestService(database);

  final db.AppDatabase database;
  final GamificationService _gamification;
  final QuestService _quests;

  Expression<bool> _isActive(db.$TimerSessionsTable row, String habitId) {
    return row.habitId.equals(habitId) &
        row.status.isIn([
          TimerSessionStatus.running.name,
          TimerSessionStatus.paused.name,
        ]);
  }

  @override
  Stream<HabitTimerSession?> watchActive(String habitId) {
    final query = database.select(database.timerSessions)
      ..where((row) => _isActive(row, habitId))
      ..limit(1);
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _mapSession(row),
    );
  }

  @override
  Future<HabitTimerSession?> findActive(String habitId) async {
    final row =
        await (database.select(database.timerSessions)
              ..where((row) => _isActive(row, habitId))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _mapSession(row);
  }

  @override
  Future<void> save(HabitTimerSession session) {
    return database.transaction(() async {
      final active = await findActive(session.habitId);
      if (active != null && active.id != session.id) {
        throw StateError('A timer is already active for this habit');
      }
      await database
          .into(database.timerSessions)
          .insertOnConflictUpdate(
            db.TimerSessionsCompanion.insert(
              id: session.id,
              habitId: session.habitId,
              entryId: Value(session.entryId),
              startedAt: session.startedAt,
              pausedAt: Value(session.pausedAt),
              accumulatedSeconds: Value(session.accumulatedSeconds),
              status: session.status.name,
            ),
          );
    });
  }

  @override
  Future<HabitEntry> finish({
    required HabitTimerSession session,
    required String entryId,
    required LocalDate logicalDate,
    required int targetSeconds,
    required DateTime finishedAt,
  }) {
    return database.transaction(() async {
      final habit = await (database.select(
        database.habits,
      )..where((row) => row.id.equals(session.habitId))).getSingleOrNull();
      if (habit == null) throw StateError('Habit not found');
      final duration = session.accumulatedSeconds;
      final status = duration >= targetSeconds
          ? HabitEntryStatus.completed
          : HabitEntryStatus.partial;
      final date = logicalDate.toIso8601String();
      final existing =
          await (database.select(database.habitEntries)..where(
                (row) =>
                    row.habitId.equals(session.habitId) &
                    row.scheduledDate.equals(date),
              ))
              .getSingleOrNull();
      final savedEntryId = existing?.id ?? entryId;
      await database
          .into(database.habitEntries)
          .insertOnConflictUpdate(
            db.HabitEntriesCompanion.insert(
              id: savedEntryId,
              habitId: session.habitId,
              scheduledDate: date,
              status: status.name,
              durationSeconds: Value(duration),
              completedAt: Value(
                status == HabitEntryStatus.completed ? finishedAt : null,
              ),
              createdAt: Value(existing?.createdAt ?? finishedAt),
              updatedAt: Value(finishedAt),
            ),
          );
      await (database.update(
        database.timerSessions,
      )..where((row) => row.id.equals(session.id))).write(
        db.TimerSessionsCompanion(
          entryId: Value(savedEntryId),
          accumulatedSeconds: Value(duration),
          pausedAt: const Value(null),
          status: Value(TimerSessionStatus.completed.name),
        ),
      );
      if (status == HabitEntryStatus.completed) {
        final difficulty = HabitDifficulty.values.byName(habit.difficulty);
        final awarded = await _gamification.awardHabitCompletion(
          habitId: habit.id,
          difficulty: difficulty,
          logicalDate: logicalDate,
          earnedAt: finishedAt,
        );
        if (awarded > 0) {
          await _quests.recordHabitCompletion(
            habitId: habit.id,
            difficulty: difficulty,
            logicalDate: logicalDate,
            completedAt: finishedAt,
          );
        }
      }
      await database
          .into(database.widgetSyncJobs)
          .insert(
            db.WidgetSyncJobsCompanion.insert(
              reason: 'habitProgress',
              payload: Value('${session.habitId}|$date'),
              createdAt: Value(finishedAt),
            ),
          );
      return HabitEntry(
        id: savedEntryId,
        habitId: session.habitId,
        logicalDate: logicalDate,
        status: status,
        durationSeconds: duration,
        completedAt: status == HabitEntryStatus.completed ? finishedAt : null,
        createdAt: existing?.createdAt.toUtc() ?? finishedAt,
        updatedAt: finishedAt,
      );
    });
  }

  HabitTimerSession _mapSession(db.TimerSession row) {
    return HabitTimerSession(
      id: row.id,
      habitId: row.habitId,
      entryId: row.entryId,
      startedAt: row.startedAt.toUtc(),
      pausedAt: row.pausedAt?.toUtc(),
      accumulatedSeconds: row.accumulatedSeconds,
      status: TimerSessionStatus.values.byName(row.status),
    );
  }
}

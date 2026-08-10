import 'package:drift/native.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';
import 'package:habitquest/features/habits/data/drift_timer_session_repository.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';

void main() {
  late AppDatabase database;
  late DriftTimerSessionRepository repository;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftTimerSessionRepository(database);
    await database
        .into(database.habits)
        .insert(
          HabitsCompanion.insert(
            id: 'habit-1',
            name: 'Focus',
            type: HabitType.timed.name,
            iconCode: 'timer',
            colorValue: 1,
            difficulty: HabitDifficulty.easy.name,
            targetValue: const Value('60'),
            unit: const Value('seconds'),
            startDate: '2026-08-05',
            status: HabitStatus.active.name,
          ),
        );
    await database
        .into(database.habitSchedules)
        .insert(
          HabitSchedulesCompanion.insert(
            id: 'schedule-1',
            habitId: 'habit-1',
            scheduleType: HabitScheduleType.daily.name,
            timezoneId: 'Africa/Kinshasa',
          ),
        );
    await database
        .into(database.achievements)
        .insert(
          AchievementsCompanion.insert(
            id: 'achievement.first_step',
            category: 'completion',
            rarity: 'common',
            titleKey: 'achievementFirstStepTitle',
            descriptionKey: 'achievementFirstStepDescription',
            targetValue: const Value(1),
          ),
        );
  });

  tearDown(() => database.close());

  test('active session survives repository reconstruction', () async {
    await repository.save(_running());

    final recovered = await DriftTimerSessionRepository(
      database,
    ).findActive('habit-1');
    expect(recovered?.status, TimerSessionStatus.running);
    expect(recovered?.elapsedSecondsAt(DateTime.utc(2026, 8, 5, 8, 1)), 60);
  });

  test('finish writes entry, session, and widget job atomically', () async {
    final session = HabitTimerSession(
      id: 'timer-1',
      habitId: 'habit-1',
      startedAt: DateTime.utc(2026, 8, 5, 8),
      accumulatedSeconds: 60,
      status: TimerSessionStatus.completed,
    );
    await repository.save(_running());

    final entry = await repository.finish(
      session: session,
      entryId: 'entry-1',
      logicalDate: LocalDate(2026, 8, 5),
      targetSeconds: 60,
      finishedAt: DateTime.utc(2026, 8, 5, 8, 1),
    );

    expect(entry.status, HabitEntryStatus.completed);
    expect(entry.durationSeconds, 60);
    expect(await repository.findActive('habit-1'), isNull);
    expect(await database.select(database.widgetSyncJobs).get(), hasLength(1));
    final rewards = await (database.select(
      database.experienceTransactions,
    )..where((row) => row.sourceType.equals('habitCompletion'))).get();
    expect(rewards.single.amount, 10);
    expect(
      (await database.select(database.userAchievements).getSingle()).unlockedAt,
      isNotNull,
    );
  });
}

HabitTimerSession _running() => HabitTimerSession(
  id: 'timer-1',
  habitId: 'habit-1',
  startedAt: DateTime.utc(2026, 8, 5, 8),
  accumulatedSeconds: 0,
  status: TimerSessionStatus.running,
);

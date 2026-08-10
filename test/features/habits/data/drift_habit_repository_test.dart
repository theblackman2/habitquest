import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';
import 'package:habitquest/features/achievements/domain/achievement.dart';
import 'package:habitquest/features/habits/data/drift_habit_repository.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart' as domain;
import 'package:habitquest/features/quests/domain/daily_quest.dart';
import 'package:habitquest/features/gamification/domain/gamification_service.dart';
import 'package:habitquest/features/gamification/domain/level_progress.dart';

void main() {
  late AppDatabase database;
  late DriftHabitRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftHabitRepository(database);
  });

  tearDown(() => database.close());

  test(
    'creates and edits a binary habit with its schedule atomically',
    () async {
      final original = _aggregate();
      await repository.save(original);

      final created = await repository.findById(original.habit.id);
      expect(created?.habit.name, 'Read');
      expect(created?.schedule.type, domain.HabitScheduleType.daily);

      final updated = domain.HabitAggregate(
        habit: original.habit.copyWith(
          name: 'Read a chapter',
          updatedAt: DateTime.utc(2026, 8, 6),
        ),
        schedule: domain.HabitSchedule.selectedDays(
          id: original.schedule.id,
          habitId: original.habit.id,
          timezoneId: 'Africa/Kinshasa',
          weekdays: {DateTime.monday, DateTime.friday},
        ),
      );
      await repository.save(updated);

      final edited = await repository.findById(original.habit.id);
      expect(edited?.habit.name, 'Read a chapter');
      expect(edited?.schedule.weekdays, {DateTime.monday, DateTime.friday});
      expect(await database.select(database.habits).get(), hasLength(1));
      expect(
        await database.select(database.habitSchedules).get(),
        hasLength(1),
      );
    },
  );

  test('binary completion is idempotent for a logical date', () async {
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
    await repository.save(_aggregate());
    final date = domain.LocalDate(2026, 8, 5);

    final first = await repository.completeBinary(
      habitId: 'habit-1',
      entryId: 'entry-1',
      logicalDate: date,
      completedAt: DateTime.utc(2026, 8, 5, 8),
    );
    final second = await repository.completeBinary(
      habitId: 'habit-1',
      entryId: 'entry-2',
      logicalDate: date,
      completedAt: DateTime.utc(2026, 8, 5, 9),
    );

    expect(first.id, 'entry-1');
    expect(second.id, 'entry-1');
    expect(second.completedAt, DateTime.utc(2026, 8, 5, 8));
    expect(await database.select(database.habitEntries).get(), hasLength(1));
    expect(await database.select(database.widgetSyncJobs).get(), hasLength(1));
    final rewards = await (database.select(
      database.experienceTransactions,
    )..where((row) => row.sourceType.equals('habitCompletion'))).get();
    expect(rewards.single.amount, 10);
    final quests = await database.select(database.questInstances).get();
    expect(quests.single.currentValue, 1);
    expect(quests.single.status, DailyQuestStatus.completed.name);
    final questRewards = await (database.select(
      database.experienceTransactions,
    )..where((row) => row.sourceType.equals('dailyQuest'))).get();
    expect(questRewards, hasLength(1));
    final achievement = await database
        .select(database.userAchievements)
        .getSingle();
    expect(achievement.currentProgress, 1);
    expect(achievement.unlockedAt?.toUtc(), DateTime.utc(2026, 8, 5, 8));
  });

  test('completion tracks a schedule-aware streak achievement', () async {
    await database
        .into(database.achievements)
        .insert(
          AchievementsCompanion.insert(
            id: 'achievement.three_day_streak',
            category: 'consistency',
            rarity: 'common',
            titleKey: 'achievementThreeDayTitle',
            descriptionKey: 'achievementThreeDayDescription',
            targetValue: const Value(3),
          ),
        );
    await repository.save(_aggregate());

    for (var day = 5; day <= 7; day++) {
      await repository.completeBinary(
        habitId: 'habit-1',
        entryId: 'entry-$day',
        logicalDate: domain.LocalDate(2026, 8, day),
        completedAt: DateTime.utc(2026, 8, day, 8),
      );
    }

    final progress = await database
        .select(database.userAchievements)
        .getSingle();
    expect(progress.currentProgress, 3);
    expect(progress.unlockedAt?.toUtc(), DateTime.utc(2026, 8, 7, 8));
  });

  test('numeric progress moves from partial to completed', () async {
    final base = _aggregate();
    await repository.save(
      domain.HabitAggregate(
        habit: domain.Habit(
          id: base.habit.id,
          name: 'Drink water',
          type: domain.HabitType.numeric,
          iconCode: 'numbers',
          colorValue: 1,
          difficulty: domain.HabitDifficulty.easy,
          targetValue: 8,
          unit: 'glasses',
          startDate: base.habit.startDate,
          status: domain.HabitStatus.active,
          createdAt: base.habit.createdAt,
          updatedAt: base.habit.updatedAt,
        ),
        schedule: base.schedule,
      ),
    );
    final date = domain.LocalDate(2026, 8, 5);

    final partial = await repository.recordNumeric(
      habitId: 'habit-1',
      entryId: 'entry-1',
      logicalDate: date,
      value: 3,
      recordedAt: DateTime.utc(2026, 8, 5, 8),
    );
    final completed = await repository.recordNumeric(
      habitId: 'habit-1',
      entryId: 'entry-2',
      logicalDate: date,
      value: 8,
      recordedAt: DateTime.utc(2026, 8, 5, 9),
    );

    expect(partial.status, domain.HabitEntryStatus.partial);
    expect(completed.status, domain.HabitEntryStatus.completed);
    expect(completed.numericValue, 8);
    expect(await database.select(database.habitEntries).get(), hasLength(1));
    expect(await database.select(database.widgetSyncJobs).get(), hasLength(2));
    expect(
      await (database.select(
        database.experienceTransactions,
      )..where((row) => row.sourceType.equals('habitCompletion'))).get(),
      hasLength(1),
    );
  });

  test('avoidance success is explicit and idempotent', () async {
    final base = _aggregate();
    await repository.save(
      domain.HabitAggregate(
        habit: domain.Habit(
          id: base.habit.id,
          name: 'No soda',
          type: domain.HabitType.avoidance,
          iconCode: 'shield',
          colorValue: 1,
          difficulty: domain.HabitDifficulty.medium,
          startDate: base.habit.startDate,
          status: domain.HabitStatus.active,
          createdAt: base.habit.createdAt,
          updatedAt: base.habit.updatedAt,
        ),
        schedule: base.schedule,
      ),
    );
    final date = domain.LocalDate(2026, 8, 5);
    final first = await repository.confirmAvoidanceSuccess(
      habitId: 'habit-1',
      entryId: 'entry-1',
      logicalDate: date,
      confirmedAt: DateTime.utc(2026, 8, 5, 23),
    );
    final second = await repository.confirmAvoidanceSuccess(
      habitId: 'habit-1',
      entryId: 'entry-2',
      logicalDate: date,
      confirmedAt: DateTime.utc(2026, 8, 5, 23, 30),
    );

    expect(first.status, domain.HabitEntryStatus.completed);
    expect(second.id, first.id);
    expect(await database.select(database.habitEntries).get(), hasLength(1));
    expect(await database.select(database.widgetSyncJobs).get(), hasLength(1));
    final rewards = await (database.select(
      database.experienceTransactions,
    )..where((row) => row.sourceType.equals('habitCompletion'))).get();
    expect(rewards.single.amount, 20);
  });

  test('generic entry edits and undo are transactional', () async {
    await repository.save(_aggregate());
    final now = DateTime.utc(2026, 8, 5, 12);
    final entry = domain.HabitEntry(
      id: 'entry-edit',
      habitId: 'habit-1',
      logicalDate: domain.LocalDate(2026, 8, 5),
      status: domain.HabitEntryStatus.skipped,
      note: 'Rest day',
      createdAt: now,
      updatedAt: now,
    );
    await repository.saveEntry(entry);
    expect(
      (await repository.findEntry('habit-1', entry.logicalDate))?.note,
      'Rest day',
    );
    await repository.deleteEntry(
      'habit-1',
      entry.logicalDate,
      now.add(const Duration(minutes: 1)),
    );
    expect(await repository.findEntry('habit-1', entry.logicalDate), isNull);
    expect(await database.select(database.widgetSyncJobs).get(), hasLength(2));
  });

  test('completion undo reverses XP and daily quest progress', () async {
    await repository.save(_aggregate());
    final date = domain.LocalDate(2026, 8, 5);
    await repository.completeBinary(
      habitId: 'habit-1',
      entryId: 'entry-1',
      logicalDate: date,
      completedAt: DateTime.utc(2026, 8, 5, 8),
    );

    await repository.deleteEntry(
      'habit-1',
      date,
      DateTime.utc(2026, 8, 5, 8, 1),
    );

    expect(await database.select(database.habitEntries).get(), isEmpty);
    expect(
      await database.select(database.experienceTransactions).get(),
      isEmpty,
    );
    final quest = await database.select(database.questInstances).getSingle();
    expect(quest.currentValue, 0);
    expect(quest.status, DailyQuestStatus.active.name);
  });

  test(
    'library stream includes archived habits and excludes deleted habits',
    () async {
      await repository.save(_aggregate());
      await repository.setHabitStatus(
        'habit-1',
        domain.HabitStatus.archived,
        DateTime.utc(2026, 8, 6),
      );
      final archived = await repository.watchAll().first;
      expect(archived.single.habit.status, domain.HabitStatus.archived);

      await repository.setHabitStatus(
        'habit-1',
        domain.HabitStatus.deleted,
        DateTime.utc(2026, 8, 7),
      );
      expect(await repository.watchAll().first, isEmpty);
    },
  );

  test(
    'dashboard streams constrain entries and active pauses by date',
    () async {
      await repository.save(_aggregate());
      final now = DateTime.utc(2026, 8, 5, 8);
      await repository.saveEntry(
        domain.HabitEntry(
          id: 'entry-in-range',
          habitId: 'habit-1',
          logicalDate: domain.LocalDate(2026, 8, 5),
          status: domain.HabitEntryStatus.completed,
          completedAt: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await repository.pauseHabit(
        domain.HabitPausePeriod(
          id: 'pause-1',
          habitId: 'habit-1',
          startDate: domain.LocalDate(2026, 8, 4),
          createdAt: now,
        ),
        now,
      );

      final entries = await repository
          .watchEntriesBetween(
            domain.LocalDate(2026, 8, 1),
            domain.LocalDate(2026, 8, 5),
          )
          .first;
      final pauses = await repository
          .watchPausePeriodsFor(domain.LocalDate(2026, 8, 5))
          .first;

      expect(entries.single.id, 'entry-in-range');
      expect(pauses.single.id, 'pause-1');
      expect(
        (await repository.watchAllEntries().first).single.id,
        'entry-in-range',
      );
      expect(
        (await repository.watchAllPausePeriods().first).single.id,
        'pause-1',
      );
      expect(
        await repository
            .watchPausePeriodsFor(domain.LocalDate(2026, 8, 3))
            .first,
        isEmpty,
      );
    },
  );

  test('completion rolls back when its XP award fails', () async {
    final failing = DriftHabitRepository(
      database,
      gamification: _FailingGamificationService(),
    );
    await failing.save(_aggregate());

    await expectLater(
      failing.completeBinary(
        habitId: 'habit-1',
        entryId: 'entry-1',
        logicalDate: domain.LocalDate(2026, 8, 5),
        completedAt: DateTime.utc(2026, 8, 5, 9),
      ),
      throwsStateError,
    );

    expect(await database.select(database.habitEntries).get(), isEmpty);
    expect(
      await database.select(database.experienceTransactions).get(),
      isEmpty,
    );
    expect(await database.select(database.widgetSyncJobs).get(), isEmpty);
  });

  test('completion rolls back when daily quest progress fails', () async {
    final failing = DriftHabitRepository(
      database,
      quests: _FailingQuestService(),
    );
    await failing.save(_aggregate());

    await expectLater(
      failing.completeBinary(
        habitId: 'habit-1',
        entryId: 'entry-1',
        logicalDate: domain.LocalDate(2026, 8, 5),
        completedAt: DateTime.utc(2026, 8, 5, 9),
      ),
      throwsStateError,
    );

    expect(await database.select(database.habitEntries).get(), isEmpty);
    expect(
      await database.select(database.experienceTransactions).get(),
      isEmpty,
    );
    expect(await database.select(database.widgetSyncJobs).get(), isEmpty);
  });

  test('completion rolls back when achievement progress fails', () async {
    final failing = DriftHabitRepository(
      database,
      achievements: _FailingAchievementService(),
    );
    await failing.save(_aggregate());

    await expectLater(
      failing.completeBinary(
        habitId: 'habit-1',
        entryId: 'entry-1',
        logicalDate: domain.LocalDate(2026, 8, 5),
        completedAt: DateTime.utc(2026, 8, 5, 9),
      ),
      throwsStateError,
    );

    expect(await database.select(database.habitEntries).get(), isEmpty);
    expect(
      await database.select(database.experienceTransactions).get(),
      isEmpty,
    );
    expect(await database.select(database.questInstances).get(), isEmpty);
    expect(await database.select(database.widgetSyncJobs).get(), isEmpty);
  });
}

final class _FailingGamificationService implements GamificationService {
  @override
  LevelProgress calculateLevel(int totalExperience) =>
      const LevelCalculator().calculate(totalExperience);

  @override
  Future<int> awardHabitCompletion({
    required String habitId,
    required domain.HabitDifficulty difficulty,
    required domain.LocalDate logicalDate,
    required DateTime earnedAt,
  }) => throw StateError('XP write failed');

  @override
  Future<void> revokeHabitCompletion({
    required String habitId,
    required domain.LocalDate logicalDate,
  }) async {}

  @override
  Stream<int> watchTotalExperience() => Stream.value(0);
}

final class _FailingQuestService implements QuestService {
  @override
  Future<void> recordHabitCompletion({
    required String habitId,
    required domain.HabitDifficulty difficulty,
    required domain.LocalDate logicalDate,
    required DateTime completedAt,
  }) => throw StateError('Quest write failed');

  @override
  Future<void> revokeHabitCompletion({
    required domain.LocalDate logicalDate,
  }) async {}

  @override
  Stream<DailyQuest> watchDailyQuest(domain.LocalDate logicalDate) =>
      const Stream.empty();
}

final class _FailingAchievementService implements AchievementService {
  @override
  Future<void> markSeen(String achievementId) async {}

  @override
  Future<List<AchievementProgress>> recordProgress({
    required AchievementMetrics metrics,
    required DateTime recordedAt,
  }) => throw StateError('Achievement write failed');

  @override
  Stream<List<AchievementProgress>> watchProgress() => const Stream.empty();
}

domain.HabitAggregate _aggregate() {
  final instant = DateTime.utc(2026, 8, 5);
  final habit = domain.Habit(
    id: 'habit-1',
    name: 'Read',
    type: domain.HabitType.binary,
    iconCode: 'book',
    colorValue: 0xFF6C5CE7,
    difficulty: domain.HabitDifficulty.easy,
    startDate: domain.LocalDate(2026, 8, 5),
    status: domain.HabitStatus.active,
    createdAt: instant,
    updatedAt: instant,
  );
  return domain.HabitAggregate(
    habit: habit,
    schedule: domain.HabitSchedule.daily(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}

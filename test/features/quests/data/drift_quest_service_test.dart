import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/quests/data/drift_quest_service.dart';
import 'package:habitquest/features/quests/domain/daily_quest.dart';

void main() {
  late AppDatabase database;
  late DriftQuestService service;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    service = DriftQuestService(database);
  });

  tearDown(() => database.close());

  test('seeds one deterministic feasible quest per logical date', () async {
    await _insertHabit(database, id: 'habit-1');
    final date = LocalDate(2026, 8, 10);

    final first = await service.watchDailyQuest(date).first;
    final reconstructed = await DriftQuestService(
      database,
    ).watchDailyQuest(date).first;

    expect(reconstructed.id, first.id);
    expect(first.targetValue, 1);
    expect(await database.select(database.questInstances).get(), hasLength(1));
  });

  test('completion advances a quest and awards its XP once', () async {
    await _insertHabit(database, id: 'habit-1');
    final date = LocalDate(2026, 8, 10);
    final instant = DateTime.utc(2026, 8, 10, 9);
    final seeded = await service.watchDailyQuest(date).first;

    await service.recordHabitCompletion(
      habitId: 'habit-1',
      difficulty: HabitDifficulty.easy,
      logicalDate: date,
      completedAt: instant,
    );
    await service.recordHabitCompletion(
      habitId: 'habit-1',
      difficulty: HabitDifficulty.easy,
      logicalDate: date,
      completedAt: instant,
    );

    final completed = await service.watchDailyQuest(date).first;
    expect(completed.status, DailyQuestStatus.completed);
    expect(completed.currentValue, completed.targetValue);
    final rewards = await (database.select(
      database.experienceTransactions,
    )..where((row) => row.sourceType.equals('dailyQuest'))).get();
    expect(rewards.single.amount, seeded.rewardExperience);

    await service.revokeHabitCompletion(logicalDate: date);
    final reverted = await service.watchDailyQuest(date).first;
    expect(reverted.status, DailyQuestStatus.active);
    expect(reverted.currentValue, 0);
    expect(
      await (database.select(
        database.experienceTransactions,
      )..where((row) => row.sourceType.equals('dailyQuest'))).get(),
      isEmpty,
    );
  });

  test('hard quest ignores easier completions', () async {
    await _insertHabit(
      database,
      id: 'hard-habit',
      difficulty: HabitDifficulty.hard,
    );
    var date = LocalDate(2026, 8, 10);
    DailyQuest quest;
    do {
      quest = await service.watchDailyQuest(date).first;
      if (quest.template != DailyQuestTemplate.completeHard) {
        date = date.addDays(1);
      }
    } while (quest.template != DailyQuestTemplate.completeHard);

    await service.recordHabitCompletion(
      habitId: 'easy-habit',
      difficulty: HabitDifficulty.easy,
      logicalDate: date,
      completedAt: DateTime.utc(2026, 8, 10, 9),
    );
    expect((await service.watchDailyQuest(date).first).currentValue, 0);
  });

  test(
    'undo recomputes progress without removing unrelated contributions',
    () async {
      for (var index = 0; index < 4; index++) {
        await _insertHabit(database, id: 'habit-$index');
      }
      final date = LocalDate(2026, 8, 10);
      final quest = await service.watchDailyQuest(date).first;
      for (var index = 0; index <= quest.targetValue; index++) {
        await service.recordHabitCompletion(
          habitId: 'habit-$index',
          difficulty: HabitDifficulty.easy,
          logicalDate: date,
          completedAt: DateTime.utc(2026, 8, 10, 9, index),
        );
        await database
            .into(database.habitEntries)
            .insert(
              HabitEntriesCompanion.insert(
                id: 'entry-$index',
                habitId: 'habit-$index',
                scheduledDate: date.toIso8601String(),
                status: HabitEntryStatus.completed.name,
              ),
            );
      }
      await (database.delete(
        database.habitEntries,
      )..where((row) => row.id.equals('entry-${quest.targetValue}'))).go();

      await service.revokeHabitCompletion(logicalDate: date);

      final unchanged = await service.watchDailyQuest(date).first;
      expect(unchanged.status, DailyQuestStatus.completed);
      expect(unchanged.currentValue, quest.targetValue);
      expect(
        await (database.select(
          database.experienceTransactions,
        )..where((row) => row.sourceType.equals('dailyQuest'))).get(),
        hasLength(1),
      );
    },
  );
}

Future<void> _insertHabit(
  AppDatabase database, {
  required String id,
  HabitDifficulty difficulty = HabitDifficulty.easy,
}) {
  return database
      .into(database.habits)
      .insert(
        HabitsCompanion.insert(
          id: id,
          name: id,
          type: HabitType.binary.name,
          iconCode: 'flag',
          colorValue: 1,
          difficulty: difficulty.name,
          startDate: '2026-08-01',
          status: HabitStatus.active.name,
          createdAt: Value(DateTime.utc(2026, 8, 1)),
          updatedAt: Value(DateTime.utc(2026, 8, 1)),
        ),
      );
}

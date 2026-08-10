import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart' as db;
import '../../habits/domain/habit_models.dart';
import '../domain/daily_quest.dart';

final class DriftQuestService implements QuestService {
  const DriftQuestService(this.database);

  final db.AppDatabase database;

  @override
  Stream<DailyQuest> watchDailyQuest(LocalDate logicalDate) async* {
    await _ensureQuest(logicalDate);
    final query = database.select(database.questInstances)
      ..where((row) => row.logicalDate.equals(logicalDate.toIso8601String()))
      ..limit(1);
    yield* query.watchSingle().map(_mapQuest);
  }

  @override
  Future<void> recordHabitCompletion({
    required String habitId,
    required HabitDifficulty difficulty,
    required LocalDate logicalDate,
    required DateTime completedAt,
  }) {
    if (!completedAt.isUtc) {
      throw ArgumentError.value(completedAt, 'completedAt', 'Must use UTC');
    }
    return database.transaction(() async {
      final quest = await _ensureQuest(logicalDate);
      if (quest.status == DailyQuestStatus.completed) return;
      if (quest.template == DailyQuestTemplate.completeHard &&
          difficulty != HabitDifficulty.hard) {
        return;
      }
      final next = math.min(quest.currentValue + 1, quest.targetValue);
      final completed = next >= quest.targetValue;
      await (database.update(
        database.questInstances,
      )..where((row) => row.id.equals(quest.id))).write(
        db.QuestInstancesCompanion(
          currentValue: Value(next),
          status: Value(
            completed
                ? DailyQuestStatus.completed.name
                : DailyQuestStatus.active.name,
          ),
          completedAt: Value(completed ? completedAt : null),
        ),
      );
      if (completed) {
        final sourceKey = 'dailyQuest:${quest.id}';
        await database
            .into(database.experienceTransactions)
            .insert(
              db.ExperienceTransactionsCompanion.insert(
                id: sourceKey,
                sourceKey: sourceKey,
                sourceType: 'dailyQuest',
                sourceId: Value(quest.id),
                amount: quest.rewardExperience,
                descriptionKey: 'xpDailyQuest',
                earnedAt: Value(completedAt),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
  }

  @override
  Future<void> revokeHabitCompletion({required LocalDate logicalDate}) {
    return database.transaction(() async {
      final quest =
          await (database.select(database.questInstances)..where(
                (row) => row.logicalDate.equals(logicalDate.toIso8601String()),
              ))
              .getSingleOrNull();
      if (quest == null) return;
      final template = DailyQuestTemplate.values.byName(quest.templateId);
      final completions =
          database.select(database.habitEntries).join([
            innerJoin(
              database.habits,
              database.habits.id.equalsExp(database.habitEntries.habitId),
            ),
          ])..where(
            database.habitEntries.scheduledDate.equals(
                  logicalDate.toIso8601String(),
                ) &
                database.habitEntries.status.equals(
                  HabitEntryStatus.completed.name,
                ),
          );
      if (template == DailyQuestTemplate.completeHard) {
        completions.where(
          database.habits.difficulty.equals(HabitDifficulty.hard.name),
        );
      }
      final next = math.min(
        (await completions.get()).length,
        quest.targetValue,
      );
      final completed = next >= quest.targetValue;
      await (database.update(
        database.questInstances,
      )..where((row) => row.id.equals(quest.id))).write(
        db.QuestInstancesCompanion(
          currentValue: Value(next),
          status: Value(
            completed
                ? DailyQuestStatus.completed.name
                : DailyQuestStatus.active.name,
          ),
          completedAt: Value(completed ? quest.completedAt : null),
        ),
      );
      if (!completed) {
        await (database.delete(
          database.experienceTransactions,
        )..where((row) => row.sourceKey.equals('dailyQuest:${quest.id}'))).go();
      }
    });
  }

  Future<DailyQuest> _ensureQuest(LocalDate date) async {
    final dateValue = date.toIso8601String();
    final existing = await (database.select(
      database.questInstances,
    )..where((row) => row.logicalDate.equals(dateValue))).getSingleOrNull();
    if (existing != null) return _mapQuest(existing);

    final activeHabits = await (database.select(
      database.habits,
    )..where((row) => row.status.equals(HabitStatus.active.name))).get();
    final templates = <DailyQuestTemplate>[
      DailyQuestTemplate.completeThree,
      DailyQuestTemplate.completeTwo,
      if (activeHabits.any(
        (habit) => habit.difficulty == HabitDifficulty.hard.name,
      ))
        DailyQuestTemplate.completeHard,
    ];
    final offset = date.daysSince(LocalDate(2026, 1, 1));
    final index =
        ((offset % templates.length) + templates.length) % templates.length;
    final template = templates[index];
    final configuredTarget = switch (template) {
      DailyQuestTemplate.completeThree => 3,
      DailyQuestTemplate.completeTwo => 2,
      DailyQuestTemplate.completeHard => 1,
    };
    final target = template == DailyQuestTemplate.completeHard
        ? 1
        : math.max(1, math.min(configuredTarget, activeHabits.length));
    final reward = switch (template) {
      DailyQuestTemplate.completeThree => 40,
      DailyQuestTemplate.completeTwo => 25,
      DailyQuestTemplate.completeHard => 30,
    };
    final id = 'dailyQuest:$dateValue:${template.name}';
    await database
        .into(database.questInstances)
        .insert(
          db.QuestInstancesCompanion.insert(
            id: id,
            templateId: template.name,
            logicalDate: dateValue,
            targetValue: target,
            rewardXp: reward,
            status: DailyQuestStatus.active.name,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    final saved = await (database.select(
      database.questInstances,
    )..where((row) => row.logicalDate.equals(dateValue))).getSingle();
    return _mapQuest(saved);
  }

  DailyQuest _mapQuest(db.QuestInstance row) => DailyQuest(
    id: row.id,
    template: DailyQuestTemplate.values.byName(row.templateId),
    logicalDate: LocalDate.parse(row.logicalDate),
    targetValue: row.targetValue,
    currentValue: row.currentValue,
    rewardExperience: row.rewardXp,
    status: DailyQuestStatus.values.byName(row.status),
    completedAt: row.completedAt?.toUtc(),
  );
}

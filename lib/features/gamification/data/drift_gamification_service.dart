import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart' as db;
import '../../habits/domain/habit_models.dart';
import '../domain/gamification_service.dart';
import '../domain/level_progress.dart';

final class DriftGamificationService implements GamificationService {
  const DriftGamificationService(this.database);

  final db.AppDatabase database;

  @override
  Future<int> awardHabitCompletion({
    required String habitId,
    required HabitDifficulty difficulty,
    required LocalDate logicalDate,
    required DateTime earnedAt,
  }) async {
    if (!earnedAt.isUtc) {
      throw ArgumentError.value(earnedAt, 'earnedAt', 'Must use UTC');
    }
    final amount = switch (difficulty) {
      HabitDifficulty.easy => 10,
      HabitDifficulty.medium => 20,
      HabitDifficulty.hard => 30,
    };
    final sourceKey = 'habitCompletion:$habitId:$logicalDate';
    return database.transaction(() async {
      final existing = await (database.select(
        database.experienceTransactions,
      )..where((row) => row.sourceKey.equals(sourceKey))).getSingleOrNull();
      if (existing != null) return 0;
      await database
          .into(database.experienceTransactions)
          .insert(
            db.ExperienceTransactionsCompanion.insert(
              id: sourceKey,
              sourceKey: sourceKey,
              sourceType: 'habitCompletion',
              sourceId: Value(habitId),
              amount: amount,
              descriptionKey: 'xpHabitCompletion',
              earnedAt: Value(earnedAt),
            ),
            mode: InsertMode.insertOrIgnore,
          );
      return amount;
    });
  }

  @override
  Future<void> revokeHabitCompletion({
    required String habitId,
    required LocalDate logicalDate,
  }) async {
    final sourceKey = 'habitCompletion:$habitId:$logicalDate';
    await (database.delete(
      database.experienceTransactions,
    )..where((row) => row.sourceKey.equals(sourceKey))).go();
  }

  @override
  Stream<int> watchTotalExperience() {
    final amount = database.experienceTransactions.amount.sum();
    final query = database.selectOnly(database.experienceTransactions)
      ..addColumns([amount]);
    return query.watchSingle().map((row) => row.read(amount) ?? 0);
  }

  @override
  LevelProgress calculateLevel(int totalExperience) {
    return const LevelCalculator().calculate(totalExperience);
  }
}

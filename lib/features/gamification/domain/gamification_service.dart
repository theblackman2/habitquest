import '../../habits/domain/habit_models.dart';

abstract interface class GamificationService {
  Future<int> awardHabitCompletion({
    required String habitId,
    required HabitDifficulty difficulty,
    required LocalDate logicalDate,
    required DateTime earnedAt,
  });

  Stream<int> watchTotalExperience();
}

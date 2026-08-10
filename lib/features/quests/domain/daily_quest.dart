import '../../habits/domain/habit_models.dart';

enum DailyQuestTemplate { completeThree, completeTwo, completeHard }

enum DailyQuestStatus { active, completed }

final class DailyQuest {
  const DailyQuest({
    required this.id,
    required this.template,
    required this.logicalDate,
    required this.targetValue,
    required this.currentValue,
    required this.rewardExperience,
    required this.status,
    this.completedAt,
  });

  final String id;
  final DailyQuestTemplate template;
  final LocalDate logicalDate;
  final int targetValue;
  final int currentValue;
  final int rewardExperience;
  final DailyQuestStatus status;
  final DateTime? completedAt;

  double get fraction => (currentValue / targetValue).clamp(0, 1);
}

abstract interface class QuestService {
  Stream<DailyQuest> watchDailyQuest(LocalDate logicalDate);

  Future<void> recordHabitCompletion({
    required String habitId,
    required HabitDifficulty difficulty,
    required LocalDate logicalDate,
    required DateTime completedAt,
  });

  Future<void> revokeHabitCompletion({required LocalDate logicalDate});
}

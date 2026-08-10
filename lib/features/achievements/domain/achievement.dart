final class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.category,
    required this.rarity,
    required this.titleKey,
    required this.descriptionKey,
    required this.targetValue,
    required this.isHidden,
  });

  final String id;
  final String category;
  final String rarity;
  final String titleKey;
  final String descriptionKey;
  final int targetValue;
  final bool isHidden;
}

final class AchievementProgress {
  const AchievementProgress({
    required this.definition,
    required this.currentValue,
    this.unlockedAt,
    this.isSeen = false,
  });

  final AchievementDefinition definition;
  final int currentValue;
  final DateTime? unlockedAt;
  final bool isSeen;

  bool get isUnlocked => unlockedAt != null;
  double get fraction => (currentValue / definition.targetValue).clamp(0, 1);
}

final class AchievementMetrics {
  const AchievementMetrics({
    required this.completedHabits,
    required this.habitStreak,
    required this.perfectDayStreak,
    required this.level,
  });

  final int completedHabits;
  final int habitStreak;
  final int perfectDayStreak;
  final int level;
}

abstract interface class AchievementService {
  Stream<List<AchievementProgress>> watchProgress();

  Future<List<AchievementProgress>> recordProgress({
    required AchievementMetrics metrics,
    required DateTime recordedAt,
  });

  Future<void> markSeen(String achievementId);
}

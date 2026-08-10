import '../../achievements/domain/achievement.dart';
import '../../today/domain/today_dashboard.dart';
import 'level_progress.dart';

sealed class CelebrationEvent {
  const CelebrationEvent();
}

final class BadgeUnlockedCelebration extends CelebrationEvent {
  const BadgeUnlockedCelebration(this.achievement);

  final AchievementProgress achievement;
}

final class LevelUpCelebration extends CelebrationEvent {
  const LevelUpCelebration(this.level);

  final int level;
}

final class PerfectDayCelebration extends CelebrationEvent {
  const PerfectDayCelebration();
}

final class CelebrationCoordinator {
  int? _level;
  double? _dailyCompletion;
  final _announcedAchievements = <String>{};

  List<CelebrationEvent> observeLevel(LevelProgress progress) {
    final previous = _level;
    _level = progress.level;
    if (previous == null || progress.level <= previous) return const [];
    return [LevelUpCelebration(progress.level)];
  }

  List<CelebrationEvent> observeDashboard(TodayDashboard dashboard) {
    final next = dashboard.completion.fraction;
    final previous = _dailyCompletion;
    _dailyCompletion = next;
    if (previous == null || previous >= 1 || next < 1) return const [];
    return const [PerfectDayCelebration()];
  }

  List<CelebrationEvent> observeAchievements(
    Iterable<AchievementProgress> achievements,
  ) {
    final events = <CelebrationEvent>[];
    for (final achievement in achievements) {
      if (!achievement.isUnlocked || achievement.isSeen) continue;
      if (_announcedAchievements.add(achievement.definition.id)) {
        events.add(BadgeUnlockedCelebration(achievement));
      }
    }
    return events;
  }
}

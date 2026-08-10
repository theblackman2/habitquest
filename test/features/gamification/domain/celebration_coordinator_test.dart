import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/achievements/domain/achievement.dart';
import 'package:habitquest/features/gamification/domain/celebration_coordinator.dart';
import 'package:habitquest/features/gamification/domain/level_progress.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/today/domain/today_dashboard.dart';

void main() {
  test('emits level-up only above the observed level', () {
    final coordinator = CelebrationCoordinator();
    expect(coordinator.observeLevel(_level(1)), isEmpty);
    final events = coordinator.observeLevel(_level(2));
    expect((events.single as LevelUpCelebration).level, 2);
    expect(coordinator.observeLevel(_level(2)), isEmpty);
  });

  test('emits a perfect day only on the transition to complete', () {
    final coordinator = CelebrationCoordinator();
    expect(coordinator.observeDashboard(_dashboard(false)), isEmpty);
    expect(
      coordinator.observeDashboard(_dashboard(true)).single,
      isA<PerfectDayCelebration>(),
    );
    expect(coordinator.observeDashboard(_dashboard(true)), isEmpty);
  });

  test('emits each unseen unlocked badge once', () {
    final coordinator = CelebrationCoordinator();
    final achievement = _achievement();
    expect(
      coordinator.observeAchievements([achievement]).single,
      isA<BadgeUnlockedCelebration>(),
    );
    expect(coordinator.observeAchievements([achievement]), isEmpty);
    expect(
      CelebrationCoordinator().observeAchievements([_achievement(seen: true)]),
      isEmpty,
    );
  });
}

LevelProgress _level(int level) => LevelProgress(
  totalExperience: level * 100,
  level: level,
  title: LevelTitle.beginner,
  experienceInLevel: 0,
  experienceForNextLevel: 100,
);

TodayDashboard _dashboard(bool completed) {
  final instant = DateTime.utc(2026, 8, 10);
  final habit = Habit(
    id: 'habit-1',
    name: 'Read',
    type: HabitType.binary,
    iconCode: 'book',
    colorValue: 1,
    difficulty: HabitDifficulty.easy,
    startDate: LocalDate(2026, 8, 1),
    status: HabitStatus.active,
    createdAt: instant,
    updatedAt: instant,
  );
  return TodayDashboard(
    date: LocalDate(2026, 8, 10),
    sections: {
      TodaySection.morning: [
        TodayHabitItem(
          aggregate: HabitAggregate(
            habit: habit,
            schedule: HabitSchedule.daily(
              id: 'schedule-1',
              habitId: habit.id,
              timezoneId: 'Africa/Kinshasa',
            ),
          ),
          entry: completed
              ? HabitEntry(
                  id: 'entry-1',
                  habitId: habit.id,
                  logicalDate: LocalDate(2026, 8, 10),
                  status: HabitEntryStatus.completed,
                  createdAt: instant,
                  updatedAt: instant,
                )
              : null,
        ),
      ],
      TodaySection.afternoon: const [],
      TodaySection.evening: const [],
      TodaySection.anytime: const [],
    },
  );
}

AchievementProgress _achievement({bool seen = false}) => AchievementProgress(
  definition: const AchievementDefinition(
    id: 'achievement.first_step',
    category: 'completion',
    rarity: 'common',
    titleKey: 'achievementFirstStepTitle',
    descriptionKey: 'achievementFirstStepDescription',
    targetValue: 1,
    isHidden: false,
  ),
  currentValue: 1,
  unlockedAt: DateTime.utc(2026, 8, 10),
  isSeen: seen,
);

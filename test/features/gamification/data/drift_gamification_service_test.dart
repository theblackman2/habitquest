import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';
import 'package:habitquest/features/gamification/data/drift_gamification_service.dart';
import 'package:habitquest/features/gamification/domain/level_progress.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';

void main() {
  late AppDatabase database;
  late DriftGamificationService service;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    service = DriftGamificationService(database);
  });

  tearDown(() => database.close());

  test('awards difficulty XP once per habit and logical date', () async {
    final date = LocalDate(2026, 8, 10);
    final instant = DateTime.utc(2026, 8, 10, 9);

    expect(
      await service.awardHabitCompletion(
        habitId: 'easy',
        difficulty: HabitDifficulty.easy,
        logicalDate: date,
        earnedAt: instant,
      ),
      10,
    );
    expect(
      await service.awardHabitCompletion(
        habitId: 'medium',
        difficulty: HabitDifficulty.medium,
        logicalDate: date,
        earnedAt: instant,
      ),
      20,
    );
    expect(
      await service.awardHabitCompletion(
        habitId: 'hard',
        difficulty: HabitDifficulty.hard,
        logicalDate: date,
        earnedAt: instant,
      ),
      30,
    );
    expect(
      await service.awardHabitCompletion(
        habitId: 'hard',
        difficulty: HabitDifficulty.hard,
        logicalDate: date,
        earnedAt: instant.add(const Duration(minutes: 1)),
      ),
      0,
    );

    expect(await service.watchTotalExperience().first, 60);
    expect(
      await database.select(database.experienceTransactions).get(),
      hasLength(3),
    );

    await service.revokeHabitCompletion(habitId: 'easy', logicalDate: date);
    expect(await service.watchTotalExperience().first, 50);
  });

  test('calculates cumulative level boundaries and titles', () {
    final calculator = const LevelCalculator();

    expect(calculator.calculate(0).level, 1);
    expect(calculator.calculate(99).fraction, closeTo(0.99, 0.0001));
    final levelTwo = calculator.calculate(100);
    expect(levelTwo.level, 2);
    expect(levelTwo.title, LevelTitle.explorer);
    expect(levelTwo.experienceInLevel, 0);
    expect(levelTwo.experienceForNextLevel, 283);

    final levelThree = calculator.calculate(383);
    expect(levelThree.level, 3);
    expect(levelThree.title, LevelTitle.builder);
    expect(calculator.calculate(_thresholdFor(5)).title, LevelTitle.champion);
    expect(calculator.calculate(_thresholdFor(10)).title, LevelTitle.master);
    expect(calculator.calculate(_thresholdFor(20)).title, LevelTitle.legend);
  });
}

int _thresholdFor(int level) {
  var total = 0;
  for (var current = 1; current < level; current++) {
    total += (100 * math.pow(current, 1.5)).round();
  }
  return total;
}

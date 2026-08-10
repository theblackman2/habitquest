import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';
import 'package:habitquest/features/gamification/data/drift_gamification_service.dart';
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
  });
}

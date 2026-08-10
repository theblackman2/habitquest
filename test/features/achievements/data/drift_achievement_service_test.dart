import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';
import 'package:habitquest/core/database/reference_data_seeder.dart';
import 'package:habitquest/core/logging/app_logger.dart';
import 'package:habitquest/core/time/app_clock.dart';
import 'package:habitquest/features/achievements/data/drift_achievement_service.dart';
import 'package:habitquest/features/achievements/domain/achievement.dart';

void main() {
  late AppDatabase database;
  late DriftAchievementService service;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    service = DriftAchievementService(database);
    await ReferenceDataSeeder(
      database: database,
      clock: FixedAppClock(DateTime.utc(2026, 8, 10)),
      logger: const NoopAppLogger(),
    ).seed();
  });

  tearDown(() => database.close());

  test('tracks seeded definitions and unlocks reached achievements', () async {
    final before = await service.watchProgress().first;
    expect(before, hasLength(6));
    expect(before.every((item) => !item.isUnlocked), isTrue);

    final unlocked = await service.recordProgress(
      metrics: const AchievementMetrics(
        completedHabits: 1,
        habitStreak: 3,
        perfectDayStreak: 1,
        level: 5,
      ),
      recordedAt: DateTime.utc(2026, 8, 10, 9),
    );

    expect(unlocked, hasLength(5));
    expect(unlocked.where((item) => item.isUnlocked), hasLength(4));
    expect(
      await database.select(database.userAchievements).get(),
      hasLength(5),
    );
    final progress = await service.watchProgress().first;
    expect(
      progress
          .singleWhere((item) => item.definition.id == 'achievement.first_step')
          .fraction,
      1,
    );
    expect(
      progress
          .singleWhere((item) => item.definition.id == 'achievement.backup')
          .currentValue,
      0,
    );
    await service.markSeen('achievement.first_step');
    expect(
      (await service.watchProgress().first)
          .singleWhere((item) => item.definition.id == 'achievement.first_step')
          .isSeen,
      isTrue,
    );
  });

  test('never revokes progress or changes the first unlock instant', () async {
    final unlockedAt = DateTime.utc(2026, 8, 10, 9);
    await service.recordProgress(
      metrics: const AchievementMetrics(
        completedHabits: 10,
        habitStreak: 7,
        perfectDayStreak: 2,
        level: 6,
      ),
      recordedAt: unlockedAt,
    );
    await service.recordProgress(
      metrics: const AchievementMetrics(
        completedHabits: 1,
        habitStreak: 1,
        perfectDayStreak: 0,
        level: 1,
      ),
      recordedAt: DateTime.utc(2026, 8, 11, 9),
    );

    final firstStep = (await service.watchProgress().first).singleWhere(
      (item) => item.definition.id == 'achievement.first_step',
    );
    expect(firstStep.currentValue, 10);
    expect(firstStep.unlockedAt, unlockedAt);
  });

  test('rejects non-UTC achievement events', () async {
    expect(
      () => service.recordProgress(
        metrics: const AchievementMetrics(
          completedHabits: 1,
          habitStreak: 1,
          perfectDayStreak: 1,
          level: 1,
        ),
        recordedAt: DateTime(2026, 8, 10, 9),
      ),
      throwsArgumentError,
    );
  });
}

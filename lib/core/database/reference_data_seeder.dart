import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logging/app_logger.dart';
import '../time/app_clock.dart';
import 'app_database.dart';

final class ReferenceDataSeeder {
  const ReferenceDataSeeder({
    required this.database,
    required this.clock,
    required this.logger,
  });

  static const currentVersion = 1;
  static const _versionKey = 'reference_data_version';

  final AppDatabase database;
  final AppClock clock;
  final AppLogger logger;

  Future<void> seed() async {
    final versionRow = await (database.select(
      database.applicationSettings,
    )..where((row) => row.key.equals(_versionKey))).getSingleOrNull();
    final installedVersion = int.tryParse(versionRow?.value ?? '') ?? 0;
    if (installedVersion >= currentVersion) return;

    final now = clock.nowUtc();
    await database.runInTransaction(() async {
      await database.batch((batch) {
        batch.insertAllOnConflictUpdate(database.categories, [
          _category(
            'category.health',
            'categoryHealth',
            'favorite',
            0xFF2ECC71,
            now,
          ),
          _category(
            'category.fitness',
            'categoryFitness',
            'fitness',
            0xFFE17055,
            now,
          ),
          _category(
            'category.study',
            'categoryStudy',
            'school',
            0xFF0984E3,
            now,
          ),
          _category('category.work', 'categoryWork', 'work', 0xFF6C5CE7, now),
          _category(
            'category.personal',
            'categoryPersonal',
            'person',
            0xFFFD79A8,
            now,
          ),
          _category(
            'category.finance',
            'categoryFinance',
            'savings',
            0xFFF39C12,
            now,
          ),
          _category(
            'category.mindfulness',
            'categoryMindfulness',
            'spa',
            0xFF00B894,
            now,
          ),
          _category(
            'category.social',
            'categorySocial',
            'groups',
            0xFFA29BFE,
            now,
          ),
          _category(
            'category.creativity',
            'categoryCreativity',
            'palette',
            0xFFFDCB6E,
            now,
          ),
          _category(
            'category.other',
            'categoryOther',
            'category',
            0xFF636E72,
            now,
          ),
        ]);
        batch.insertAllOnConflictUpdate(database.achievements, [
          AchievementsCompanion.insert(
            id: 'achievement.first_step',
            category: 'completion',
            rarity: 'common',
            titleKey: 'achievementFirstStepTitle',
            descriptionKey: 'achievementFirstStepDescription',
            targetValue: Value(1),
          ),
          AchievementsCompanion.insert(
            id: 'achievement.three_day_streak',
            category: 'consistency',
            rarity: 'common',
            titleKey: 'achievementThreeDayTitle',
            descriptionKey: 'achievementThreeDayDescription',
            targetValue: Value(3),
          ),
          AchievementsCompanion.insert(
            id: 'achievement.seven_day_streak',
            category: 'consistency',
            rarity: 'uncommon',
            titleKey: 'achievementSevenDayTitle',
            descriptionKey: 'achievementSevenDayDescription',
            targetValue: Value(7),
          ),
          AchievementsCompanion.insert(
            id: 'achievement.perfect_day',
            category: 'completion',
            rarity: 'uncommon',
            titleKey: 'achievementPerfectDayTitle',
            descriptionKey: 'achievementPerfectDayDescription',
            targetValue: Value(1),
          ),
          AchievementsCompanion.insert(
            id: 'achievement.level_five',
            category: 'growth',
            rarity: 'rare',
            titleKey: 'achievementLevelFiveTitle',
            descriptionKey: 'achievementLevelFiveDescription',
            targetValue: Value(5),
          ),
          AchievementsCompanion.insert(
            id: 'achievement.backup',
            category: 'exploration',
            rarity: 'common',
            titleKey: 'achievementBackupTitle',
            descriptionKey: 'achievementBackupDescription',
            targetValue: Value(1),
          ),
        ]);
      });
      await database
          .into(database.applicationSettings)
          .insertOnConflictUpdate(
            ApplicationSettingsCompanion.insert(
              key: _versionKey,
              value: '$currentVersion',
              updatedAt: Value(now),
            ),
          );
    });

    logger.log(
      LogLevel.debug,
      AppLogEvent.referenceDataSeeded,
      metadata: {'schemaVersion': currentVersion},
    );
  }

  CategoriesCompanion _category(
    String id,
    String nameKey,
    String iconCode,
    int colorValue,
    DateTime now,
  ) {
    return CategoriesCompanion.insert(
      id: id,
      nameKey: Value(nameKey),
      iconCode: iconCode,
      colorValue: colorValue,
      isSystem: const Value(true),
      createdAt: Value(now),
      updatedAt: Value(now),
    );
  }
}

final referenceDataSeederProvider = Provider<ReferenceDataSeeder>((ref) {
  return ReferenceDataSeeder(
    database: ref.read(appDatabaseProvider),
    clock: ref.read(appClockProvider),
    logger: ref.read(appLoggerProvider),
  );
});

final referenceDataInitializationProvider = FutureProvider<void>((ref) async {
  await ref.watch(databaseInitializationProvider.future);
  await ref.read(referenceDataSeederProvider).seed();
});

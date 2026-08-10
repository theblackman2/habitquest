import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart' as db;
import '../domain/achievement.dart';

final class DriftAchievementService implements AchievementService {
  const DriftAchievementService(this.database);

  final db.AppDatabase database;

  static const _firstStep = 'achievement.first_step';
  static const _threeDayStreak = 'achievement.three_day_streak';
  static const _sevenDayStreak = 'achievement.seven_day_streak';
  static const _perfectDay = 'achievement.perfect_day';
  static const _levelFive = 'achievement.level_five';

  @override
  Stream<List<AchievementProgress>> watchProgress() {
    final query = database.select(database.achievements).join([
      leftOuterJoin(
        database.userAchievements,
        database.userAchievements.achievementId.equalsExp(
          database.achievements.id,
        ),
      ),
    ])..orderBy([OrderingTerm.asc(database.achievements.id)]);
    return query.watch().map(
      (rows) => rows
          .map((row) {
            final definition = row.readTable(database.achievements);
            final progress = row.readTableOrNull(database.userAchievements);
            return _mapProgress(definition, progress);
          })
          .toList(growable: false),
    );
  }

  @override
  Future<void> markSeen(String achievementId) async {
    await (database.update(database.userAchievements)
          ..where((row) => row.achievementId.equals(achievementId)))
        .write(const db.UserAchievementsCompanion(isSeen: Value(true)));
  }

  @override
  Future<List<AchievementProgress>> recordProgress({
    required AchievementMetrics metrics,
    required DateTime recordedAt,
  }) {
    if (!recordedAt.isUtc) {
      throw ArgumentError.value(recordedAt, 'recordedAt', 'Must use UTC');
    }
    return database.transaction(() async {
      final definitions = await database.select(database.achievements).get();
      final updated = <AchievementProgress>[];
      for (final definition in definitions) {
        final candidate = _candidateValue(definition.id, metrics);
        if (candidate == null) continue;
        final existing =
            await (database.select(database.userAchievements)
                  ..where((row) => row.achievementId.equals(definition.id)))
                .getSingleOrNull();
        final progress = math.max(existing?.currentProgress ?? 0, candidate);
        final unlockedAt =
            existing?.unlockedAt ??
            (progress >= (definition.targetValue ?? 1) ? recordedAt : null);
        await database
            .into(database.userAchievements)
            .insertOnConflictUpdate(
              db.UserAchievementsCompanion.insert(
                id: existing?.id ?? definition.id,
                achievementId: definition.id,
                currentProgress: Value(progress),
                unlockedAt: Value(unlockedAt),
                isSeen: Value(existing?.isSeen ?? false),
              ),
            );
        updated.add(
          _mapProgress(
            definition,
            db.UserAchievement(
              id: existing?.id ?? definition.id,
              achievementId: definition.id,
              currentProgress: progress,
              unlockedAt: unlockedAt,
              isSeen: existing?.isSeen ?? false,
            ),
          ),
        );
      }
      return updated;
    });
  }

  int? _candidateValue(String id, AchievementMetrics metrics) => switch (id) {
    _firstStep => metrics.completedHabits,
    _threeDayStreak || _sevenDayStreak => metrics.habitStreak,
    _perfectDay => metrics.perfectDayStreak,
    _levelFive => metrics.level,
    _ => null,
  };

  AchievementProgress _mapProgress(
    db.Achievement definition,
    db.UserAchievement? progress,
  ) {
    return AchievementProgress(
      definition: AchievementDefinition(
        id: definition.id,
        category: definition.category,
        rarity: definition.rarity,
        titleKey: definition.titleKey,
        descriptionKey: definition.descriptionKey,
        targetValue: definition.targetValue ?? 1,
        isHidden: definition.isHidden,
      ),
      currentValue: progress?.currentProgress ?? 0,
      unlockedAt: progress?.unlockedAt?.toUtc(),
      isSeen: progress?.isSeen ?? false,
    );
  }
}

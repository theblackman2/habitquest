import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../data/drift_achievement_service.dart';
import '../domain/achievement.dart';

final achievementServiceProvider = Provider<AchievementService>(
  (ref) => DriftAchievementService(ref.watch(appDatabaseProvider)),
);

final achievementProgressProvider = StreamProvider<List<AchievementProgress>>(
  (ref) => ref.watch(achievementServiceProvider).watchProgress(),
);

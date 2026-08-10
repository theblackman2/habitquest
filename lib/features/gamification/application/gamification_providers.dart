import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../data/drift_gamification_service.dart';
import '../domain/gamification_service.dart';
import '../domain/level_progress.dart';

final gamificationServiceProvider = Provider<GamificationService>(
  (ref) => DriftGamificationService(ref.watch(appDatabaseProvider)),
);

final totalExperienceProvider = StreamProvider<int>(
  (ref) => ref.watch(gamificationServiceProvider).watchTotalExperience(),
);

final levelProgressProvider = Provider<AsyncValue<LevelProgress>>((ref) {
  final total = ref.watch(totalExperienceProvider);
  return total.whenData(
    (value) => ref.watch(gamificationServiceProvider).calculateLevel(value),
  );
});

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../habits/application/habit_services.dart';
import '../../settings/application/habit_preferences_controller.dart';
import '../data/drift_statistics_repository.dart';
import '../domain/overview_statistics.dart';

final statisticsRepositoryProvider = Provider<StatisticsRepository>(
  (ref) => DriftStatisticsRepository(ref.watch(appDatabaseProvider)),
);

final overviewStatisticsProvider = StreamProvider<OverviewStatistics>((ref) {
  final today = ref.watch(currentLocalDateProvider);
  final preferences =
      ref.watch(habitPreferencesControllerProvider).value ??
      const HabitPreferences();
  final firstWeekday = preferences.weekStart == WeekStart.monday
      ? DateTime.monday
      : DateTime.sunday;
  final start = today.addDays(-((today.weekday - firstWeekday + 7) % 7));
  return ref
      .watch(statisticsRepositoryProvider)
      .watchOverview(periodStart: start.toIso8601String());
});

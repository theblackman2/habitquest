import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../habits/application/habit_services.dart';
import '../../habits/domain/habit_models.dart';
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

final statisticsTimeRangeProvider =
    NotifierProvider<StatisticsTimeRangeController, StatisticsTimeRange>(
      StatisticsTimeRangeController.new,
    );

final class StatisticsTimeRangeController
    extends Notifier<StatisticsTimeRange> {
  @override
  StatisticsTimeRange build() => StatisticsTimeRange.sevenDays;

  void select(StatisticsTimeRange range) => state = range;
}

final completionChartProvider = StreamProvider<CompletionChartData>((ref) {
  final today = ref.watch(currentLocalDateProvider);
  final range = ref.watch(statisticsTimeRangeProvider);
  final start = CompletionChartService.startDate(range, today);
  return ref
      .watch(statisticsRepositoryProvider)
      .watchCompletionDays(
        startDate: start.toIso8601String(),
        endDate: today.toIso8601String(),
      )
      .map(
        (days) => CompletionChartService().build(
          range: range,
          startDate: start,
          endDate: today,
          recordedDays: days,
        ),
      );
});

final class CompletionChartService {
  static LocalDate startDate(StatisticsTimeRange range, LocalDate today) {
    return switch (range) {
      StatisticsTimeRange.sevenDays => today.addDays(-6),
      StatisticsTimeRange.thirtyDays => today.addDays(-29),
      StatisticsTimeRange.twelveWeeks => today.addDays(
        -((today.weekday - DateTime.monday + 7) % 7) - 77,
      ),
    };
  }

  CompletionChartData build({
    required StatisticsTimeRange range,
    required LocalDate startDate,
    required LocalDate endDate,
    required Iterable<RecordedCompletionDay> recordedDays,
  }) {
    final counts = {for (final day in recordedDays) day.date: day.completions};
    final bucketSize = range == StatisticsTimeRange.twelveWeeks ? 7 : 1;
    final buckets = <CompletionChartBucket>[];
    var cursor = startDate;
    while (!cursor.isAfter(endDate)) {
      final bucketEndCandidate = cursor.addDays(bucketSize - 1);
      final bucketEnd = bucketEndCandidate.isAfter(endDate)
          ? endDate
          : bucketEndCandidate;
      var total = 0;
      var day = cursor;
      while (!day.isAfter(bucketEnd)) {
        total += counts[day.toIso8601String()] ?? 0;
        day = day.addDays(1);
      }
      buckets.add(
        CompletionChartBucket(
          startDate: cursor.toIso8601String(),
          endDate: bucketEnd.toIso8601String(),
          completions: total,
        ),
      );
      cursor = bucketEnd.addDays(1);
    }
    return CompletionChartData(range: range, buckets: buckets);
  }
}

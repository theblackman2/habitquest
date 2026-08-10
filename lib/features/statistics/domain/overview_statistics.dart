final class OverviewStatistics {
  const OverviewStatistics({
    required this.activeHabits,
    required this.totalCompletions,
    required this.totalExperience,
    required this.periodCompletions,
    required this.trackedDays,
  });

  final int activeHabits;
  final int totalCompletions;
  final int totalExperience;
  final int periodCompletions;
  final int trackedDays;
}

abstract interface class StatisticsRepository {
  Stream<OverviewStatistics> watchOverview({required String periodStart});

  Stream<List<RecordedCompletionDay>> watchCompletionDays({
    required String startDate,
    required String endDate,
  });
}

final class RecordedCompletionDay {
  const RecordedCompletionDay({required this.date, required this.completions});

  final String date;
  final int completions;
}

enum StatisticsTimeRange { sevenDays, thirtyDays, twelveWeeks }

final class CompletionChartBucket {
  const CompletionChartBucket({
    required this.startDate,
    required this.endDate,
    required this.completions,
  });

  final String startDate;
  final String endDate;
  final int completions;
}

final class CompletionChartData {
  const CompletionChartData({required this.range, required this.buckets});

  final StatisticsTimeRange range;
  final List<CompletionChartBucket> buckets;

  int get totalCompletions =>
      buckets.fold(0, (total, bucket) => total + bucket.completions);
}

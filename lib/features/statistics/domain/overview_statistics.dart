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
}

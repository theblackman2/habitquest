import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/statistics/application/statistics_providers.dart';
import 'package:habitquest/features/statistics/domain/overview_statistics.dart';

void main() {
  test('fills missing days in the seven-day range', () {
    final today = LocalDate(2026, 8, 10);
    final start = CompletionChartService.startDate(
      StatisticsTimeRange.sevenDays,
      today,
    );
    final chart = CompletionChartService().build(
      range: StatisticsTimeRange.sevenDays,
      startDate: start,
      endDate: today,
      recordedDays: const [
        RecordedCompletionDay(date: '2026-08-05', completions: 3),
        RecordedCompletionDay(date: '2026-08-10', completions: 2),
      ],
    );

    expect(chart.buckets, hasLength(7));
    expect(chart.buckets.first.startDate, '2026-08-04');
    expect(chart.buckets[1].completions, 3);
    expect(chart.totalCompletions, 5);
  });

  test('groups the twelve-week range into weekly buckets', () {
    final today = LocalDate(2026, 8, 12);
    final start = CompletionChartService.startDate(
      StatisticsTimeRange.twelveWeeks,
      today,
    );
    final chart = CompletionChartService().build(
      range: StatisticsTimeRange.twelveWeeks,
      startDate: start,
      endDate: today,
      recordedDays: [
        RecordedCompletionDay(date: start.toIso8601String(), completions: 2),
        RecordedCompletionDay(
          date: start.addDays(6).toIso8601String(),
          completions: 4,
        ),
        const RecordedCompletionDay(date: '2026-08-12', completions: 1),
      ],
    );

    expect(start.weekday, DateTime.monday);
    expect(chart.buckets, hasLength(12));
    expect(chart.buckets.first.completions, 6);
    expect(chart.buckets.last.endDate, '2026-08-12');
  });
}

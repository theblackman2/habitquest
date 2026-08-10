import '../../habits/domain/habit_models.dart';

enum TodaySection { morning, afternoon, evening, anytime }

final class TodayDashboard {
  const TodayDashboard({required this.date, required this.sections});

  final LocalDate date;
  final Map<TodaySection, List<HabitAggregate>> sections;

  bool get isEmpty => sections.values.every((habits) => habits.isEmpty);

  Iterable<MapEntry<TodaySection, List<HabitAggregate>>> get nonEmptySections =>
      sections.entries.where((entry) => entry.value.isNotEmpty);
}

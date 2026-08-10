import '../../habits/domain/habit_models.dart';

enum TodaySection { morning, afternoon, evening, anytime }

final class TodayHabitItem {
  const TodayHabitItem({required this.aggregate, this.entry});

  final HabitAggregate aggregate;
  final HabitEntry? entry;
}

final class TodayDashboard {
  const TodayDashboard({required this.date, required this.sections});

  final LocalDate date;
  final Map<TodaySection, List<TodayHabitItem>> sections;

  bool get isEmpty => sections.values.every((habits) => habits.isEmpty);

  Iterable<MapEntry<TodaySection, List<TodayHabitItem>>> get nonEmptySections =>
      sections.entries.where((entry) => entry.value.isNotEmpty);
}

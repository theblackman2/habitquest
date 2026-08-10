import '../../habits/domain/habit_models.dart';

enum CalendarDayState { none, missed, partial, complete }

final class CalendarDaySummary {
  const CalendarDaySummary({
    required this.date,
    required this.scheduled,
    required this.completed,
    required this.completedEquivalent,
  });

  final LocalDate date;
  final int scheduled;
  final int completed;
  final double completedEquivalent;

  double get fraction =>
      scheduled == 0 ? 0 : (completedEquivalent / scheduled).clamp(0, 1);

  int get percentage => (fraction * 100).round();

  CalendarDayState get state {
    if (scheduled == 0) return CalendarDayState.none;
    if (completedEquivalent <= 0) return CalendarDayState.missed;
    if (completedEquivalent >= scheduled) return CalendarDayState.complete;
    return CalendarDayState.partial;
  }
}

final class MonthCalendar {
  const MonthCalendar({
    required this.year,
    required this.month,
    required this.firstWeekday,
    required this.days,
  });

  final int year;
  final int month;
  final int firstWeekday;
  final List<CalendarDaySummary> days;

  CalendarDaySummary day(int day) => days[day - 1];
}

final class WeekCalendar {
  const WeekCalendar({required this.startDate, required this.days})
    : assert(days.length == 7);

  final LocalDate startDate;
  final List<CalendarDaySummary> days;

  LocalDate get endDate => startDate.addDays(6);
}

final class HistoryDayItem {
  const HistoryDayItem({required this.aggregate, this.entry});

  final HabitAggregate aggregate;
  final HabitEntry? entry;
}

final class HistoryDay {
  const HistoryDay({required this.date, required this.items});

  final LocalDate date;
  final List<HistoryDayItem> items;
}

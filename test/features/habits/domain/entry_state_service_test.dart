import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';

void main() {
  const service = DefaultEntryStateService(DefaultScheduleEngine());
  final aggregate = _aggregate();

  test('past due occurrence without an entry is missed', () {
    expect(
      service.derive(
        aggregate: aggregate,
        date: LocalDate(2026, 8, 4),
        today: LocalDate(2026, 8, 5),
      ),
      HabitOccurrenceState.missed,
    );
  });

  test('skips and pauses never derive as missed', () {
    final now = DateTime.utc(2026, 8, 4);
    final skipped = HabitEntry(
      id: 'entry-1',
      habitId: aggregate.habit.id,
      logicalDate: LocalDate(2026, 8, 4),
      status: HabitEntryStatus.skipped,
      createdAt: now,
      updatedAt: now,
    );
    expect(
      service.derive(
        aggregate: aggregate,
        date: skipped.logicalDate,
        today: LocalDate(2026, 8, 5),
        entry: skipped,
      ),
      HabitOccurrenceState.skipped,
    );
    expect(
      service.derive(
        aggregate: aggregate,
        date: LocalDate(2026, 8, 3),
        today: LocalDate(2026, 8, 5),
        pauses: [
          HabitPausePeriod(
            id: 'pause-1',
            habitId: aggregate.habit.id,
            startDate: LocalDate(2026, 8, 3),
            endDate: LocalDate(2026, 8, 3),
            createdAt: now,
          ),
        ],
      ),
      HabitOccurrenceState.notScheduled,
    );
  });
}

HabitAggregate _aggregate() {
  final now = DateTime.utc(2026, 8, 1);
  final habit = Habit(
    id: 'habit-1',
    name: 'Read',
    type: HabitType.binary,
    iconCode: 'book',
    colorValue: 1,
    difficulty: HabitDifficulty.easy,
    startDate: LocalDate(2026, 8, 1),
    status: HabitStatus.active,
    createdAt: now,
    updatedAt: now,
  );
  return HabitAggregate(
    habit: habit,
    schedule: HabitSchedule.daily(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}

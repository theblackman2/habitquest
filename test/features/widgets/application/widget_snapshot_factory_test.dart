import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/time/app_clock.dart';
import 'package:habitquest/features/gamification/domain/streak_service.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/today/domain/today_dashboard.dart';
import 'package:habitquest/features/widgets/application/widget_snapshot_factory.dart';
import 'package:habitquest/features/widgets/domain/widget_snapshot.dart';

void main() {
  test('builds a versioned daily and single-habit snapshot bundle', () {
    final factory = WidgetSnapshotFactory(
      FixedAppClock(DateTime.utc(2026, 8, 10, 9)),
    );
    final dashboard = TodayDashboard(
      date: LocalDate(2026, 8, 10),
      sections: {
        TodaySection.morning: [
          _item(type: HabitType.binary, status: HabitEntryStatus.completed),
          _item(
            id: 'water',
            type: HabitType.numeric,
            status: HabitEntryStatus.partial,
            numericValue: 4,
          ),
        ],
        TodaySection.afternoon: const [],
        TodaySection.evening: const [],
        TodaySection.anytime: const [],
      },
    );

    final snapshot = factory.build(dashboard);
    final json = jsonDecode(snapshot.encode()) as Map<String, dynamic>;

    expect(json['schemaVersion'], WidgetSnapshotBundle.schemaVersion);
    expect(snapshot.daily.completedHabits, 1);
    expect(snapshot.daily.totalHabits, 2);
    expect(snapshot.daily.percentage, 75);
    expect(snapshot.habits[1].progress, 0.5);
    expect(snapshot.habits[1].completeRoute, isNull);
    expect(snapshot.habits.first.completeRoute, '/complete/read');
    expect(snapshot.habits.first.streak, 3);
  });
}

TodayHabitItem _item({
  String id = 'read',
  required HabitType type,
  required HabitEntryStatus status,
  double? numericValue,
}) {
  final instant = DateTime.utc(2026, 8, 10, 8);
  final habit = Habit(
    id: id,
    name: id == 'read' ? 'Read' : 'Drink water',
    type: type,
    iconCode: type == HabitType.binary ? 'book' : 'water',
    colorValue: 0xFF123456,
    difficulty: HabitDifficulty.easy,
    targetValue: type == HabitType.numeric ? 8 : null,
    unit: type == HabitType.numeric ? 'glasses' : null,
    startDate: LocalDate(2026, 8, 1),
    status: HabitStatus.active,
    createdAt: instant,
    updatedAt: instant,
  );
  return TodayHabitItem(
    aggregate: HabitAggregate(
      habit: habit,
      schedule: HabitSchedule.daily(
        id: 'schedule-$id',
        habitId: id,
        timezoneId: 'Africa/Kinshasa',
      ),
    ),
    entry: HabitEntry(
      id: 'entry-$id',
      habitId: id,
      logicalDate: LocalDate(2026, 8, 10),
      status: status,
      numericValue: numericValue,
      completedAt: status == HabitEntryStatus.completed ? instant : null,
      createdAt: instant,
      updatedAt: instant,
    ),
    streak: const HabitStreak(count: 3, unit: HabitStreakUnit.days),
  );
}

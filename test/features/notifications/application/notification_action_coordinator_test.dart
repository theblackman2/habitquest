import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart' show AppDatabase;
import 'package:habitquest/core/ids/id_generator.dart';
import 'package:habitquest/core/time/app_clock.dart';
import 'package:habitquest/features/habits/application/habit_services.dart';
import 'package:habitquest/features/habits/data/drift_habit_repository.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/notifications/application/notification_action_coordinator.dart';
import 'package:habitquest/features/notifications/domain/notification_scheduler.dart';
import 'package:timezone/data/latest_all.dart' as timezone_data;

void main() {
  late AppDatabase database;
  late DriftHabitRepository repository;
  late _Scheduler scheduler;
  late DefaultNotificationActionCoordinator coordinator;

  setUpAll(timezone_data.initializeTimeZones);

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftHabitRepository(database);
    scheduler = _Scheduler();
    final clock = FixedAppClock(DateTime.utc(2026, 8, 10, 23, 30));
    coordinator = DefaultNotificationActionCoordinator(
      notifications: scheduler,
      completions: DefaultCompletionService(
        repository: repository,
        scheduleEngine: const DefaultScheduleEngine(),
        clock: clock,
        ids: _Ids(),
      ),
      habits: repository,
      clock: clock,
    );
    await repository.save(_habit());
  });

  tearDown(() async {
    scheduler.dispose();
    await database.close();
  });

  test('complete action records the habit on its local logical date', () async {
    final route = await coordinator.handle(
      NotificationInteraction(
        action: NotificationAction.complete,
        request: _request(),
      ),
    );

    expect(route, '/today');
    final entry = await repository.findEntry('habit-1', LocalDate(2026, 8, 11));
    expect(entry?.status, HabitEntryStatus.completed);
  });

  test('snooze reschedules without opening a route', () async {
    final request = _request();

    final route = await coordinator.handle(
      NotificationInteraction(
        action: NotificationAction.snooze,
        request: request,
      ),
    );

    expect(route, isNull);
    expect(scheduler.snoozed, same(request));
  });

  test('open returns the payload route', () async {
    final route = await coordinator.handle(
      NotificationInteraction(
        action: NotificationAction.open,
        request: _request(),
      ),
    );

    expect(route, '/habit/habit-1');
  });
}

DailyNotificationRequest _request() => const DailyNotificationRequest(
  id: 7,
  title: 'Read',
  body: 'Time to read',
  channelName: 'Habit reminders',
  channelDescription: 'Scheduled habit reminders',
  minuteOfDay: 20 * 60,
  timezoneId: 'Africa/Kinshasa',
  payload: '/habit/habit-1',
  habitId: 'habit-1',
);

HabitAggregate _habit() {
  final now = DateTime.utc(2026, 8, 5);
  final habit = Habit(
    id: 'habit-1',
    name: 'Read',
    type: HabitType.binary,
    iconCode: 'book',
    colorValue: 1,
    difficulty: HabitDifficulty.easy,
    startDate: LocalDate(2026, 8, 5),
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

final class _Ids implements IdGenerator {
  @override
  String next() => 'notification-entry';
}

final class _Scheduler implements NotificationScheduler {
  final _interactions = StreamController<NotificationInteraction>.broadcast();
  DailyNotificationRequest? snoozed;

  @override
  Stream<NotificationInteraction> get interactions => _interactions.stream;

  @override
  Future<void> initialize(NotificationActionLabels labels) async {}

  @override
  Future<void> scheduleDaily(DailyNotificationRequest request) async {}

  @override
  Future<void> snooze(DailyNotificationRequest request) async {
    snoozed = request;
  }

  @override
  Future<void> cancel(int notificationId) async {}

  void dispose() => _interactions.close();
}

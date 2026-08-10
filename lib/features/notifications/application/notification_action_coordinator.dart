import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as timezone;

import '../../../core/time/app_clock.dart';
import '../../habits/application/habit_services.dart';
import '../../habits/domain/habit_models.dart';
import '../domain/notification_scheduler.dart';
import 'notification_providers.dart';

abstract interface class NotificationActionCoordinator {
  Future<String?> handle(NotificationInteraction interaction);
}

final class DefaultNotificationActionCoordinator
    implements NotificationActionCoordinator {
  const DefaultNotificationActionCoordinator({
    required this.notifications,
    required this.completions,
    required this.habits,
    required this.clock,
  });

  final NotificationScheduler notifications;
  final CompletionService completions;
  final HabitRepository habits;
  final AppClock clock;

  @override
  Future<String?> handle(NotificationInteraction interaction) async {
    final request = interaction.request;
    switch (interaction.action) {
      case NotificationAction.open:
        return request.payload;
      case NotificationAction.snooze:
        await notifications.snooze(request);
        return null;
      case NotificationAction.complete:
        final habitId = request.habitId;
        if (habitId == null) return request.payload;
        final aggregate = await habits.findById(habitId);
        if (aggregate == null) return '/today';
        final location = timezone.getLocation(request.timezoneId);
        final localNow = timezone.TZDateTime.from(clock.nowUtc(), location);
        final logicalDate = LocalDate.fromDateTime(localNow);
        switch (aggregate.habit.type) {
          case HabitType.binary:
            await completions.completeBinary(
              habitId: habitId,
              logicalDate: logicalDate,
            );
          case HabitType.avoidance:
            await completions.confirmAvoidanceSuccess(
              habitId: habitId,
              logicalDate: logicalDate,
            );
          case HabitType.numeric:
          case HabitType.timed:
            return request.payload;
        }
        return '/today';
    }
  }
}

final notificationActionCoordinatorProvider =
    Provider<NotificationActionCoordinator>(
      (ref) => DefaultNotificationActionCoordinator(
        notifications: ref.watch(notificationSchedulerProvider),
        completions: ref.watch(completionServiceProvider),
        habits: ref.watch(habitRepositoryProvider),
        clock: ref.watch(appClockProvider),
      ),
    );

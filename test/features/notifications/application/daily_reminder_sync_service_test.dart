import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/notifications/application/daily_reminder_sync_service.dart';
import 'package:habitquest/features/notifications/domain/notification_permission_service.dart';
import 'package:habitquest/features/notifications/domain/notification_scheduler.dart';
import 'package:habitquest/features/settings/application/habit_preferences_controller.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  test(
    'schedules the persisted daily summary after permission is granted',
    () async {
      final scheduler = _Scheduler();
      final service = DefaultDailyReminderSyncService(scheduler);

      await service.sync(
        preferences: const HabitPreferences(
          dailyReminderEnabled: true,
          dailyReminderMinuteOfDay: 7 * 60 + 45,
        ),
        permission: NotificationPermissionStatus.granted,
        strings: lookupAppLocalizations(const Locale('en')),
        timezoneId: 'Africa/Kinshasa',
      );

      expect(
        scheduler.scheduled?.id,
        DefaultDailyReminderSyncService.notificationId,
      );
      expect(scheduler.scheduled?.minuteOfDay, 465);
      expect(scheduler.scheduled?.timezoneId, 'Africa/Kinshasa');
      expect(scheduler.scheduled?.payload, '/today');
    },
  );

  test('cancels the stable summary when disabled or denied', () async {
    final scheduler = _Scheduler();
    final service = DefaultDailyReminderSyncService(scheduler);
    final strings = lookupAppLocalizations(const Locale('en'));

    await service.sync(
      preferences: const HabitPreferences(dailyReminderEnabled: true),
      permission: NotificationPermissionStatus.denied,
      strings: strings,
      timezoneId: 'Etc/UTC',
    );
    await service.sync(
      preferences: const HabitPreferences(dailyReminderEnabled: false),
      permission: NotificationPermissionStatus.granted,
      strings: strings,
      timezoneId: 'Etc/UTC',
    );

    expect(scheduler.cancelledIds, [1000001, 1000001]);
    expect(scheduler.scheduled, isNull);
  });
}

final class _Scheduler implements NotificationScheduler {
  final _interactions = StreamController<NotificationInteraction>.broadcast();
  DailyNotificationRequest? scheduled;
  final cancelledIds = <int>[];

  @override
  Stream<NotificationInteraction> get interactions => _interactions.stream;

  @override
  Future<void> initialize(NotificationActionLabels labels) async {}

  @override
  Future<void> scheduleDaily(DailyNotificationRequest request) async {
    scheduled = request;
  }

  @override
  Future<void> snooze(DailyNotificationRequest request) async {}

  @override
  Future<void> cancel(int notificationId) async {
    cancelledIds.add(notificationId);
  }
}

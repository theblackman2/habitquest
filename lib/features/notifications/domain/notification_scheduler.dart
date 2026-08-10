final class NotificationActionLabels {
  const NotificationActionLabels({
    required this.complete,
    required this.snooze,
    required this.open,
  });

  final String complete;
  final String snooze;
  final String open;
}

final class DailyNotificationRequest {
  const DailyNotificationRequest({
    required this.id,
    required this.title,
    required this.body,
    required this.channelName,
    required this.channelDescription,
    required this.minuteOfDay,
    required this.timezoneId,
    required this.payload,
    this.habitId,
    this.snoozeMinutes = 10,
  }) : assert(minuteOfDay >= 0 && minuteOfDay < 24 * 60),
       assert(snoozeMinutes > 0);

  final int id;
  final String title;
  final String body;
  final String channelName;
  final String channelDescription;
  final int minuteOfDay;
  final String timezoneId;
  final String payload;
  final String? habitId;
  final int snoozeMinutes;
}

enum NotificationAction { complete, snooze, open }

final class NotificationInteraction {
  const NotificationInteraction({required this.action, required this.request});

  final NotificationAction action;
  final DailyNotificationRequest request;
}

abstract interface class NotificationScheduler {
  Stream<NotificationInteraction> get interactions;

  Future<void> initialize(NotificationActionLabels labels);

  Future<void> scheduleDaily(DailyNotificationRequest request);

  Future<void> snooze(DailyNotificationRequest request);

  Future<void> cancel(int notificationId);
}

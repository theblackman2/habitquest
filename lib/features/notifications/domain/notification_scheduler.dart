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
  }) : assert(minuteOfDay >= 0 && minuteOfDay < 24 * 60);

  final int id;
  final String title;
  final String body;
  final String channelName;
  final String channelDescription;
  final int minuteOfDay;
  final String timezoneId;
  final String payload;
}

abstract interface class NotificationScheduler {
  Future<void> initialize();

  Future<void> scheduleDaily(DailyNotificationRequest request);

  Future<void> cancel(int notificationId);
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../../../core/time/app_clock.dart';
import '../domain/notification_scheduler.dart';

abstract interface class NotificationPlatformGateway {
  Future<void> initialize();

  Future<void> scheduleDaily({
    required DailyNotificationRequest request,
    required DateTime scheduledAtUtc,
  });

  Future<void> cancel(int notificationId);
}

abstract interface class DeviceTimezoneResolver {
  Future<void> initialize();

  String resolve(String timezoneId);
}

final class SystemDeviceTimezoneResolver implements DeviceTimezoneResolver {
  String _deviceTimezone = 'Etc/UTC';

  @override
  Future<void> initialize() async {
    timezone_data.initializeTimeZones();
    try {
      final information = await FlutterTimezone.getLocalTimezone();
      _deviceTimezone = _validated(information.identifier);
    } on MissingPluginException {
      _deviceTimezone = 'Etc/UTC';
    } on PlatformException {
      _deviceTimezone = 'Etc/UTC';
    }
    timezone.setLocalLocation(timezone.getLocation(_deviceTimezone));
  }

  @override
  String resolve(String timezoneId) => _validated(timezoneId);

  String _validated(String value) {
    try {
      timezone.getLocation(value);
      return value;
    } on timezone.LocationNotFoundException {
      return _deviceTimezone;
    }
  }
}

final class TimezoneNotificationScheduler implements NotificationScheduler {
  const TimezoneNotificationScheduler({
    required this.gateway,
    required this.timezones,
    required this.clock,
  });

  final NotificationPlatformGateway gateway;
  final DeviceTimezoneResolver timezones;
  final AppClock clock;

  @override
  Future<void> initialize() async {
    await timezones.initialize();
    await gateway.initialize();
  }

  @override
  Future<void> scheduleDaily(DailyNotificationRequest request) {
    final timezoneId = timezones.resolve(request.timezoneId);
    final location = timezone.getLocation(timezoneId);
    final scheduledAt = nextDailyOccurrence(
      nowUtc: clock.nowUtc(),
      location: location,
      minuteOfDay: request.minuteOfDay,
    );
    return gateway.scheduleDaily(
      request: DailyNotificationRequest(
        id: request.id,
        title: request.title,
        body: request.body,
        channelName: request.channelName,
        channelDescription: request.channelDescription,
        minuteOfDay: request.minuteOfDay,
        timezoneId: timezoneId,
        payload: request.payload,
      ),
      scheduledAtUtc: scheduledAt.toUtc(),
    );
  }

  @override
  Future<void> cancel(int notificationId) => gateway.cancel(notificationId);

  @visibleForTesting
  static timezone.TZDateTime nextDailyOccurrence({
    required DateTime nowUtc,
    required timezone.Location location,
    required int minuteOfDay,
  }) {
    final now = timezone.TZDateTime.from(nowUtc, location);
    var scheduled = timezone.TZDateTime(
      location,
      now.year,
      now.month,
      now.day,
      minuteOfDay ~/ 60,
      minuteOfDay % 60,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = timezone.TZDateTime(
        location,
        now.year,
        now.month,
        now.day + 1,
        minuteOfDay ~/ 60,
        minuteOfDay % 60,
      );
    }
    return scheduled;
  }
}

final class FlutterLocalNotificationGateway
    implements NotificationPlatformGateway {
  FlutterLocalNotificationGateway({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  @override
  Future<void> initialize() async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
    } on MissingPluginException {
      // Device notifications are optional; the rest of the app remains usable.
    } on PlatformException {
      // Native initialization can be retried when scheduling is configured.
    }
  }

  @override
  Future<void> scheduleDaily({
    required DailyNotificationRequest request,
    required DateTime scheduledAtUtc,
  }) async {
    final location = timezone.getLocation(request.timezoneId);
    await _plugin.zonedSchedule(
      id: request.id,
      title: request.title,
      body: request.body,
      scheduledDate: timezone.TZDateTime.from(scheduledAtUtc, location),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'habit_reminders',
          request.channelName,
          channelDescription: request.channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(
          threadIdentifier: 'habit_reminders',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: request.payload,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel(int notificationId) => _plugin.cancel(id: notificationId);
}

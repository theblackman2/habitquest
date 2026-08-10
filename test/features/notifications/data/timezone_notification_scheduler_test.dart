import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/time/app_clock.dart';
import 'package:habitquest/features/notifications/data/timezone_notification_scheduler.dart';
import 'package:habitquest/features/notifications/domain/notification_scheduler.dart';
import 'package:timezone/data/latest_all.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

void main() {
  setUpAll(timezone_data.initializeTimeZones);

  test(
    'schedules the next local wall-clock occurrence in its IANA zone',
    () async {
      final gateway = _Gateway();
      final scheduler = TimezoneNotificationScheduler(
        gateway: gateway,
        timezones: _Timezones(),
        clock: FixedAppClock(DateTime.utc(2026, 8, 10, 16)),
      );
      await scheduler.initialize();
      await scheduler.scheduleDaily(_request(minuteOfDay: 9 * 60));

      expect(gateway.initialized, isTrue);
      expect(gateway.request?.timezoneId, 'Africa/Kinshasa');
      final local = timezone.TZDateTime.from(
        gateway.scheduledAtUtc!,
        timezone.getLocation('Africa/Kinshasa'),
      );
      expect(
        (local.year, local.month, local.day, local.hour),
        (2026, 8, 11, 9),
      );
    },
  );

  test('normalizes a nonexistent DST wall time to a future instant', () {
    final location = timezone.getLocation('America/New_York');
    final value = TimezoneNotificationScheduler.nextDailyOccurrence(
      nowUtc: DateTime.utc(2026, 3, 8, 6, 30),
      location: location,
      minuteOfDay: (2 * 60) + 30,
    );

    expect(
      value.isAfter(
        timezone.TZDateTime.from(DateTime.utc(2026, 3, 8, 6, 30), location),
      ),
      isTrue,
    );
    expect(value.day, 8);
    expect(value.hour, 3);
  });

  test(
    'falls back to the resolved device zone and cancels by stable id',
    () async {
      final gateway = _Gateway();
      final scheduler = TimezoneNotificationScheduler(
        gateway: gateway,
        timezones: _Timezones(),
        clock: FixedAppClock(DateTime.utc(2026, 8, 10, 8)),
      );
      await scheduler.initialize();
      await scheduler.scheduleDaily(
        _request(minuteOfDay: 20 * 60, timezoneId: 'Invalid/Zone'),
      );
      await scheduler.cancel(42);

      expect(gateway.request?.timezoneId, 'Africa/Kinshasa');
      expect(gateway.cancelledId, 42);
    },
  );
}

DailyNotificationRequest _request({
  required int minuteOfDay,
  String timezoneId = 'Africa/Kinshasa',
}) {
  return DailyNotificationRequest(
    id: 42,
    title: 'Read',
    body: 'Time for your habit',
    channelName: 'Habit reminders',
    channelDescription: 'Scheduled habit reminders',
    minuteOfDay: minuteOfDay,
    timezoneId: timezoneId,
    payload: '/habit/read',
  );
}

final class _Timezones implements DeviceTimezoneResolver {
  @override
  Future<void> initialize() async {}

  @override
  String resolve(String timezoneId) {
    try {
      timezone.getLocation(timezoneId);
      return timezoneId;
    } on timezone.LocationNotFoundException {
      return 'Africa/Kinshasa';
    }
  }
}

final class _Gateway implements NotificationPlatformGateway {
  bool initialized = false;
  DailyNotificationRequest? request;
  DateTime? scheduledAtUtc;
  int? cancelledId;

  @override
  Future<void> initialize() async => initialized = true;

  @override
  Future<void> scheduleDaily({
    required DailyNotificationRequest request,
    required DateTime scheduledAtUtc,
  }) async {
    this.request = request;
    this.scheduledAtUtc = scheduledAtUtc;
  }

  @override
  Future<void> cancel(int notificationId) async => cancelledId = notificationId;
}

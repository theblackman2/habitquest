import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/app_clock.dart';
import '../data/timezone_notification_scheduler.dart';
import '../domain/notification_scheduler.dart';

final notificationPlatformGatewayProvider =
    Provider<NotificationPlatformGateway>(
      (ref) => FlutterLocalNotificationGateway(),
    );

final deviceTimezoneResolverProvider = Provider<DeviceTimezoneResolver>(
  (ref) => SystemDeviceTimezoneResolver(),
);

final notificationSchedulerProvider = Provider<NotificationScheduler>(
  (ref) => TimezoneNotificationScheduler(
    gateway: ref.watch(notificationPlatformGatewayProvider),
    timezones: ref.watch(deviceTimezoneResolverProvider),
    clock: ref.watch(appClockProvider),
  ),
);

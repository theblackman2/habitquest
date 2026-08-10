import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../../../core/time/app_clock.dart';
import '../domain/notification_scheduler.dart';

abstract interface class NotificationPlatformGateway {
  Stream<NotificationInteraction> get interactions;

  Future<void> initialize(NotificationActionLabels labels);

  Future<void> scheduleDaily({
    required DailyNotificationRequest request,
    required DateTime scheduledAtUtc,
  });

  Future<void> scheduleOneOff({
    required DailyNotificationRequest request,
    required DateTime scheduledAtUtc,
  });

  Future<void> cancel(int notificationId);

  void dispose();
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
  Stream<NotificationInteraction> get interactions => gateway.interactions;

  @override
  Future<void> initialize(NotificationActionLabels labels) async {
    await timezones.initialize();
    await gateway.initialize(labels);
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
        habitId: request.habitId,
        snoozeMinutes: request.snoozeMinutes,
      ),
      scheduledAtUtc: scheduledAt.toUtc(),
    );
  }

  @override
  Future<void> snooze(DailyNotificationRequest request) {
    final timezoneId = timezones.resolve(request.timezoneId);
    return gateway.scheduleOneOff(
      request: DailyNotificationRequest(
        id: request.id,
        title: request.title,
        body: request.body,
        channelName: request.channelName,
        channelDescription: request.channelDescription,
        minuteOfDay: request.minuteOfDay,
        timezoneId: timezoneId,
        payload: request.payload,
        habitId: request.habitId,
        snoozeMinutes: request.snoozeMinutes,
      ),
      scheduledAtUtc: clock.nowUtc().add(
        Duration(minutes: request.snoozeMinutes),
      ),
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
  final StreamController<NotificationInteraction> _interactions =
      StreamController<NotificationInteraction>.broadcast();
  NotificationActionLabels? _labels;

  @override
  Stream<NotificationInteraction> get interactions => _interactions.stream;

  @override
  Future<void> initialize(NotificationActionLabels labels) async {
    _labels = labels;
    try {
      await _plugin.initialize(
        settings: InitializationSettings(
          android: const AndroidInitializationSettings('ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
            notificationCategories: _darwinCategories(labels),
          ),
        ),
        onDidReceiveNotificationResponse: _receive,
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if (launch?.didNotificationLaunchApp ?? false) {
        _receive(response);
      }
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
    final labels = _requireLabels();
    final location = timezone.getLocation(request.timezoneId);
    await _plugin.zonedSchedule(
      id: request.id,
      title: request.title,
      body: request.body,
      scheduledDate: timezone.TZDateTime.from(scheduledAtUtc, location),
      notificationDetails: _details(request, labels),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: NotificationPayloadCodec.encode(request),
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> scheduleOneOff({
    required DailyNotificationRequest request,
    required DateTime scheduledAtUtc,
  }) async {
    final labels = _requireLabels();
    final location = timezone.getLocation(request.timezoneId);
    await _plugin.zonedSchedule(
      id: request.id,
      title: request.title,
      body: request.body,
      scheduledDate: timezone.TZDateTime.from(scheduledAtUtc, location),
      notificationDetails: _details(request, labels),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: NotificationPayloadCodec.encode(request),
    );
  }

  @override
  Future<void> cancel(int notificationId) => _plugin.cancel(id: notificationId);

  NotificationDetails _details(
    DailyNotificationRequest request,
    NotificationActionLabels labels,
  ) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'habit_reminders',
        request.channelName,
        channelDescription: request.channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        actions: [
          if (request.habitId != null)
            AndroidNotificationAction(
              NotificationPayloadCodec.completeActionId,
              labels.complete,
              showsUserInterface: true,
            ),
          AndroidNotificationAction(
            NotificationPayloadCodec.snoozeActionId,
            labels.snooze,
            showsUserInterface: true,
          ),
          AndroidNotificationAction(
            NotificationPayloadCodec.openActionId,
            labels.open,
            showsUserInterface: true,
          ),
        ],
      ),
      iOS: DarwinNotificationDetails(
        threadIdentifier: 'habit_reminders',
        categoryIdentifier: request.habitId == null
            ? 'daily_summary'
            : 'habit_reminder',
      ),
    );
  }

  List<DarwinNotificationCategory> _darwinCategories(
    NotificationActionLabels labels,
  ) {
    final snooze = DarwinNotificationAction.plain(
      NotificationPayloadCodec.snoozeActionId,
      labels.snooze,
      options: {DarwinNotificationActionOption.foreground},
    );
    final open = DarwinNotificationAction.plain(
      NotificationPayloadCodec.openActionId,
      labels.open,
      options: {DarwinNotificationActionOption.foreground},
    );
    return [
      DarwinNotificationCategory(
        'habit_reminder',
        actions: [
          DarwinNotificationAction.plain(
            NotificationPayloadCodec.completeActionId,
            labels.complete,
            options: {DarwinNotificationActionOption.foreground},
          ),
          snooze,
          open,
        ],
      ),
      DarwinNotificationCategory('daily_summary', actions: [snooze, open]),
    ];
  }

  NotificationActionLabels _requireLabels() {
    final labels = _labels;
    if (labels == null) {
      throw StateError('Notification gateway not initialized');
    }
    return labels;
  }

  void _receive(NotificationResponse? response) {
    if (response == null) return;
    final request = NotificationPayloadCodec.tryDecode(response.payload);
    if (request == null) return;
    final action = switch (response.actionId) {
      NotificationPayloadCodec.completeActionId => NotificationAction.complete,
      NotificationPayloadCodec.snoozeActionId => NotificationAction.snooze,
      _ => NotificationAction.open,
    };
    _interactions.add(
      NotificationInteraction(action: action, request: request),
    );
  }

  @override
  void dispose() => _interactions.close();
}

final class NotificationPayloadCodec {
  static const completeActionId = 'habitquest.complete';
  static const snoozeActionId = 'habitquest.snooze';
  static const openActionId = 'habitquest.open';

  static String encode(DailyNotificationRequest request) => jsonEncode({
    'version': 1,
    'id': request.id,
    'title': request.title,
    'body': request.body,
    'channelName': request.channelName,
    'channelDescription': request.channelDescription,
    'minuteOfDay': request.minuteOfDay,
    'timezoneId': request.timezoneId,
    'route': request.payload,
    'habitId': request.habitId,
    'snoozeMinutes': request.snoozeMinutes,
  });

  static DailyNotificationRequest? tryDecode(String? payload) {
    if (payload == null) return null;
    try {
      final value = jsonDecode(payload);
      if (value is! Map<String, dynamic> || value['version'] != 1) {
        return null;
      }
      return DailyNotificationRequest(
        id: value['id'] as int,
        title: value['title'] as String,
        body: value['body'] as String,
        channelName: value['channelName'] as String,
        channelDescription: value['channelDescription'] as String,
        minuteOfDay: value['minuteOfDay'] as int,
        timezoneId: value['timezoneId'] as String,
        payload: value['route'] as String,
        habitId: value['habitId'] as String?,
        snoozeMinutes: value['snoozeMinutes'] as int,
      );
    } on Object {
      return null;
    }
  }
}

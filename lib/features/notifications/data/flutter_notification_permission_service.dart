import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/notification_permission_service.dart';

abstract interface class NotificationPermissionGateway {
  Future<bool?> isGranted();

  Future<bool?> request();

  Future<bool?> openSettings();
}

abstract interface class NotificationPermissionHistory {
  Future<bool> wasRequested();

  Future<void> markRequested();
}

final class SharedPreferencesNotificationPermissionHistory
    implements NotificationPermissionHistory {
  static const _requestedKey = 'notification_permission_requested';

  @override
  Future<bool> wasRequested() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_requestedKey) ?? false;
  }

  @override
  Future<void> markRequested() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_requestedKey, true);
  }
}

final class FlutterNotificationPermissionGateway
    implements NotificationPermissionGateway {
  FlutterNotificationPermissionGateway({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  @override
  Future<bool?> isGranted() async {
    try {
      if (kIsWeb) return null;
      return switch (defaultTargetPlatform) {
        TargetPlatform.android =>
          await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled(),
        TargetPlatform.iOS =>
          (await _plugin
                  .resolvePlatformSpecificImplementation<
                    IOSFlutterLocalNotificationsPlugin
                  >()
                  ?.checkPermissions())
              ?.isEnabled,
        _ => null,
      };
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<bool?> request() async {
    try {
      if (kIsWeb) return null;
      return switch (defaultTargetPlatform) {
        TargetPlatform.android =>
          await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission(),
        TargetPlatform.iOS =>
          await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: true, sound: true),
        _ => null,
      };
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<bool?> openSettings() async {
    try {
      if (kIsWeb) return null;
      return await _plugin.openAppNotificationSettings();
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on UnimplementedError {
      return null;
    }
  }
}

final class DefaultNotificationPermissionService
    implements NotificationPermissionService {
  const DefaultNotificationPermissionService({
    required this.gateway,
    required this.history,
  });

  final NotificationPermissionGateway gateway;
  final NotificationPermissionHistory history;

  @override
  Future<NotificationPermissionStatus> status() async {
    final granted = await gateway.isGranted();
    if (granted == null) return NotificationPermissionStatus.unavailable;
    if (granted) return NotificationPermissionStatus.granted;
    return await history.wasRequested()
        ? NotificationPermissionStatus.denied
        : NotificationPermissionStatus.notRequested;
  }

  @override
  Future<NotificationPermissionStatus> request() async {
    await history.markRequested();
    final granted = await gateway.request();
    if (granted == null) return NotificationPermissionStatus.unavailable;
    return granted
        ? NotificationPermissionStatus.granted
        : NotificationPermissionStatus.denied;
  }

  @override
  Future<bool> openSettings() async => await gateway.openSettings() ?? false;
}

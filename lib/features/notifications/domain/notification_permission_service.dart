enum NotificationPermissionStatus { notRequested, granted, denied, unavailable }

abstract interface class NotificationPermissionService {
  Future<NotificationPermissionStatus> status();

  Future<NotificationPermissionStatus> request();

  Future<bool> openSettings();
}

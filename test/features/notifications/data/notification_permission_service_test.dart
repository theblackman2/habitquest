import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/notifications/data/flutter_notification_permission_service.dart';
import 'package:habitquest/features/notifications/domain/notification_permission_service.dart';

void main() {
  test('distinguishes first request from a previous denial', () async {
    final gateway = _Gateway(granted: false);
    final history = _History();
    final service = DefaultNotificationPermissionService(
      gateway: gateway,
      history: history,
    );

    expect(await service.status(), NotificationPermissionStatus.notRequested);
    history.requested = true;
    expect(await service.status(), NotificationPermissionStatus.denied);
  });

  test(
    'persists the request attempt and reports the platform result',
    () async {
      final gateway = _Gateway(granted: false, requestResult: true);
      final history = _History();
      final service = DefaultNotificationPermissionService(
        gateway: gateway,
        history: history,
      );

      expect(await service.request(), NotificationPermissionStatus.granted);
      expect(history.requested, isTrue);
    },
  );

  test('maps missing platform support to unavailable', () async {
    final service = DefaultNotificationPermissionService(
      gateway: _Gateway(granted: null, requestResult: null),
      history: _History(),
    );

    expect(await service.status(), NotificationPermissionStatus.unavailable);
    expect(await service.request(), NotificationPermissionStatus.unavailable);
  });

  test('delegates device settings recovery', () async {
    final gateway = _Gateway(granted: false, openedSettings: true);
    final service = DefaultNotificationPermissionService(
      gateway: gateway,
      history: _History(),
    );

    expect(await service.openSettings(), isTrue);
    expect(gateway.settingsCalls, 1);
  });
}

final class _Gateway implements NotificationPermissionGateway {
  _Gateway({
    required this.granted,
    this.requestResult = false,
    this.openedSettings = false,
  });

  bool? granted;
  final bool? requestResult;
  final bool? openedSettings;
  int settingsCalls = 0;

  @override
  Future<bool?> isGranted() async => granted;

  @override
  Future<bool?> request() async => requestResult;

  @override
  Future<bool?> openSettings() async {
    settingsCalls += 1;
    return openedSettings;
  }
}

final class _History implements NotificationPermissionHistory {
  bool requested = false;

  @override
  Future<bool> wasRequested() async => requested;

  @override
  Future<void> markRequested() async => requested = true;
}

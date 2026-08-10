import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/flutter_notification_permission_service.dart';
import '../domain/notification_permission_service.dart';

final notificationPermissionGatewayProvider =
    Provider<NotificationPermissionGateway>(
      (ref) => FlutterNotificationPermissionGateway(),
    );

final notificationPermissionHistoryProvider =
    Provider<NotificationPermissionHistory>(
      (ref) => SharedPreferencesNotificationPermissionHistory(),
    );

final notificationPermissionServiceProvider =
    Provider<NotificationPermissionService>(
      (ref) => DefaultNotificationPermissionService(
        gateway: ref.watch(notificationPermissionGatewayProvider),
        history: ref.watch(notificationPermissionHistoryProvider),
      ),
    );

final notificationPermissionControllerProvider =
    AsyncNotifierProvider<
      NotificationPermissionController,
      NotificationPermissionStatus
    >(NotificationPermissionController.new);

final class NotificationPermissionController
    extends AsyncNotifier<NotificationPermissionStatus> {
  @override
  Future<NotificationPermissionStatus> build() {
    return ref.watch(notificationPermissionServiceProvider).status();
  }

  Future<void> request() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      ref.read(notificationPermissionServiceProvider).request,
    );
  }

  Future<bool> openSettings() async {
    return ref.read(notificationPermissionServiceProvider).openSettings();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(
      ref.read(notificationPermissionServiceProvider).status,
    );
  }
}

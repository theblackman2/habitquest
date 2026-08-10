import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/reference_data_seeder.dart';
import '../features/settings/application/habit_preferences_controller.dart';
import '../features/notifications/application/notification_providers.dart';
import '../features/notifications/domain/notification_scheduler.dart';
import 'localization/locale_controller.dart';
import 'theme/theme_controller.dart';

/// Initializes application services before the first product screen appears.
abstract interface class AppInitializer {
  Future<void> initialize();
}

final class DefaultAppInitializer implements AppInitializer {
  const DefaultAppInitializer(this.notifications);

  final NotificationScheduler notifications;

  @override
  Future<void> initialize() => notifications.initialize();
}

final appInitializerProvider = Provider<AppInitializer>(
  (ref) => DefaultAppInitializer(ref.watch(notificationSchedulerProvider)),
);

final appInitializationProvider = FutureProvider<void>((ref) async {
  await Future.wait([
    ref.watch(localeControllerProvider.future),
    ref.watch(themeControllerProvider.future),
    ref.watch(referenceDataInitializationProvider.future),
    ref.watch(habitPreferencesControllerProvider.future),
  ]);
  await ref.read(appInitializerProvider).initialize();
});

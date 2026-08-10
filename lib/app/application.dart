import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/reference_data_seeder.dart';
import '../features/notifications/application/notification_providers.dart';
import '../features/notifications/domain/notification_scheduler.dart';
import '../features/settings/application/habit_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import 'localization/locale_controller.dart';
import 'theme/theme_controller.dart';

/// Initializes application services before the first product screen appears.
abstract interface class AppInitializer {
  Future<void> initialize();
}

final class DefaultAppInitializer implements AppInitializer {
  const DefaultAppInitializer(this.notifications, this.locale);

  final NotificationScheduler notifications;
  final Locale? locale;

  @override
  Future<void> initialize() {
    final deviceLocale = PlatformDispatcher.instance.locale;
    final requestedLocale = locale ?? deviceLocale;
    final supportedLocale =
        supportedLanguageCodes.contains(requestedLocale.languageCode)
        ? requestedLocale
        : const Locale('en');
    final strings = lookupAppLocalizations(supportedLocale);
    return notifications.initialize(
      NotificationActionLabels(
        complete: strings.notificationActionComplete,
        snooze: strings.notificationActionSnooze,
        open: strings.notificationActionOpen,
      ),
    );
  }
}

final appInitializerProvider = Provider<AppInitializer>(
  (ref) => DefaultAppInitializer(
    ref.watch(notificationSchedulerProvider),
    ref.watch(localeControllerProvider).value,
  ),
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

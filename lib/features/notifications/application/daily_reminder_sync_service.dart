import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as timezone;

import '../../../app/localization/locale_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/application/habit_preferences_controller.dart';
import '../domain/notification_permission_service.dart';
import '../domain/notification_scheduler.dart';
import 'notification_permission_controller.dart';
import 'notification_providers.dart';

abstract interface class DailyReminderSyncService {
  Future<void> sync({
    required HabitPreferences preferences,
    required NotificationPermissionStatus permission,
    required AppLocalizations strings,
    required String timezoneId,
  });
}

final class DefaultDailyReminderSyncService
    implements DailyReminderSyncService {
  const DefaultDailyReminderSyncService(this.notifications);

  static const notificationId = 1000001;

  final NotificationScheduler notifications;

  @override
  Future<void> sync({
    required HabitPreferences preferences,
    required NotificationPermissionStatus permission,
    required AppLocalizations strings,
    required String timezoneId,
  }) async {
    if (!preferences.dailyReminderEnabled ||
        permission != NotificationPermissionStatus.granted) {
      await notifications.cancel(notificationId);
      return;
    }
    await notifications.scheduleDaily(
      DailyNotificationRequest(
        id: notificationId,
        title: strings.dailyReminderNotificationTitle,
        body: strings.dailyReminderNotificationBody,
        channelName: strings.reminderChannelName,
        channelDescription: strings.reminderChannelDescription,
        minuteOfDay: preferences.dailyReminderMinuteOfDay,
        timezoneId: timezoneId,
        payload: '/today',
      ),
    );
  }
}

final dailyReminderSyncServiceProvider = Provider<DailyReminderSyncService>(
  (ref) =>
      DefaultDailyReminderSyncService(ref.watch(notificationSchedulerProvider)),
);

final dailyReminderSyncProvider = FutureProvider<void>((ref) async {
  final preferences = await ref.watch(
    habitPreferencesControllerProvider.future,
  );
  final permission = await ref.watch(
    notificationPermissionControllerProvider.future,
  );
  final locale = await ref.watch(localeControllerProvider.future);
  final deviceLocale = PlatformDispatcher.instance.locale;
  final requestedLocale = locale ?? deviceLocale;
  final supportedLocale =
      supportedLanguageCodes.contains(requestedLocale.languageCode)
      ? requestedLocale
      : const Locale('en');
  await ref
      .read(dailyReminderSyncServiceProvider)
      .sync(
        preferences: preferences,
        permission: permission,
        strings: lookupAppLocalizations(supportedLocale),
        timezoneId: timezone.local.name,
      );
});

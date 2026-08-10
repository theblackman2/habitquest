import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/notifications/application/notification_action_coordinator.dart';
import '../features/notifications/application/daily_reminder_sync_service.dart';
import '../features/notifications/application/notification_providers.dart';
import '../features/widgets/application/widget_sync_providers.dart';
import '../l10n/app_localizations.dart';
import 'application.dart';
import 'localization/locale_controller.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

/// Root widget for the HabitQuest application.
class HabitQuestApp extends ConsumerWidget {
  const HabitQuestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initialization = ref.watch(appInitializationProvider);
    final locale = ref.watch(localeControllerProvider).value;
    final themeSettings =
        ref.watch(themeControllerProvider).value ?? const AppThemeSettings();
    final router = ref.watch(appRouterProvider);
    ref.listen(notificationInteractionsProvider, (_, interaction) {
      interaction.whenData((value) {
        unawaited(() async {
          try {
            final route = await ref
                .read(notificationActionCoordinatorProvider)
                .handle(value);
            if (route != null) router.go(route);
          } catch (_) {
            router.go(value.request.payload);
          }
        }());
      });
    });
    if (initialization.hasValue) {
      ref.watch(dailyReminderSyncProvider);
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        ref.watch(widgetOutboxProcessorProvider);
      }
    }
    final lightTheme = buildAppTheme(
      brightness: Brightness.light,
      accent: themeSettings.accent,
      reducedMotion: themeSettings.reducedMotion,
    );
    final darkTheme = buildAppTheme(
      brightness: Brightness.dark,
      accent: themeSettings.accent,
      reducedMotion: themeSettings.reducedMotion,
    );

    if (initialization.isLoading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: themeSettings.mode,
        home: const _InitializationProgress(),
      );
    }

    if (initialization.hasError) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: themeSettings.mode,
        home: _InitializationError(
          onRetry: () => ref.invalidate(appInitializationProvider),
        ),
      );
    }

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeSettings.mode,
      themeAnimationDuration: themeSettings.reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 300),
    );
  }
}

class _InitializationProgress extends StatelessWidget {
  const _InitializationProgress();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _InitializationError extends StatelessWidget {
  const _InitializationError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(strings.appStartupError),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(strings.tryAgain)),
          ],
        ),
      ),
    );
  }
}

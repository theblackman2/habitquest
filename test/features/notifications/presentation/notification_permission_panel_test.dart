import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/notifications/application/notification_permission_controller.dart';
import 'package:habitquest/features/notifications/domain/notification_permission_service.dart';
import 'package:habitquest/features/notifications/presentation/notification_permission_panel.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('requests permission only after the explicit action', (
    tester,
  ) async {
    final service = _PermissionService(
      NotificationPermissionStatus.notRequested,
    );
    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();

    expect(find.text('Allow notifications'), findsOneWidget);
    expect(service.requestCalls, 0);

    await tester.tap(find.text('Allow notifications'));
    await tester.pumpAndSettle();

    expect(service.requestCalls, 1);
    expect(find.text('Notifications enabled'), findsOneWidget);
  });

  testWidgets('opens device settings after denial', (tester) async {
    final service = _PermissionService(NotificationPermissionStatus.denied);
    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open device settings'));
    await tester.pumpAndSettle();

    expect(service.settingsCalls, 1);
  });

  testWidgets('refreshes permission when the app resumes', (tester) async {
    final service = _PermissionService(NotificationPermissionStatus.denied);
    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();
    expect(find.text('Notifications are off'), findsOneWidget);

    service.current = NotificationPermissionStatus.granted;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Notifications enabled'), findsOneWidget);
  });
}

Widget _app(NotificationPermissionService service) {
  return ProviderScope(
    overrides: [
      notificationPermissionServiceProvider.overrideWithValue(service),
    ],
    child: MaterialApp(
      theme: _theme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: NotificationPermissionPanel()),
    ),
  );
}

final _theme = buildAppTheme(
  brightness: Brightness.light,
  accent: HabitQuestAccent.violet,
  reducedMotion: false,
);

final class _PermissionService implements NotificationPermissionService {
  _PermissionService(this.current);

  NotificationPermissionStatus current;
  int requestCalls = 0;
  int settingsCalls = 0;

  @override
  Future<NotificationPermissionStatus> status() async => current;

  @override
  Future<NotificationPermissionStatus> request() async {
    requestCalls += 1;
    current = NotificationPermissionStatus.granted;
    return current;
  }

  @override
  Future<bool> openSettings() async {
    settingsCalls += 1;
    return true;
  }
}

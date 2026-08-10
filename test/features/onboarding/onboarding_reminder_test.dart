import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/onboarding/presentation/onboarding_reminder_screen.dart';
import 'package:habitquest/features/notifications/application/notification_permission_controller.dart';
import 'package:habitquest/features/notifications/domain/notification_permission_service.dart';
import 'package:habitquest/features/settings/application/habit_preferences_controller.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'stores an optional daily reminder without requesting permission',
    (tester) async {
      final repository = _MemoryHabitPreferencesRepository();
      var continued = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            habitPreferencesRepositoryProvider.overrideWithValue(repository),
            notificationPermissionServiceProvider.overrideWithValue(
              _PermissionService(),
            ),
          ],
          child: _testApp(
            OnboardingReminderScreen(onContinue: () => continued = true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('You stay in control'), findsOneWidget);
      expect(
        find.textContaining('permission is requested only'),
        findsOneWidget,
      );

      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();

      expect(repository.saved?.dailyReminderEnabled, isTrue);
      expect(repository.saved?.dailyReminderMinuteOfDay, 20 * 60);
      expect(find.text('8:00 PM'), findsOneWidget);

      await tester.fling(find.byType(ListView), const Offset(0, -1000), 1000);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      expect(continued, isTrue);
    },
  );

  test('reminder changes preserve the selected week start', () async {
    final repository = _MemoryHabitPreferencesRepository(
      initial: const HabitPreferences(weekStart: WeekStart.sunday),
    );
    final container = ProviderContainer(
      overrides: [
        habitPreferencesRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container.read(habitPreferencesControllerProvider.future);
    await container
        .read(habitPreferencesControllerProvider.notifier)
        .setDailyReminder(enabled: true, minuteOfDay: 7 * 60 + 30);

    expect(repository.saved?.weekStart, WeekStart.sunday);
    expect(repository.saved?.dailyReminderMinuteOfDay, 450);
  });
}

final class _PermissionService implements NotificationPermissionService {
  @override
  Future<NotificationPermissionStatus> status() async =>
      NotificationPermissionStatus.notRequested;

  @override
  Future<NotificationPermissionStatus> request() async =>
      NotificationPermissionStatus.granted;

  @override
  Future<bool> openSettings() async => true;
}

Widget _testApp(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(
      brightness: Brightness.light,
      accent: HabitQuestAccent.violet,
      reducedMotion: false,
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

final class _MemoryHabitPreferencesRepository
    implements HabitPreferencesRepository {
  _MemoryHabitPreferencesRepository({this.initial = const HabitPreferences()});

  final HabitPreferences initial;
  HabitPreferences? saved;

  @override
  Future<HabitPreferences> load() async => initial;

  @override
  Future<void> save(HabitPreferences preferences) async {
    saved = preferences;
  }
}

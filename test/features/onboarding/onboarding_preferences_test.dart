import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/app.dart';
import 'package:habitquest/app/application.dart';
import 'package:habitquest/app/localization/locale_controller.dart';
import 'package:habitquest/app/router.dart';
import 'package:habitquest/app/theme/theme_controller.dart';
import 'package:habitquest/core/database/reference_data_seeder.dart';
import 'package:habitquest/features/settings/application/habit_preferences_controller.dart';
import 'package:habitquest/features/widgets/application/widget_sync_providers.dart';

void main() {
  testWidgets('applies and persists onboarding personalization choices', (
    tester,
  ) async {
    final localeRepository = _MemoryLocaleRepository();
    final themeRepository = _MemoryThemeRepository();
    final habitRepository = _MemoryHabitPreferencesRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          referenceDataInitializationProvider.overrideWith((ref) async {}),
          pendingWidgetSyncCountProvider.overrideWith((ref) => Stream.value(0)),
          appInitializerProvider.overrideWithValue(_NoopInitializer()),
          appRouterProvider.overrideWith((ref) {
            final router = createAppRouter(
              initialLocation: '/onboarding/preferences',
            );
            ref.onDispose(router.dispose);
            return router;
          }),
          localeRepositoryProvider.overrideWithValue(localeRepository),
          themeSettingsRepositoryProvider.overrideWithValue(themeRepository),
          habitPreferencesRepositoryProvider.overrideWithValue(habitRepository),
        ],
        child: const HabitQuestApp(),
      ),
    );
    await _pumpAsyncState(tester);

    expect(find.text('Make HabitQuest yours'), findsOneWidget);

    await tester.tap(find.text('French'));
    await _pumpAsyncState(tester);
    expect(localeRepository.saved, const Locale('fr'));
    expect(find.text('Personnalisez HabitQuest'), findsOneWidget);

    await tester.ensureVisible(find.text('Sombre'));
    await tester.tap(find.text('Sombre'));
    await _pumpAsyncState(tester);
    expect(themeRepository.saved?.mode, ThemeMode.dark);
    final darkContext = tester.element(find.text('Personnalisez HabitQuest'));
    expect(Theme.of(darkContext).brightness, Brightness.dark);

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pump();
    await tester.tap(find.text('Dimanche'));
    await _pumpAsyncState(tester);
    expect(habitRepository.saved?.weekStart, WeekStart.sunday);
  });

  test(
    'week-start controller restores its previous state after a failed save',
    () async {
      final repository = _FailingHabitPreferencesRepository();
      final container = ProviderContainer(
        overrides: [
          habitPreferencesRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(habitPreferencesControllerProvider.future);
      await expectLater(
        container
            .read(habitPreferencesControllerProvider.notifier)
            .setWeekStart(WeekStart.sunday),
        throwsStateError,
      );

      expect(
        container.read(habitPreferencesControllerProvider).value?.weekStart,
        WeekStart.monday,
      );
    },
  );
}

final class _NoopInitializer implements AppInitializer {
  @override
  Future<void> initialize() async {}
}

Future<void> _pumpAsyncState(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump();
}

final class _MemoryLocaleRepository implements LocaleRepository {
  Locale? saved;

  @override
  Future<Locale?> load() async => null;

  @override
  Future<void> save(Locale? locale) async {
    saved = locale;
  }
}

final class _MemoryThemeRepository implements ThemeSettingsRepository {
  AppThemeSettings? saved;

  @override
  Future<AppThemeSettings> load() async => const AppThemeSettings();

  @override
  Future<void> save(AppThemeSettings settings) async {
    saved = settings;
  }
}

final class _MemoryHabitPreferencesRepository
    implements HabitPreferencesRepository {
  HabitPreferences? saved;

  @override
  Future<HabitPreferences> load() async => const HabitPreferences();

  @override
  Future<void> save(HabitPreferences preferences) async {
    saved = preferences;
  }
}

final class _FailingHabitPreferencesRepository
    implements HabitPreferencesRepository {
  @override
  Future<HabitPreferences> load() async => const HabitPreferences();

  @override
  Future<void> save(HabitPreferences preferences) async {
    throw StateError('simulated persistence failure');
  }
}

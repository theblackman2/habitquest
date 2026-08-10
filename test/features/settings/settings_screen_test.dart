import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/localization/locale_controller.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/app/theme/theme_controller.dart';
import 'package:habitquest/features/settings/application/habit_preferences_controller.dart';
import 'package:habitquest/features/settings/presentation/settings_screen.dart';
import 'package:habitquest/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('historical editing defaults to the last seven days', () {
    expect(
      const HabitPreferences().historicalEditingWindow,
      HistoricalEditingWindow.lastSevenDays,
    );
  });

  test('historical editing policy persists across repository loads', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = SharedPreferencesHabitPreferencesRepository();

    expect(
      (await repository.load()).historicalEditingWindow,
      HistoricalEditingWindow.lastSevenDays,
    );
    await repository.save(
      const HabitPreferences(
        historicalEditingWindow: HistoricalEditingWindow.allHistory,
        hapticsEnabled: false,
        soundEnabled: false,
      ),
    );

    final loaded = await repository.load();
    expect(loaded.historicalEditingWindow, HistoricalEditingWindow.allHistory);
    expect(loaded.hapticsEnabled, isFalse);
    expect(loaded.soundEnabled, isFalse);
  });

  testWidgets('changes and persists the historical editing window', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final habitRepository = _MemoryHabitPreferencesRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localeRepositoryProvider.overrideWithValue(_MemoryLocaleRepository()),
          themeSettingsRepositoryProvider.overrideWithValue(
            _MemoryThemeRepository(),
          ),
          habitPreferencesRepositoryProvider.overrideWithValue(habitRepository),
        ],
        child: MaterialApp(
          theme: buildAppTheme(
            brightness: Brightness.light,
            accent: HabitQuestAccent.violet,
            reducedMotion: false,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('haptics-setting')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('haptics-setting')));
    await tester.pumpAndSettle();
    expect(habitRepository.saved?.hapticsEnabled, isFalse);
    await tester.scrollUntilVisible(
      find.byKey(const Key('historical-editing-window')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days'), findsOneWidget);

    await tester.tap(find.text('Last 7 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Do not allow').last);
    await tester.pumpAndSettle();

    expect(
      habitRepository.saved?.historicalEditingWindow,
      HistoricalEditingWindow.disabled,
    );
  });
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

final class _MemoryLocaleRepository implements LocaleRepository {
  @override
  Future<Locale?> load() async => null;

  @override
  Future<void> save(Locale? locale) async {}
}

final class _MemoryThemeRepository implements ThemeSettingsRepository {
  @override
  Future<AppThemeSettings> load() async => const AppThemeSettings();

  @override
  Future<void> save(AppThemeSettings settings) async {}
}

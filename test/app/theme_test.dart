import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/app.dart';
import 'package:habitquest/app/application.dart';
import 'package:habitquest/app/router.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/app/theme/theme_controller.dart';
import 'package:habitquest/core/database/reference_data_seeder.dart';
import 'package:habitquest/features/widgets/application/widget_sync_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('applies persisted dark, accent, and reduced-motion settings', (
    tester,
  ) async {
    const settings = AppThemeSettings(
      mode: ThemeMode.dark,
      accent: HabitQuestAccent.teal,
      reducedMotion: true,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          referenceDataInitializationProvider.overrideWith((ref) async {}),
          pendingWidgetSyncCountProvider.overrideWith((ref) => Stream.value(0)),
          appInitializerProvider.overrideWithValue(_NoopInitializer()),
          appRouterProvider.overrideWith((ref) {
            final router = createAppRouter();
            ref.onDispose(router.dispose);
            return router;
          }),
          themeSettingsRepositoryProvider.overrideWithValue(
            _MemoryThemeRepository(settings),
          ),
        ],
        child: const HabitQuestApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    final context = tester.element(find.text('Today').first);
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(Theme.of(context).scaffoldBackgroundColor, const Color(0xFF121318));
    expect(Theme.of(context).colorScheme.primary, isNotNull);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeAnimationDuration, Duration.zero);
  });

  test('persists updated appearance preferences', () async {
    final repository = _MemoryThemeRepository(const AppThemeSettings());
    final container = ProviderContainer(
      overrides: [
        themeSettingsRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container.read(themeControllerProvider.future);
    const updated = AppThemeSettings(
      mode: ThemeMode.light,
      accent: HabitQuestAccent.orange,
      reducedMotion: true,
    );
    await container.read(themeControllerProvider.notifier).setSettings(updated);

    expect(repository.savedSettings, updated);
    expect(container.read(themeControllerProvider).value, updated);
  });
}

final class _NoopInitializer implements AppInitializer {
  @override
  Future<void> initialize() async {}
}

final class _MemoryThemeRepository implements ThemeSettingsRepository {
  _MemoryThemeRepository(this._initialSettings);

  final AppThemeSettings _initialSettings;
  AppThemeSettings? savedSettings;

  @override
  Future<AppThemeSettings> load() async => _initialSettings;

  @override
  Future<void> save(AppThemeSettings settings) async {
    savedSettings = settings;
  }
}

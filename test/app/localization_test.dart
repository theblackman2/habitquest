import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/app.dart';
import 'package:habitquest/app/application.dart';
import 'package:habitquest/app/localization/locale_controller.dart';
import 'package:habitquest/app/router.dart';
import 'package:habitquest/core/database/reference_data_seeder.dart';
import 'package:habitquest/features/widgets/application/widget_sync_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('renders the navigation shell in persisted French', (
    tester,
  ) async {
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
          localeRepositoryProvider.overrideWithValue(
            _MemoryLocaleRepository(const Locale('fr')),
          ),
        ],
        child: const HabitQuestApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(find.text('Aujourd’hui'), findsWidgets);
    expect(find.text('Calendrier'), findsOneWidget);
    expect(find.text('Progrès'), findsOneWidget);
  });

  test('persists an explicit locale selection', () async {
    final repository = _MemoryLocaleRepository(null);
    final container = ProviderContainer(
      overrides: [localeRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await container.read(localeControllerProvider.future);
    await container
        .read(localeControllerProvider.notifier)
        .setLocale(const Locale('fr'));

    expect(repository.savedLocale, const Locale('fr'));
    expect(container.read(localeControllerProvider).value, const Locale('fr'));
  });
}

final class _NoopInitializer implements AppInitializer {
  @override
  Future<void> initialize() async {}
}

final class _MemoryLocaleRepository implements LocaleRepository {
  _MemoryLocaleRepository(this._initialLocale);

  final Locale? _initialLocale;
  Locale? savedLocale;

  @override
  Future<Locale?> load() async => _initialLocale;

  @override
  Future<void> save(Locale? locale) async {
    savedLocale = locale;
  }
}

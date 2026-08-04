import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import 'localization/locale_controller.dart';
import 'theme/theme_controller.dart';

/// Initializes application services before the first product screen appears.
abstract interface class AppInitializer {
  Future<void> initialize();
}

final class DefaultAppInitializer implements AppInitializer {
  const DefaultAppInitializer();

  @override
  Future<void> initialize() async {}
}

final appInitializerProvider = Provider<AppInitializer>(
  (ref) => const DefaultAppInitializer(),
);

final appInitializationProvider = FutureProvider<void>((ref) async {
  await Future.wait([
    ref.watch(localeControllerProvider.future),
    ref.watch(themeControllerProvider.future),
    ref.watch(databaseInitializationProvider.future),
  ]);
  await ref.read(appInitializerProvider).initialize();
});

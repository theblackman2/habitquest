import 'package:flutter_riverpod/flutter_riverpod.dart';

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

final appInitializationProvider = FutureProvider<void>(
  (ref) => ref.read(appInitializerProvider).initialize(),
);

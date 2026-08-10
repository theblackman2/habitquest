import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Initializes framework error boundaries before mounting the application.
///
/// Errors are surfaced to the local debug console during development. Release
/// builds intentionally avoid emitting potentially private application data.
Future<void> bootstrap(Widget application) async {
  runGuardedBootstrap(
    initializeBinding: WidgetsFlutterBinding.ensureInitialized,
    configureErrorHandlers: _configureErrorHandlers,
    mountApplication: () => runApp(application),
  );
}

void _configureErrorHandlers() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    _reportError(details.exception, details.stack ?? StackTrace.current);
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    _reportError(error, stackTrace);
    return true;
  };
}

@visibleForTesting
void runGuardedBootstrap({
  required VoidCallback initializeBinding,
  required VoidCallback configureErrorHandlers,
  required VoidCallback mountApplication,
}) {
  runZonedGuarded(() {
    initializeBinding();
    configureErrorHandlers();
    mountApplication();
  }, _reportError);
}

void _reportError(Object error, StackTrace stackTrace) {
  if (kDebugMode) {
    debugPrint('Uncaught application error: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}

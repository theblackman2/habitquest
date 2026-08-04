import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Initializes framework error boundaries before mounting the application.
///
/// Errors are surfaced to the local debug console during development. Release
/// builds intentionally avoid emitting potentially private application data.
Future<void> bootstrap(Widget application) async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    _reportError(details.exception, details.stack ?? StackTrace.current);
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    _reportError(error, stackTrace);
    return true;
  };

  runZonedGuarded(() => runApp(application), _reportError);
}

void _reportError(Object error, StackTrace stackTrace) {
  if (kDebugMode) {
    debugPrint('Uncaught application error: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}

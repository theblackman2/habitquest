import 'dart:async';

import 'package:dayforge/bootstrap.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('initializes Flutter and mounts the app in the same guarded zone', () {
    final callOrder = <String>[];
    late Zone initializationZone;
    late Zone applicationZone;

    runGuardedBootstrap(
      initializeBinding: () {
        callOrder.add('binding');
        initializationZone = Zone.current;
      },
      configureErrorHandlers: () => callOrder.add('errors'),
      mountApplication: () {
        callOrder.add('application');
        applicationZone = Zone.current;
      },
    );

    expect(callOrder, ['binding', 'errors', 'application']);
    expect(identical(initializationZone, applicationZone), isTrue);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/ids/id_generator.dart';
import 'package:habitquest/core/logging/app_logger.dart';
import 'package:habitquest/core/time/app_clock.dart';
import 'package:uuid/uuid.dart';

void main() {
  test('fixed clock returns the same UTC instant', () {
    final clock = FixedAppClock(DateTime.parse('2026-08-04T12:30:00+02:00'));

    expect(clock.nowUtc(), DateTime.parse('2026-08-04T10:30:00Z'));
  });

  test('UUID generator produces distinct version-seven identifiers', () {
    const generator = UuidIdGenerator();
    final first = generator.next();
    final second = generator.next();

    expect(first, isNot(second));
    expect(
      Uuid.isValidUUID(
        fromString: first,
        validationMode: ValidationMode.strictRFC9562,
      ),
      isTrue,
    );
    expect(first.split('-').first.length, 8);
  });

  test('debug logger redacts unapproved metadata and error details', () {
    final messages = <String>[];
    final logger = PrivacySafeDebugLogger(sink: messages.add);

    logger.log(
      LogLevel.error,
      AppLogEvent.backupFailed,
      error: StateError('secret backup content'),
      metadata: {
        'schemaVersion': 1,
        'operation': 'backup',
        'recordId': 'private-habit-id',
        'habitNote': 'private note',
        'password': 'do not log',
      },
    );

    expect(messages.single, contains('[backup_failed]'));
    expect(messages.single, contains('schemaVersion: 1'));
    expect(messages.single, contains('operation: [redacted]'));
    expect(messages.single, contains('recordId: [redacted]'));
    expect(messages.single, contains('habitNote: [redacted]'));
    expect(messages.single, contains('password: [redacted]'));
    expect(messages.single, contains('errorType=StateError'));
    expect(messages.single, isNot(contains('private note')));
    expect(messages.single, isNot(contains('private-habit-id')));
    expect(messages.single, isNot(contains('backup content')));
    expect(messages.single, isNot(contains('do not log')));
    expect(messages.single, isNot(contains('secret backup content')));
  });
}

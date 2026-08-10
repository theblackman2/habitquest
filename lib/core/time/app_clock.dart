import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class AppClock {
  DateTime nowUtc();
}

final class SystemAppClock implements AppClock {
  const SystemAppClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

final class FixedAppClock implements AppClock {
  const FixedAppClock(this.instant);

  final DateTime instant;

  @override
  DateTime nowUtc() => instant.toUtc();
}

final appClockProvider = Provider<AppClock>((ref) => const SystemAppClock());

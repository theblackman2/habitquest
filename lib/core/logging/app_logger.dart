import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum LogLevel { debug, warning, error }

abstract interface class AppLogger {
  void log(
    LogLevel level,
    String event, {
    Object? error,
    Map<String, Object?> metadata = const {},
  });
}

final class PrivacySafeDebugLogger implements AppLogger {
  PrivacySafeDebugLogger({void Function(String)? sink})
    : _sink = sink ?? debugPrint;

  static const _allowedMetadataKeys = {
    'feature',
    'operation',
    'recordId',
    'schemaVersion',
  };

  final void Function(String) _sink;

  @override
  void log(
    LogLevel level,
    String event, {
    Object? error,
    Map<String, Object?> metadata = const {},
  }) {
    final safeMetadata = <String, Object?>{
      for (final entry in metadata.entries)
        entry.key: _allowedMetadataKeys.contains(entry.key)
            ? entry.value
            : '[redacted]',
    };
    final errorType = error == null ? '' : ' errorType=${error.runtimeType}';
    _sink('[HabitQuest][${level.name}][$event] $safeMetadata$errorType');
  }
}

final class NoopAppLogger implements AppLogger {
  const NoopAppLogger();

  @override
  void log(
    LogLevel level,
    String event, {
    Object? error,
    Map<String, Object?> metadata = const {},
  }) {}
}

final appLoggerProvider = Provider<AppLogger>(
  (ref) => kDebugMode ? PrivacySafeDebugLogger() : const NoopAppLogger(),
);

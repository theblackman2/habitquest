import 'dart:convert';

import 'package:crypto/crypto.dart';

final class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.appVersion,
    required this.exportedAtUtc,
    required this.dataSha256,
    required this.recordCounts,
    this.attachmentSha256 = const {},
  });

  static const currentFormatVersion = 1;

  final int formatVersion;
  final String appVersion;
  final DateTime exportedAtUtc;
  final String dataSha256;
  final Map<String, int> recordCounts;
  final Map<String, String> attachmentSha256;

  Map<String, Object> toJson() => {
    'formatVersion': formatVersion,
    'appVersion': appVersion,
    'exportedAtUtc': exportedAtUtc.toUtc().toIso8601String(),
    'dataSha256': dataSha256,
    'recordCounts': _sortedMap(recordCounts),
    'attachmentSha256': _sortedMap(attachmentSha256),
  };

  factory BackupManifest.fromJson(Map<String, Object?> json) {
    return BackupManifest(
      formatVersion: _requiredInt(json, 'formatVersion'),
      appVersion: _requiredString(json, 'appVersion'),
      exportedAtUtc: DateTime.parse(
        _requiredString(json, 'exportedAtUtc'),
      ).toUtc(),
      dataSha256: _requiredString(json, 'dataSha256'),
      recordCounts: _intMap(json['recordCounts']),
      attachmentSha256: _stringMap(json['attachmentSha256']),
    );
  }

  String encode() => jsonEncode(toJson());
}

final class BackupData {
  const BackupData({required this.tables});

  final Map<String, List<Map<String, Object?>>> tables;

  Map<String, Object> toJson() => {
    'tables': _sortedMap({
      for (final entry in tables.entries)
        entry.key: entry.value.map(_canonicalObjectMap).toList(growable: false),
    }),
  };

  factory BackupData.fromJson(Map<String, Object?> json) {
    final value = json['tables'];
    if (value is! Map<String, Object?>) {
      throw const FormatException('Backup tables are missing');
    }
    return BackupData(
      tables: {
        for (final entry in value.entries)
          entry.key: _rows(entry.key, entry.value),
      },
    );
  }

  String encode() => jsonEncode(toJson());

  String get sha256Hex => sha256.convert(utf8.encode(encode())).toString();

  Map<String, int> get recordCounts => {
    for (final entry in tables.entries) entry.key: entry.value.length,
  };
}

Map<String, Object?> _canonicalObjectMap(Map<String, Object?> value) =>
    _sortedMap(value);

Map<String, T> _sortedMap<T>(Map<String, T> source) => Map.fromEntries(
  source.entries.toList()..sort((left, right) => left.key.compareTo(right.key)),
);

String _requiredString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('Invalid $key');
  }
  return value;
}

int _requiredInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! int) {
    throw FormatException('Invalid $key');
  }
  return value;
}

Map<String, int> _intMap(Object? value) {
  if (value is! Map<String, Object?>) {
    throw const FormatException('Invalid record counts');
  }
  return value.map((key, count) {
    if (count is! int || count < 0) {
      throw FormatException('Invalid count: $key');
    }
    return MapEntry(key, count);
  });
}

Map<String, String> _stringMap(Object? value) {
  if (value is! Map<String, Object?>) {
    throw const FormatException('Invalid attachment checksums');
  }
  return value.map((key, checksum) {
    if (checksum is! String || checksum.isEmpty) {
      throw FormatException('Invalid attachment checksum: $key');
    }
    return MapEntry(key, checksum);
  });
}

List<Map<String, Object?>> _rows(String table, Object? value) {
  if (value is! List<Object?>) throw FormatException('Invalid table: $table');
  return value
      .map((row) {
        if (row is! Map<String, Object?>) {
          throw FormatException('Invalid row in table: $table');
        }
        return row;
      })
      .toList(growable: false);
}

import 'package:flutter/services.dart';

import '../domain/widget_snapshot.dart';
import '../domain/widget_sync_service.dart';

final class MethodChannelWidgetSnapshotWriter implements WidgetSnapshotWriter {
  const MethodChannelWidgetSnapshotWriter({
    this.channel = const MethodChannel('com.habitquest.app/widgets'),
  });

  final MethodChannel channel;

  @override
  Future<void> write(WidgetSnapshotBundle snapshot) {
    return channel.invokeMethod<void>('writeSnapshot', {
      'schemaVersion': WidgetSnapshotBundle.schemaVersion,
      'snapshot': snapshot.encode(),
    });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../l10n/app_localizations.dart';
import '../application/backup_providers.dart';
import '../domain/backup_service.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  BackupPreview? _preview;
  BackupArtifact? _selectedArtifact;
  bool _busy = false;

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final strings = AppLocalizations.of(context);
      final artifact = await ref.read(backupServiceProvider).createExport();
      final path = await ref
          .read(backupFileExporterProvider)
          .save(artifact, typeLabel: strings.backupFileTypeLabel);
      if (mounted && path != null) {
        _message(strings.backupSaved);
      }
    } catch (e) {
      debugPrint(e.toString());
      if (mounted) {
        _message(AppLocalizations.of(context).backupReadError);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _inspect() async {
    setState(() => _busy = true);
    try {
      final strings = AppLocalizations.of(context);
      final artifact = await ref
          .read(backupFilePickerProvider)
          .pick(typeLabel: strings.backupFileTypeLabel);
      if (artifact == null) {
        return;
      }
      final preview = ref
          .read(backupInspectorProvider)
          .inspect(fileName: artifact.fileName, bytes: artifact.bytes);
      if (mounted) {
        setState(() {
          _preview = preview;
          _selectedArtifact = artifact;
        });
      }
    } on BackupInspectionException catch (error) {
      if (mounted) {
        final strings = AppLocalizations.of(context);
        _message(
          error.error == BackupInspectionError.unsupportedVersion
              ? strings.backupUnsupportedVersion
              : strings.backupReadError,
        );
      }
    } catch (_) {
      if (mounted) {
        _message(AppLocalizations.of(context).backupReadError);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _restore() async {
    final artifact = _selectedArtifact;
    if (artifact == null) return;
    final strings = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.restoreBackup),
        content: Text(strings.restoreBackupWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.restoreBackup),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(backupImportServiceProvider).replace(artifact);
      if (mounted) _message(strings.backupRestored);
    } catch (_) {
      if (mounted) _message(strings.backupReadError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final preview = _preview;
    return Scaffold(
      appBar: AppBar(title: Text(strings.backupTitle)),
      body: ListView(
        padding: EdgeInsets.all(context.spacing.lg),
        children: [
          Text(strings.backupDescription),
          SizedBox(height: context.spacing.lg),
          FilledButton.icon(
            onPressed: _busy ? null : _export,
            icon: const Icon(Icons.file_upload_outlined),
            label: Text(strings.exportBackup),
          ),
          SizedBox(height: context.spacing.sm),
          OutlinedButton.icon(
            onPressed: _busy ? null : _inspect,
            icon: const Icon(Icons.preview_outlined),
            label: Text(strings.inspectBackup),
          ),
          if (_busy) ...[
            SizedBox(height: context.spacing.lg),
            const LinearProgressIndicator(),
          ],
          if (preview != null) ...[
            SizedBox(height: context.spacing.lg),
            HqCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.backupPreview,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: context.spacing.md),
                  Text(preview.fileName),
                  Text(strings.backupRecords(preview.totalRecords)),
                  Text(
                    DateFormat.yMMMd(
                      Localizations.localeOf(context).toString(),
                    ).add_Hm().format(preview.exportedAtUtc.toLocal()),
                  ),
                  SizedBox(height: context.spacing.sm),
                  Row(
                    children: [
                      Icon(
                        preview.checksumValid
                            ? Icons.verified_rounded
                            : Icons.warning_rounded,
                      ),
                      SizedBox(width: context.spacing.sm),
                      Expanded(
                        child: Text(
                          preview.checksumValid
                              ? strings.backupIntegrityValid
                              : strings.backupIntegrityInvalid,
                        ),
                      ),
                    ],
                  ),
                  if (preview.checksumValid) ...[
                    SizedBox(height: context.spacing.md),
                    FilledButton.icon(
                      onPressed: _busy ? null : _restore,
                      icon: const Icon(Icons.restore_rounded),
                      label: Text(strings.restoreBackup),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

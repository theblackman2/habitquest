import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../l10n/app_localizations.dart';
import '../application/habit_services.dart';
import '../domain/habit_models.dart';

class HabitEntryActionsButton extends ConsumerWidget {
  const HabitEntryActionsButton({
    required this.habitId,
    required this.date,
    this.compact = false,
    super.key,
  });

  final String habitId;
  final LocalDate date;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    Future<void> openEditor() async {
      final key = (habitId: habitId, date: date);
      final entry = await ref.read(habitEntryProvider(key).future);
      if (!context.mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (_) =>
            _EntryActionsSheet(habitId: habitId, date: date, entry: entry),
      );
      ref.invalidate(habitEntryProvider(key));
    }

    if (compact) {
      return IconButton(
        tooltip: s.manageEntry,
        onPressed: openEditor,
        icon: const Icon(Icons.edit_note_rounded),
      );
    }
    return HqButton(
      label: s.manageEntry,
      variant: HqButtonVariant.text,
      icon: Icons.edit_note_rounded,
      expand: true,
      onPressed: openEditor,
    );
  }
}

class _EntryActionsSheet extends ConsumerStatefulWidget {
  const _EntryActionsSheet({
    required this.habitId,
    required this.date,
    required this.entry,
  });

  final String habitId;
  final LocalDate date;
  final HabitEntry? entry;

  @override
  ConsumerState<_EntryActionsSheet> createState() => _EntryActionsSheetState();
}

class _EntryActionsSheetState extends ConsumerState<_EntryActionsSheet> {
  late final _note = TextEditingController(text: widget.entry?.note);
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(EntryEditingService) action) async {
    setState(() => _busy = true);
    try {
      await action(ref.read(entryEditingServiceProvider));
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.spacing.lg,
          context.spacing.lg,
          context.spacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + context.spacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.manageEntry, style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: context.spacing.lg),
            TextField(
              key: const Key('entry-note-field'),
              controller: _note,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: s.entryNote,
                alignLabelWithHint: true,
                filled: true,
                border: const OutlineInputBorder(),
              ),
            ),
            SizedBox(height: context.spacing.lg),
            Wrap(
              key: const Key('entry-status-actions'),
              spacing: context.spacing.sm,
              runSpacing: context.spacing.sm,
              children: [
                ActionChip(
                  label: Text(s.markComplete),
                  onPressed: _busy
                      ? null
                      : () => _run(
                          (service) async => service.correctBinary(
                            habitId: widget.habitId,
                            date: widget.date,
                            status: HabitEntryStatus.completed,
                          ),
                        ),
                ),
                ActionChip(
                  label: Text(s.skipEntry),
                  onPressed: _busy
                      ? null
                      : () => _run(
                          (service) async => service.skip(
                            habitId: widget.habitId,
                            date: widget.date,
                            note: _note.text,
                          ),
                        ),
                ),
                ActionChip(
                  label: Text(s.markFailed),
                  onPressed: _busy
                      ? null
                      : () => _run(
                          (service) async => service.correctBinary(
                            habitId: widget.habitId,
                            date: widget.date,
                            status: HabitEntryStatus.failed,
                          ),
                        ),
                ),
              ],
            ),
            if (widget.entry != null) ...[
              SizedBox(height: context.spacing.xl),
              HqButton(
                key: const Key('entry-save-note'),
                label: s.saveNote,
                onPressed: _busy
                    ? null
                    : () => _run(
                        (service) async => service.setNote(
                          habitId: widget.habitId,
                          date: widget.date,
                          note: _note.text,
                        ),
                      ),
                expand: true,
              ),
              SizedBox(height: context.spacing.sm),
              HqButton(
                key: const Key('entry-undo'),
                label: s.undoEntry,
                variant: HqButtonVariant.destructive,
                onPressed: _busy
                    ? null
                    : () => _run(
                        (service) => service.undo(
                          habitId: widget.habitId,
                          date: widget.date,
                        ),
                      ),
                expand: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

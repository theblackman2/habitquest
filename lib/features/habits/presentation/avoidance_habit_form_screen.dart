import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../l10n/app_localizations.dart';
import '../application/habit_services.dart';
import '../domain/habit_models.dart';
import 'habit_entry_actions.dart';
import 'habit_lifecycle_actions.dart';

class AvoidanceHabitFormScreen extends ConsumerStatefulWidget {
  const AvoidanceHabitFormScreen({
    required this.onSaved,
    this.initial,
    super.key,
  });
  final HabitAggregate? initial;
  final VoidCallback onSaved;

  @override
  ConsumerState<AvoidanceHabitFormScreen> createState() =>
      _AvoidanceFormState();
}

class _AvoidanceFormState extends ConsumerState<AvoidanceHabitFormScreen> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.habit.name);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final initial = widget.initial;
      final draft = AvoidanceHabitDraft(
        name: _name.text,
        difficulty: initial?.habit.difficulty ?? HabitDifficulty.easy,
        startDate:
            initial?.habit.startDate ?? ref.read(currentLocalDateProvider),
        timezoneId: initial?.schedule.timezoneId ?? 'Etc/UTC',
      );
      final commands = ref.read(habitCommandServiceProvider);
      if (initial == null) {
        await commands.createAvoidance(draft);
      } else {
        await commands.updateAvoidance(existing: initial, draft: draft);
      }
      if (mounted) widget.onSaved();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmSuccess() async {
    final s = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.confirmAvoidanceTitle),
        content: Text(s.confirmAvoidanceDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.confirmSuccessAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref
        .read(completionServiceProvider)
        .confirmAvoidanceSuccess(
          habitId: widget.initial!.habit.id,
          logicalDate: ref.read(currentLocalDateProvider),
        );
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.avoidanceSuccessRecorded)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null ? s.createAvoidanceHabit : s.editHabitTitle,
        ),
      ),
      body: Form(
        key: _key,
        child: ListView(
          padding: EdgeInsets.all(context.spacing.lg),
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(
                labelText: s.avoidanceNameLabel,
                hintText: s.avoidanceNameHint,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? s.habitNameRequired
                  : null,
            ),
            SizedBox(height: context.spacing.xl),
            HqButton(
              label: widget.initial == null
                  ? s.createHabitAction
                  : s.saveChanges,
              onPressed: _saving ? null : _save,
              isLoading: _saving,
              expand: true,
            ),
            if (widget.initial != null)
              HqButton(
                label: s.iAvoidedIt,
                variant: HqButtonVariant.secondary,
                onPressed: _confirmSuccess,
                icon: Icons.shield_outlined,
                expand: true,
              ),
            if (widget.initial != null)
              HabitEntryActionsButton(
                habitId: widget.initial!.habit.id,
                date: ref.watch(currentLocalDateProvider),
              ),
            if (widget.initial != null)
              HabitLifecycleActions(
                habit: widget.initial!.habit,
                onChanged: widget.onSaved,
              ),
          ],
        ),
      ),
    );
  }
}

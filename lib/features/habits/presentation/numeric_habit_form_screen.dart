import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../l10n/app_localizations.dart';
import '../application/habit_services.dart';
import '../domain/habit_models.dart';
import 'habit_entry_actions.dart';
import 'habit_lifecycle_actions.dart';

class NumericHabitFormScreen extends ConsumerStatefulWidget {
  const NumericHabitFormScreen({
    required this.onSaved,
    this.initial,
    super.key,
  });
  final HabitAggregate? initial;
  final VoidCallback onSaved;

  @override
  ConsumerState<NumericHabitFormScreen> createState() => _NumericFormState();
}

class _NumericFormState extends ConsumerState<NumericHabitFormScreen> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.habit.name);
  late final _target = TextEditingController(
    text: widget.initial?.habit.targetValue?.toString(),
  );
  late final _unit = TextEditingController(text: widget.initial?.habit.unit);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _unit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final initial = widget.initial;
      final draft = NumericHabitDraft(
        name: _name.text,
        difficulty: initial?.habit.difficulty ?? HabitDifficulty.easy,
        targetValue: double.parse(_target.text),
        unit: _unit.text,
        startDate:
            initial?.habit.startDate ?? ref.read(currentLocalDateProvider),
        timezoneId: initial?.schedule.timezoneId ?? 'Etc/UTC',
      );
      final service = ref.read(habitCommandServiceProvider);
      if (initial == null) {
        await service.createNumeric(draft);
      } else {
        await service.updateNumeric(existing: initial, draft: draft);
      }
      if (mounted) widget.onSaved();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _progress() async {
    final habit = widget.initial!.habit;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => NumericEntrySheet(
        habit: habit,
        onSubmit: (value) => ref
            .read(completionServiceProvider)
            .recordNumeric(
              habitId: habit.id,
              logicalDate: ref.read(currentLocalDateProvider),
              value: value,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null ? s.createNumericHabit : s.editHabitTitle,
        ),
      ),
      body: Form(
        key: _key,
        child: ListView(
          padding: EdgeInsets.all(context.spacing.lg),
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: s.habitNameLabel),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? s.habitNameRequired : null,
            ),
            SizedBox(height: context.spacing.lg),
            TextFormField(
              key: const Key('numeric-target'),
              controller: _target,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: s.targetValue),
              validator: (v) {
                final value = double.tryParse(v ?? '');
                return value == null || value <= 0
                    ? s.positiveNumberRequired
                    : null;
              },
            ),
            SizedBox(height: context.spacing.lg),
            TextFormField(
              key: const Key('numeric-unit'),
              controller: _unit,
              decoration: InputDecoration(labelText: s.unitLabel),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? s.unitRequired : null,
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
                label: s.addProgress,
                variant: HqButtonVariant.secondary,
                onPressed: _progress,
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

class NumericEntrySheet extends StatefulWidget {
  const NumericEntrySheet({
    required this.habit,
    required this.onSubmit,
    super.key,
  });
  final Habit habit;
  final Future<void> Function(double) onSubmit;

  @override
  State<NumericEntrySheet> createState() => _NumericEntrySheetState();
}

class _NumericEntrySheetState extends State<NumericEntrySheet> {
  final _value = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = double.tryParse(_value.text);
    if (value == null || value < 0) {
      setState(
        () => _error = AppLocalizations.of(context).nonNegativeNumberRequired,
      );
      return;
    }
    await widget.onSubmit(value);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.spacing.lg,
        context.spacing.lg,
        context.spacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + context.spacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.recordProgress, style: Theme.of(context).textTheme.titleLarge),
          Text(s.numericTarget(widget.habit.targetValue!, widget.habit.unit!)),
          TextField(
            key: const Key('numeric-progress-value'),
            controller: _value,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: widget.habit.unit,
              errorText: _error,
            ),
          ),
          SizedBox(height: context.spacing.lg),
          HqButton(label: s.saveProgress, onPressed: _submit, expand: true),
        ],
      ),
    );
  }
}

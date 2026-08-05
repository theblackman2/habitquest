import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../l10n/app_localizations.dart';
import '../application/habit_services.dart';
import '../domain/habit_models.dart';
import 'numeric_habit_form_screen.dart';
import 'avoidance_habit_form_screen.dart';
import 'timed_habit_form_screen.dart';
import 'habit_entry_actions.dart';
import 'habit_lifecycle_actions.dart';

class HabitEditorScreen extends ConsumerWidget {
  const HabitEditorScreen({
    required this.habitId,
    required this.onSaved,
    super.key,
  });

  final String habitId;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit = ref.watch(habitByIdProvider(habitId));
    return habit.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(AppLocalizations.of(context).errorStateTitle)),
      ),
      data: (aggregate) {
        if (aggregate == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(AppLocalizations.of(context).habitNotFound),
            ),
          );
        }
        if (aggregate.habit.type == HabitType.numeric) {
          return NumericHabitFormScreen(initial: aggregate, onSaved: onSaved);
        }
        if (aggregate.habit.type == HabitType.timed) {
          return TimedHabitFormScreen(initial: aggregate, onSaved: onSaved);
        }
        if (aggregate.habit.type == HabitType.avoidance) {
          return AvoidanceHabitFormScreen(initial: aggregate, onSaved: onSaved);
        }
        return BinaryHabitFormScreen(initial: aggregate, onSaved: onSaved);
      },
    );
  }
}

class BinaryHabitFormScreen extends ConsumerStatefulWidget {
  const BinaryHabitFormScreen({required this.onSaved, this.initial, super.key});

  final HabitAggregate? initial;
  final VoidCallback onSaved;

  @override
  ConsumerState<BinaryHabitFormScreen> createState() =>
      _BinaryHabitFormScreenState();
}

class _BinaryHabitFormScreenState extends ConsumerState<BinaryHabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late HabitDifficulty _difficulty;
  late bool _usesSelectedDays;
  late Set<int> _selectedWeekdays;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.habit.name);
    _descriptionController = TextEditingController(
      text: initial?.habit.description,
    );
    _difficulty = initial?.habit.difficulty ?? HabitDifficulty.easy;
    _usesSelectedDays =
        initial?.schedule.type == HabitScheduleType.selectedDays;
    _selectedWeekdays = {...?initial?.schedule.weekdays};
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_usesSelectedDays && _selectedWeekdays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).selectOneDay)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final initial = widget.initial;
      final draft = BinaryHabitDraft(
        name: _nameController.text,
        description: _descriptionController.text,
        difficulty: _difficulty,
        startDate:
            initial?.habit.startDate ?? ref.read(currentLocalDateProvider),
        timezoneId: initial?.schedule.timezoneId ?? 'Etc/UTC',
        selectedWeekdays: _usesSelectedDays ? _selectedWeekdays : const {},
      );
      final service = ref.read(habitCommandServiceProvider);
      if (initial == null) {
        await service.createBinary(draft);
      } else {
        await service.updateBinary(existing: initial, draft: draft);
      }
      if (mounted) widget.onSaved();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).errorStateDescription),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _complete() async {
    final habit = widget.initial?.habit;
    if (habit == null) return;
    try {
      await ref
          .read(completionServiceProvider)
          .completeBinary(
            habitId: habit.id,
            logicalDate: ref.read(currentLocalDateProvider),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).habitCompleted)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).habitNotDue)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final editing = widget.initial != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          editing ? strings.editHabitTitle : strings.createHabitTitle,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(context.spacing.lg),
            children: [
              HqCard(
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      autofocus: !editing,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: strings.habitNameLabel,
                        hintText: strings.habitNameHint,
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? strings.habitNameRequired
                          : null,
                    ),
                    SizedBox(height: context.spacing.lg),
                    TextFormField(
                      controller: _descriptionController,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: strings.descriptionOptional,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: context.spacing.lg),
              HqCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.difficultyTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: context.spacing.md),
                    SegmentedButton<HabitDifficulty>(
                      segments: [
                        ButtonSegment(
                          value: HabitDifficulty.easy,
                          label: Text(strings.difficultyEasy),
                        ),
                        ButtonSegment(
                          value: HabitDifficulty.medium,
                          label: Text(strings.difficultyMedium),
                        ),
                        ButtonSegment(
                          value: HabitDifficulty.hard,
                          label: Text(strings.difficultyHard),
                        ),
                      ],
                      selected: {_difficulty},
                      onSelectionChanged: (selection) {
                        setState(() => _difficulty = selection.first);
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: context.spacing.lg),
              HqCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.selectedDaysTitle),
                      subtitle: Text(
                        _usesSelectedDays
                            ? strings.selectedDaysDescription
                            : strings.everyDayDescription,
                      ),
                      value: _usesSelectedDays,
                      onChanged: (value) {
                        setState(() => _usesSelectedDays = value);
                      },
                    ),
                    if (_usesSelectedDays)
                      Wrap(
                        spacing: context.spacing.sm,
                        runSpacing: context.spacing.sm,
                        children: List.generate(7, (index) {
                          final weekday = index + 1;
                          final label = MaterialLocalizations.of(
                            context,
                          ).narrowWeekdays[weekday % 7];
                          return FilterChip(
                            label: Text(label),
                            selected: _selectedWeekdays.contains(weekday),
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedWeekdays.add(weekday);
                                } else {
                                  _selectedWeekdays.remove(weekday);
                                }
                              });
                            },
                          );
                        }),
                      ),
                  ],
                ),
              ),
              SizedBox(height: context.spacing.xl),
              HqButton(
                label: editing
                    ? strings.saveChanges
                    : strings.createHabitAction,
                onPressed: _saving ? null : _save,
                isLoading: _saving,
                icon: Icons.check_rounded,
                expand: true,
              ),
              if (editing) ...[
                SizedBox(height: context.spacing.sm),
                HqButton(
                  label: strings.completeToday,
                  variant: HqButtonVariant.secondary,
                  onPressed: _complete,
                  icon: Icons.task_alt_rounded,
                  expand: true,
                ),
                HabitEntryActionsButton(
                  habitId: widget.initial!.habit.id,
                  date: ref.watch(currentLocalDateProvider),
                ),
                HabitLifecycleActions(
                  habit: widget.initial!.habit,
                  onChanged: widget.onSaved,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

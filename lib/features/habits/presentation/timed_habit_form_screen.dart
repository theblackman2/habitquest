import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/application/habit_preferences_controller.dart';
import '../../today/application/completion_feedback_service.dart';
import '../application/habit_services.dart';
import '../application/timer_service.dart';
import '../domain/habit_models.dart';
import 'habit_entry_actions.dart';
import 'habit_lifecycle_actions.dart';

class TimedHabitFormScreen extends ConsumerStatefulWidget {
  const TimedHabitFormScreen({required this.onSaved, this.initial, super.key});

  final HabitAggregate? initial;
  final VoidCallback onSaved;

  @override
  ConsumerState<TimedHabitFormScreen> createState() => _TimedHabitFormState();
}

class _TimedHabitFormState extends ConsumerState<TimedHabitFormScreen> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.habit.name);
  late final _minutes = TextEditingController(
    text: widget.initial == null
        ? null
        : (widget.initial!.habit.targetValue! / 60).toString(),
  );
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final initial = widget.initial;
      final draft = TimedHabitDraft(
        name: _name.text,
        difficulty: initial?.habit.difficulty ?? HabitDifficulty.easy,
        targetSeconds: (double.parse(_minutes.text) * 60).round(),
        startDate:
            initial?.habit.startDate ?? ref.read(currentLocalDateProvider),
        timezoneId: initial?.schedule.timezoneId ?? 'Etc/UTC',
      );
      final commands = ref.read(habitCommandServiceProvider);
      if (initial == null) {
        await commands.createTimed(draft);
      } else {
        await commands.updateTimed(existing: initial, draft: draft);
      }
      if (mounted) widget.onSaved();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null ? s.createTimedHabit : s.editHabitTitle,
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
              validator: (value) => value == null || value.trim().isEmpty
                  ? s.habitNameRequired
                  : null,
            ),
            SizedBox(height: context.spacing.lg),
            TextFormField(
              key: const Key('timer-target-minutes'),
              controller: _minutes,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: s.targetMinutes),
              validator: (value) {
                final minutes = double.tryParse(value ?? '');
                return minutes == null || minutes <= 0
                    ? s.positiveNumberRequired
                    : null;
              },
            ),
            if (widget.initial != null) ...[
              SizedBox(height: context.spacing.lg),
              HqCard(child: TimedHabitTimerPanel(habit: widget.initial!.habit)),
            ],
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

class TimedHabitTimerPanel extends ConsumerStatefulWidget {
  const TimedHabitTimerPanel({required this.habit, super.key});

  final Habit habit;

  @override
  ConsumerState<TimedHabitTimerPanel> createState() => _TimerPanelState();
}

class _TimerPanelState extends ConsumerState<TimedHabitTimerPanel> {
  TimerSnapshot? _snapshot;
  Timer? _ticker;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _refresh();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final value = await ref.read(timerServiceProvider).recover(widget.habit.id);
    if (mounted) {
      setState(() {
        _snapshot = value;
        _busy = false;
      });
    }
  }

  Future<void> _action(
    Future<void> Function(TimerService service) action,
  ) async {
    setState(() => _busy = true);
    await action(ref.read(timerServiceProvider));
    await _refresh();
  }

  Future<void> _finish() async {
    setState(() => _busy = true);
    try {
      final date = ref.read(currentLocalDateProvider);
      final entry = await ref
          .read(timerServiceProvider)
          .finish(habitId: widget.habit.id, logicalDate: date);
      if (entry.status == HabitEntryStatus.completed) {
        final preferences =
            ref.read(habitPreferencesControllerProvider).value ??
            const HabitPreferences();
        try {
          await ref
              .read(completionFeedbackServiceProvider)
              .play(
                haptics: preferences.hapticsEnabled,
                sound: preferences.soundEnabled,
              );
        } catch (_) {
          // Timer completion remains successful without device feedback.
        }
        if (mounted) {
          final strings = AppLocalizations.of(context);
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(strings.completionRecorded),
                action: SnackBarAction(
                  label: strings.undoAction,
                  onPressed: () => _undo(date),
                ),
              ),
            );
        }
      }
    } finally {
      await _refresh();
    }
  }

  Future<void> _undo(LocalDate date) async {
    try {
      await ref
          .read(entryEditingServiceProvider)
          .undo(habitId: widget.habit.id, date: date);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).completionUndone),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).errorStateDescription),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final snapshot = _snapshot;
    final elapsed = snapshot?.elapsedSeconds ?? 0;
    final duration = Duration(seconds: elapsed);
    final display =
        '${duration.inHours.toString().padLeft(2, '0')}:'
        '${(duration.inMinutes % 60).toString().padLeft(2, '0')}:'
        '${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
    return Column(
      children: [
        Semantics(
          liveRegion: true,
          label: s.elapsedTime(display),
          child: Text(display, style: Theme.of(context).textTheme.displaySmall),
        ),
        SizedBox(height: context.spacing.md),
        if (snapshot == null)
          HqButton(
            label: s.startTimer,
            onPressed: _busy
                ? null
                : () => _action(
                    (service) async => service.start(
                      habitId: widget.habit.id,
                      logicalDate: ref.read(currentLocalDateProvider),
                    ),
                  ),
          )
        else ...[
          HqButton(
            label: snapshot.session.status == TimerSessionStatus.running
                ? s.pauseTimer
                : s.resumeTimer,
            onPressed: _busy
                ? null
                : () => _action((service) async {
                    if (snapshot.session.status == TimerSessionStatus.running) {
                      await service.pause(widget.habit.id);
                    } else {
                      await service.resume(widget.habit.id);
                    }
                  }),
          ),
          HqButton(
            label: s.finishTimer,
            variant: HqButtonVariant.secondary,
            onPressed: _busy ? null : _finish,
          ),
        ],
      ],
    );
  }
}

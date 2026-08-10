import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../history/application/habit_history_service.dart';
import '../../history/domain/habit_history.dart';
import '../../history/presentation/habit_history_section.dart';
import '../application/habit_services.dart';
import '../domain/habit_models.dart';
import 'numeric_habit_form_screen.dart';

class HabitDetailsScreen extends ConsumerWidget {
  const HabitDetailsScreen({
    required this.habitId,
    required this.onEdit,
    this.onStartTimedHabit,
    super.key,
  });

  final String habitId;
  final VoidCallback onEdit;
  final VoidCallback? onStartTimedHabit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final value = ref.watch(habitByIdProvider(habitId));
    return value.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) =>
          Scaffold(body: Center(child: Text(strings.errorStateTitle))),
      data: (aggregate) {
        if (aggregate == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(strings.habitNotFound)),
          );
        }
        final habit = aggregate.habit;
        return Scaffold(
          appBar: AppBar(
            title: Text(habit.name),
            actions: [
              IconButton(
                key: const Key('edit-habit-action'),
                tooltip: strings.editHabitTitle,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
              SizedBox(width: context.spacing.xs),
            ],
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                context.spacing.lg,
                context.spacing.md,
                context.spacing.lg,
                context.spacing.xxl,
              ),
              children: [
                _HabitOverviewCard(aggregate: aggregate),
                SizedBox(height: context.spacing.lg),
                _TodayHabitAction(
                  habit: habit,
                  onStartTimedHabit: onStartTimedHabit,
                ),
                SizedBox(height: context.spacing.xl),
                HabitHistorySection(habitId: habitId),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HabitOverviewCard extends StatelessWidget {
  const _HabitOverviewCard({required this.aggregate});

  final HabitAggregate aggregate;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final habit = aggregate.habit;
    final habitColor = Color(habit.colorValue);
    return HqCard(
      key: const Key('habit-overview-card'),
      padding: EdgeInsets.all(context.spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: habitColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(context.radii.medium),
                ),
                child: Icon(_typeIcon(habit.type), color: habitColor),
              ),
              SizedBox(width: context.spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _typeLabel(strings, habit.type),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: context.spacing.xs),
                    Text(
                      _scheduleLabel(strings, aggregate.schedule.type),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusBadge(status: habit.status),
            ],
          ),
          if (habit.description case final description?) ...[
            SizedBox(height: context.spacing.lg),
            Text(description, style: Theme.of(context).textTheme.bodyLarge),
          ],
          if (habit.targetValue case final target?) ...[
            SizedBox(height: context.spacing.lg),
            Row(
              children: [
                Icon(
                  Icons.flag_outlined,
                  size: 18,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                SizedBox(width: context.spacing.sm),
                Expanded(
                  child: Text(
                    '${strings.targetValue}: ${_formatTarget(target)}'
                    '${habit.unit == null ? '' : ' ${habit.unit}'}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final HabitStatus status;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final active = status == HabitStatus.active;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.spacing.md,
        vertical: context.spacing.sm,
      ),
      decoration: BoxDecoration(
        color: active
            ? context.habitQuestColors.successSurface
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(context.radii.extraLarge),
      ),
      child: Text(
        _statusLabel(strings, status),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: active ? context.habitQuestColors.questEnd : null,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _TodayHabitAction extends ConsumerStatefulWidget {
  const _TodayHabitAction({required this.habit, this.onStartTimedHabit});

  final Habit habit;
  final VoidCallback? onStartTimedHabit;

  @override
  ConsumerState<_TodayHabitAction> createState() => _TodayHabitActionState();
}

class _TodayHabitActionState extends ConsumerState<_TodayHabitAction> {
  bool _busy = false;

  Future<void> _performAction() async {
    if (_busy) return;
    final habit = widget.habit;
    if (habit.type == HabitType.timed) {
      widget.onStartTimedHabit?.call();
      return;
    }
    setState(() => _busy = true);
    try {
      final date = ref.read(currentLocalDateProvider);
      final completion = ref.read(completionServiceProvider);
      HabitEntry? result;
      switch (habit.type) {
        case HabitType.binary:
          result = await completion.completeBinary(
            habitId: habit.id,
            logicalDate: date,
          );
        case HabitType.numeric:
          if (!mounted) return;
          await showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => NumericEntrySheet(
              habit: habit,
              onSubmit: (value) async {
                result = await completion.recordNumeric(
                  habitId: habit.id,
                  logicalDate: date,
                  value: value,
                );
              },
            ),
          );
        case HabitType.avoidance:
          if (!await _confirmAvoidance()) return;
          result = await completion.confirmAvoidanceSuccess(
            habitId: habit.id,
            logicalDate: date,
          );
        case HabitType.timed:
          break;
      }
      ref.invalidate(habitHistoryProvider(habit.id));
      if (result?.status == HabitEntryStatus.completed && mounted) {
        _showCompletionFeedback(date);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).errorStateDescription),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirmAvoidance() async {
    final strings = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(strings.confirmAvoidanceTitle),
            content: Text(strings.confirmAvoidanceDescription),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(strings.cancelAction),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(strings.confirmSuccessAction),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showCompletionFeedback(LocalDate date) {
    final strings = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(strings.completionRecorded),
          action: SnackBarAction(
            label: strings.undoAction,
            onPressed: () async {
              await ref
                  .read(entryEditingServiceProvider)
                  .undo(habitId: widget.habit.id, date: date);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final date = ref.watch(currentLocalDateProvider);
    final history = ref.watch(habitHistoryProvider(widget.habit.id));
    final todayState = history.value?.days
        .where((day) => day.date == date)
        .firstOrNull
        ?.state;
    final canAct =
        widget.habit.status == HabitStatus.active &&
        (todayState == HabitHeatmapState.missed ||
            todayState == HabitHeatmapState.partial) &&
        (widget.habit.type != HabitType.timed ||
            widget.onStartTimedHabit != null);
    final status = _todayStateLabel(strings, widget.habit.status, todayState);
    final complete = todayState == HabitHeatmapState.completed;
    final colors = Theme.of(context).colorScheme;

    return HqCard(
      key: const Key('habit-today-card'),
      backgroundColor: complete
          ? context.habitQuestColors.successSurface
          : colors.primaryContainer.withValues(alpha: 0.42),
      padding: EdgeInsets.all(context.spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                complete ? Icons.check_circle_rounded : Icons.today_outlined,
                color: complete ? context.habitQuestColors.questEnd : null,
              ),
              SizedBox(width: context.spacing.sm),
              Expanded(
                child: Text(
                  strings.today,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.spacing.sm),
          Text(
            status,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          if (canAct) ...[
            SizedBox(height: context.spacing.lg),
            HqButton(
              key: const Key('habit-primary-action'),
              label: _actionLabel(strings, widget.habit.type),
              icon: _actionIcon(widget.habit.type),
              expand: true,
              isLoading: _busy,
              onPressed: _busy ? null : _performAction,
            ),
          ],
        ],
      ),
    );
  }
}

String _todayStateLabel(
  AppLocalizations strings,
  HabitStatus status,
  HabitHeatmapState? state,
) {
  if (status != HabitStatus.active) return _statusLabel(strings, status);
  return switch (state) {
    HabitHeatmapState.completed => strings.habitCompleted,
    HabitHeatmapState.partial => strings.historyPartial,
    HabitHeatmapState.skipped => strings.historySkipped,
    HabitHeatmapState.paused => strings.statusPaused,
    HabitHeatmapState.unscheduled => strings.habitNotDue,
    HabitHeatmapState.missed => strings.historyPending,
    null => strings.loading,
  };
}

String _actionLabel(AppLocalizations strings, HabitType type) => switch (type) {
  HabitType.binary => strings.completeToday,
  HabitType.numeric => strings.addProgress,
  HabitType.timed => strings.startTimer,
  HabitType.avoidance => strings.iAvoidedIt,
};

IconData _typeIcon(HabitType type) => switch (type) {
  HabitType.binary => Icons.check_rounded,
  HabitType.numeric => Icons.add_chart_rounded,
  HabitType.timed => Icons.timer_outlined,
  HabitType.avoidance => Icons.shield_outlined,
};

IconData _actionIcon(HabitType type) => switch (type) {
  HabitType.binary => Icons.check_rounded,
  HabitType.numeric => Icons.add_rounded,
  HabitType.timed => Icons.play_arrow_rounded,
  HabitType.avoidance => Icons.shield_rounded,
};

String _formatTarget(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toString();

String _typeLabel(AppLocalizations strings, HabitType type) => switch (type) {
  HabitType.binary => strings.binaryHabit,
  HabitType.numeric => strings.numericHabit,
  HabitType.timed => strings.timedHabit,
  HabitType.avoidance => strings.avoidanceHabit,
};

String _statusLabel(AppLocalizations strings, HabitStatus status) =>
    switch (status) {
      HabitStatus.active => strings.statusActive,
      HabitStatus.paused => strings.statusPaused,
      HabitStatus.archived => strings.statusArchived,
      HabitStatus.deleted => strings.statusDeleted,
    };

String _scheduleLabel(AppLocalizations strings, HabitScheduleType type) =>
    switch (type) {
      HabitScheduleType.daily => strings.scheduleDaily,
      HabitScheduleType.selectedDays => strings.scheduleSelectedDays,
      HabitScheduleType.weekdays => strings.scheduleWeekdays,
      HabitScheduleType.weekends => strings.scheduleWeekends,
      HabitScheduleType.interval => strings.scheduleInterval,
      HabitScheduleType.specificDates => strings.scheduleSpecificDates,
      HabitScheduleType.periodQuota => strings.schedulePeriodQuota,
    };

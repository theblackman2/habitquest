import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../history/presentation/habit_history_section.dart';
import '../application/habit_services.dart';
import '../domain/habit_models.dart';

class HabitDetailsScreen extends ConsumerWidget {
  const HabitDetailsScreen({
    required this.habitId,
    required this.onEdit,
    super.key,
  });

  final String habitId;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final value = ref.watch(habitByIdProvider(habitId));
    return value.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) =>
          Scaffold(body: Center(child: Text(s.errorStateTitle))),
      data: (aggregate) {
        if (aggregate == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(s.habitNotFound)),
          );
        }
        final habit = aggregate.habit;
        return Scaffold(
          appBar: AppBar(title: Text(habit.name)),
          body: ListView(
            padding: EdgeInsets.all(context.spacing.lg),
            children: [
              HqCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (habit.description case final description?) ...[
                      SizedBox(height: context.spacing.sm),
                      Text(description),
                    ],
                    SizedBox(height: context.spacing.lg),
                    Text('${s.trackingType}: ${_typeLabel(s, habit.type)}'),
                    Text('${s.habitStatus}: ${_statusLabel(s, habit.status)}'),
                    Text(
                      '${s.scheduleLabel}: '
                      '${_scheduleLabel(s, aggregate.schedule.type)}',
                    ),
                    if (habit.targetValue case final target?)
                      Text('${s.targetValue}: $target ${habit.unit ?? ''}'),
                  ],
                ),
              ),
              SizedBox(height: context.spacing.xl),
              HqButton(
                label: s.editHabitTitle,
                onPressed: onEdit,
                icon: Icons.edit_rounded,
                expand: true,
              ),
              SizedBox(height: context.spacing.xxl),
              HabitHistorySection(habitId: habitId),
            ],
          ),
        );
      },
    );
  }
}

String _typeLabel(AppLocalizations s, HabitType type) => switch (type) {
  HabitType.binary => s.binaryHabit,
  HabitType.numeric => s.numericHabit,
  HabitType.timed => s.timedHabit,
  HabitType.avoidance => s.avoidanceHabit,
};

String _statusLabel(AppLocalizations s, HabitStatus status) => switch (status) {
  HabitStatus.active => s.statusActive,
  HabitStatus.paused => s.statusPaused,
  HabitStatus.archived => s.statusArchived,
  HabitStatus.deleted => s.statusDeleted,
};

String _scheduleLabel(AppLocalizations s, HabitScheduleType type) =>
    switch (type) {
      HabitScheduleType.daily => s.scheduleDaily,
      HabitScheduleType.selectedDays => s.scheduleSelectedDays,
      HabitScheduleType.weekdays => s.scheduleWeekdays,
      HabitScheduleType.weekends => s.scheduleWeekends,
      HabitScheduleType.interval => s.scheduleInterval,
      HabitScheduleType.specificDates => s.scheduleSpecificDates,
      HabitScheduleType.periodQuota => s.schedulePeriodQuota,
    };

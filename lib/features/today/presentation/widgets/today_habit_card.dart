import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/design_tokens.dart';
import '../../../../core/presentation/components/hq_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../habits/domain/habit_models.dart';
import '../../../gamification/domain/streak_service.dart';
import '../../domain/today_dashboard.dart';

class TodayHabitCard extends StatelessWidget {
  const TodayHabitCard({
    required this.item,
    required this.onOpen,
    required this.onPrimaryAction,
    this.isBusy = false,
    super.key,
  });

  final TodayHabitItem item;
  final VoidCallback onOpen;
  final VoidCallback? onPrimaryAction;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final habit = item.aggregate.habit;
    final completed = item.entry?.status == HabitEntryStatus.completed;
    final progress = _progress(
      strings,
      habit,
      item.entry,
      Localizations.localeOf(context).toLanguageTag(),
    );
    return HqCard(
      onTap: onOpen,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Color(habit.colorValue),
            child: Icon(
              completed ? Icons.check_rounded : _typeIcon(habit.type),
              color: Colors.white,
            ),
          ),
          SizedBox(width: context.spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (item.streak.count > 0) ...[
                  SizedBox(height: context.spacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: context.habitQuestColors.streak,
                      ),
                      SizedBox(width: context.spacing.xs),
                      Expanded(
                        child: Text(
                          _streakLabel(strings, item.streak),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
                if (progress != null) ...[
                  SizedBox(height: context.spacing.xs),
                  Text(
                    progress.label,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  SizedBox(height: context.spacing.xs),
                  LinearProgressIndicator(value: progress.value),
                ],
              ],
            ),
          ),
          SizedBox(width: context.spacing.sm),
          Semantics(
            button: true,
            enabled: !completed && !isBusy && onPrimaryAction != null,
            label: _actionLabel(strings, habit.type, completed),
            excludeSemantics: true,
            child: IconButton.filledTonal(
              key: Key('habit-action-${habit.id}'),
              tooltip: _actionLabel(strings, habit.type, completed),
              onPressed: completed || isBusy ? null : onPrimaryAction,
              icon: isBusy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      completed ? Icons.check_rounded : _actionIcon(habit.type),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

String _streakLabel(AppLocalizations strings, HabitStreak streak) =>
    switch (streak.unit) {
      HabitStreakUnit.days => strings.habitDayStreak(streak.count),
      HabitStreakUnit.weeks => strings.habitWeekStreak(streak.count),
      HabitStreakUnit.months => strings.habitMonthStreak(streak.count),
    };

({double value, String label})? _progress(
  AppLocalizations strings,
  Habit habit,
  HabitEntry? entry,
  String localeName,
) {
  if (habit.type == HabitType.numeric) {
    final value = entry?.numericValue ?? 0;
    final target = habit.targetValue!;
    return (
      value: (value / target).clamp(0, 1),
      label: strings.habitNumericProgress(
        _number(value, localeName),
        _number(target, localeName),
        habit.unit!,
      ),
    );
  }
  if (habit.type == HabitType.timed) {
    final value = entry?.durationSeconds ?? 0;
    final target = habit.targetValue!.round();
    return (
      value: (value / target).clamp(0, 1),
      label: strings.habitTimedProgress(_duration(value), _duration(target)),
    );
  }
  return null;
}

String _number(double value, String localeName) {
  final format = NumberFormat.decimalPattern(localeName)
    ..maximumFractionDigits = 1;
  return format.format(value);
}

String _duration(int seconds) {
  final minutes = seconds ~/ 60;
  final remaining = seconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${remaining.toString().padLeft(2, '0')}';
}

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

String _actionLabel(AppLocalizations strings, HabitType type, bool completed) {
  if (completed) return strings.habitCompleted;
  return switch (type) {
    HabitType.binary => strings.completeToday,
    HabitType.numeric => strings.addProgress,
    HabitType.timed => strings.startTimer,
    HabitType.avoidance => strings.iAvoidedIt,
  };
}

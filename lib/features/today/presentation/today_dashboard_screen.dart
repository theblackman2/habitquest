import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_state_panel.dart';
import '../../../l10n/app_localizations.dart';
import '../../habits/application/habit_services.dart';
import '../../habits/domain/habit_models.dart';
import '../../habits/presentation/numeric_habit_form_screen.dart';
import '../../gamification/application/gamification_providers.dart';
import '../application/today_dashboard_service.dart';
import '../domain/today_dashboard.dart';
import 'widgets/daily_completion_card.dart';
import 'widgets/daily_quest_card.dart';
import 'widgets/level_summary_card.dart';
import 'widgets/streak_summary_card.dart';
import 'widgets/today_habit_card.dart';

class TodayDashboardScreen extends ConsumerStatefulWidget {
  const TodayDashboardScreen({
    required this.onAddHabit,
    required this.onOpenHabit,
    required this.onStartTimedHabit,
    super.key,
  });

  final VoidCallback onAddHabit;
  final ValueChanged<String> onOpenHabit;
  final ValueChanged<String> onStartTimedHabit;

  @override
  ConsumerState<TodayDashboardScreen> createState() =>
      _TodayDashboardScreenState();
}

class _TodayDashboardScreenState extends ConsumerState<TodayDashboardScreen> {
  final _busyHabitIds = <String>{};

  Future<void> _performPrimaryAction(TodayHabitItem item) async {
    final habit = item.aggregate.habit;
    if (_busyHabitIds.contains(habit.id)) return;
    if (habit.type == HabitType.timed) {
      widget.onStartTimedHabit(habit.id);
      return;
    }
    setState(() => _busyHabitIds.add(habit.id));
    try {
      final date = ref.read(todayDashboardProvider).requireValue.date;
      final completion = ref.read(completionServiceProvider);
      switch (habit.type) {
        case HabitType.binary:
          await completion.completeBinary(habitId: habit.id, logicalDate: date);
        case HabitType.numeric:
          if (!mounted) return;
          await showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => NumericEntrySheet(
              habit: habit,
              onSubmit: (value) => completion.recordNumeric(
                habitId: habit.id,
                logicalDate: date,
                value: value,
              ),
            ),
          );
        case HabitType.avoidance:
          if (!await _confirmAvoidance()) return;
          await completion.confirmAvoidanceSuccess(
            habitId: habit.id,
            logicalDate: date,
          );
        case HabitType.timed:
          break;
      }
    } catch (_) {
      if (mounted) {
        final strings = AppLocalizations.of(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(strings.errorStateDescription)));
      }
    } finally {
      if (mounted) setState(() => _busyHabitIds.remove(habit.id));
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

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final localNow = ref.watch(currentLocalDateTimeProvider);
    final dashboard = ref.watch(todayDashboardProvider);
    final level = ref.watch(levelProgressProvider);
    return Scaffold(
      appBar: AppBar(title: Text(strings.today)),
      body: SafeArea(
        child: dashboard.when(
          loading: () => HqLoadingPanel(label: strings.loading),
          error: (error, stackTrace) => HqStatePanel(
            icon: Icons.error_outline_rounded,
            title: strings.errorStateTitle,
            message: strings.errorStateDescription,
          ),
          data: (value) => ListView(
            padding: EdgeInsets.all(context.spacing.lg),
            children: [
              Text(
                _greeting(strings, localNow.hour),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SizedBox(height: context.spacing.xs),
              Text(
                MaterialLocalizations.of(context).formatFullDate(
                  DateTime(value.date.year, value.date.month, value.date.day),
                ),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: context.spacing.xl),
              level.when(
                data: (progress) => LevelSummaryCard(progress: progress),
                loading: () => const LinearProgressIndicator(),
                error: (error, stackTrace) => const SizedBox.shrink(),
              ),
              SizedBox(height: context.spacing.xl),
              if (!value.isEmpty) ...[
                DailyCompletionCard(summary: value.completion),
                SizedBox(height: context.spacing.xl),
              ],
              if (!value.isEmpty) ...[
                DailyQuestPanel(date: value.date),
                SizedBox(height: context.spacing.xl),
              ],
              if (value.perfectDayStreak > 0) ...[
                StreakSummaryCard(perfectDayStreak: value.perfectDayStreak),
                SizedBox(height: context.spacing.xl),
              ],
              if (value.isEmpty)
                HqStatePanel(
                  icon: Icons.flag_outlined,
                  title: strings.emptyStateTitle,
                  message: strings.emptyStateDescription,
                  actionLabel: strings.createFirstHabit,
                  onAction: widget.onAddHabit,
                )
              else
                ...value.nonEmptySections.map(
                  (section) => _TodaySection(
                    title: _sectionLabel(strings, section.key),
                    items: section.value,
                    onOpenHabit: widget.onOpenHabit,
                    onPrimaryAction: _performPrimaryAction,
                    busyHabitIds: _busyHabitIds,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodaySection extends StatelessWidget {
  const _TodaySection({
    required this.title,
    required this.items,
    required this.onOpenHabit,
    required this.onPrimaryAction,
    required this.busyHabitIds,
  });

  final String title;
  final List<TodayHabitItem> items;
  final ValueChanged<String> onOpenHabit;
  final ValueChanged<TodayHabitItem> onPrimaryAction;
  final Set<String> busyHabitIds;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          SizedBox(height: context.spacing.sm),
          ...items.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: context.spacing.sm),
              child: TodayHabitCard(
                item: item,
                onOpen: () => onOpenHabit(item.aggregate.habit.id),
                onPrimaryAction: () => onPrimaryAction(item),
                isBusy: busyHabitIds.contains(item.aggregate.habit.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _greeting(AppLocalizations strings, int hour) {
  if (hour < 12) return strings.goodMorning;
  if (hour < 17) return strings.goodAfternoon;
  return strings.goodEvening;
}

String _sectionLabel(AppLocalizations strings, TodaySection section) =>
    switch (section) {
      TodaySection.morning => strings.morningSection,
      TodaySection.afternoon => strings.afternoonSection,
      TodaySection.evening => strings.eveningSection,
      TodaySection.anytime => strings.anytimeSection,
    };

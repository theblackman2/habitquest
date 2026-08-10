import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_state_panel.dart';
import '../../../l10n/app_localizations.dart';
import '../../achievements/application/achievement_providers.dart';
import '../../habits/application/habit_services.dart';
import '../../habits/domain/habit_models.dart';
import '../../habits/presentation/numeric_habit_form_screen.dart';
import '../../gamification/application/gamification_providers.dart';
import '../../gamification/domain/celebration_coordinator.dart';
import '../../settings/application/habit_preferences_controller.dart';
import '../application/completion_feedback_service.dart';
import '../application/today_dashboard_service.dart';
import '../domain/today_dashboard.dart';
import 'widgets/daily_completion_card.dart';
import 'widgets/daily_quest_card.dart';
import 'widgets/celebration_dialog.dart';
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
  final _celebrations = CelebrationCoordinator();
  final _celebrationQueue = <CelebrationEvent>[];
  bool _celebrationScheduled = false;
  bool _showingCelebration = false;

  void _enqueueCelebrations(Iterable<CelebrationEvent> events) {
    _celebrationQueue.addAll(events);
    if (_celebrationQueue.isEmpty ||
        _celebrationScheduled ||
        _showingCelebration) {
      return;
    }
    _celebrationScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _celebrationScheduled = false;
      _showNextCelebration();
    });
  }

  Future<void> _showNextCelebration() async {
    if (!mounted || _showingCelebration || _celebrationQueue.isEmpty) return;
    _showingCelebration = true;
    final event = _celebrationQueue.removeAt(0);
    final strings = AppLocalizations.of(context);
    final presentation = switch (event) {
      BadgeUnlockedCelebration(:final achievement) => (
        Icons.emoji_events_rounded,
        strings.badgeUnlockedTitle,
        _achievementTitle(strings, achievement.definition.id),
      ),
      LevelUpCelebration(:final level) => (
        Icons.auto_awesome_rounded,
        strings.levelUpTitle,
        strings.levelUpDescription(level),
      ),
      PerfectDayCelebration() => (
        Icons.stars_rounded,
        strings.perfectDayTitle,
        strings.perfectDayDescription,
      ),
    };
    await showDialog<void>(
      context: context,
      builder: (_) => CelebrationDialog(
        icon: presentation.$1,
        title: presentation.$2,
        message: presentation.$3,
      ),
    );
    if (mounted) {
      if (event case BadgeUnlockedCelebration(:final achievement)) {
        try {
          await ref
              .read(achievementServiceProvider)
              .markSeen(achievement.definition.id);
        } catch (_) {
          // The persisted unseen flag allows a later retry.
        }
      }
    }
    _showingCelebration = false;
    if (mounted && _celebrationQueue.isNotEmpty) {
      _enqueueCelebrations(const []);
    }
  }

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
      HabitEntry? result;
      switch (habit.type) {
        case HabitType.binary:
          result = await completion.completeBinary(
            habitId: habit.id,
            logicalDate: date,
          );
        case HabitType.numeric:
          if (!mounted) return;
          HabitEntry? numericResult;
          await showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => NumericEntrySheet(
              habit: habit,
              onSubmit: (value) async {
                numericResult = await completion.recordNumeric(
                  habitId: habit.id,
                  logicalDate: date,
                  value: value,
                );
              },
            ),
          );
          result = numericResult;
        case HabitType.avoidance:
          if (!await _confirmAvoidance()) return;
          result = await completion.confirmAvoidanceSuccess(
            habitId: habit.id,
            logicalDate: date,
          );
        case HabitType.timed:
          break;
      }
      if (result?.status == HabitEntryStatus.completed && mounted) {
        await _showCompletionFeedback(habit.id, date);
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

  Future<void> _showCompletionFeedback(String habitId, LocalDate date) async {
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
      // Completion remains successful if device feedback is unavailable.
    }
    if (!mounted) return;
    final strings = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(strings.completionRecorded),
          action: SnackBarAction(
            label: strings.undoAction,
            onPressed: () => _undoCompletion(habitId, date),
          ),
        ),
      );
  }

  Future<void> _undoCompletion(String habitId, LocalDate date) async {
    try {
      await ref
          .read(entryEditingServiceProvider)
          .undo(habitId: habitId, date: date);
      if (mounted) {
        final strings = AppLocalizations.of(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(strings.completionUndone)));
      }
    } catch (_) {
      if (mounted) {
        final strings = AppLocalizations.of(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(strings.errorStateDescription)));
      }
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
    final achievementProgress = ref.watch(achievementProgressProvider);
    level.whenData(
      (progress) => _enqueueCelebrations(_celebrations.observeLevel(progress)),
    );
    dashboard.whenData(
      (value) => _enqueueCelebrations(_celebrations.observeDashboard(value)),
    );
    achievementProgress.whenData(
      (progress) =>
          _enqueueCelebrations(_celebrations.observeAchievements(progress)),
    );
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

String _achievementTitle(AppLocalizations strings, String id) => switch (id) {
  'achievement.first_step' => strings.achievementFirstStepTitle,
  'achievement.three_day_streak' => strings.achievementThreeDayTitle,
  'achievement.seven_day_streak' => strings.achievementSevenDayTitle,
  'achievement.perfect_day' => strings.achievementPerfectDayTitle,
  'achievement.level_five' => strings.achievementLevelFiveTitle,
  'achievement.backup' => strings.achievementBackupTitle,
  _ => strings.badgeUnlockedTitle,
};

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

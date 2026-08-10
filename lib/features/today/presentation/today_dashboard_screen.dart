import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../core/presentation/components/hq_state_panel.dart';
import '../../../l10n/app_localizations.dart';
import '../../habits/domain/habit_models.dart';
import '../application/today_dashboard_service.dart';
import '../domain/today_dashboard.dart';

class TodayDashboardScreen extends ConsumerWidget {
  const TodayDashboardScreen({
    required this.onAddHabit,
    required this.onOpenHabit,
    super.key,
  });

  final VoidCallback onAddHabit;
  final ValueChanged<String> onOpenHabit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final localNow = ref.watch(currentLocalDateTimeProvider);
    final dashboard = ref.watch(todayDashboardProvider);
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
              if (value.isEmpty)
                HqStatePanel(
                  icon: Icons.flag_outlined,
                  title: strings.emptyStateTitle,
                  message: strings.emptyStateDescription,
                  actionLabel: strings.createFirstHabit,
                  onAction: onAddHabit,
                )
              else
                ...value.nonEmptySections.map(
                  (section) => _TodaySection(
                    title: _sectionLabel(strings, section.key),
                    habits: section.value,
                    onOpenHabit: onOpenHabit,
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
    required this.habits,
    required this.onOpenHabit,
  });

  final String title;
  final List<HabitAggregate> habits;
  final ValueChanged<String> onOpenHabit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          SizedBox(height: context.spacing.sm),
          ...habits.map(
            (aggregate) => Padding(
              padding: EdgeInsets.only(bottom: context.spacing.sm),
              child: HqCard(
                onTap: () => onOpenHabit(aggregate.habit.id),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Color(aggregate.habit.colorValue),
                    child: const Icon(Icons.flag_rounded, color: Colors.white),
                  ),
                  title: Text(aggregate.habit.name),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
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

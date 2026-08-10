import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../core/presentation/components/hq_state_panel.dart';
import '../../../l10n/app_localizations.dart';
import '../application/statistics_providers.dart';
import 'completion_chart.dart';

class StatisticsOverviewScreen extends ConsumerWidget {
  const StatisticsOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final statistics = ref.watch(overviewStatisticsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(strings.progress)),
      body: SafeArea(
        child: statistics.when(
          loading: () => HqLoadingPanel(label: strings.loading),
          error: (error, stackTrace) => HqStatePanel(
            icon: Icons.error_outline_rounded,
            title: strings.errorStateTitle,
            message: strings.errorStateDescription,
          ),
          data: (value) {
            final format = NumberFormat.decimalPattern(
              Localizations.localeOf(context).toLanguageTag(),
            );
            return ListView(
              padding: EdgeInsets.all(context.spacing.lg),
              children: [
                Text(
                  strings.statisticsOverviewTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                SizedBox(height: context.spacing.sm),
                Text(
                  strings.statisticsOverviewDescription,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: context.spacing.xl),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cardWidth = constraints.maxWidth >= 600
                        ? (constraints.maxWidth - context.spacing.lg) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: context.spacing.lg,
                      runSpacing: context.spacing.lg,
                      children: [
                        _StatisticCard(
                          width: cardWidth,
                          icon: Icons.flag_rounded,
                          label: strings.activeHabitsStatistic,
                          value: format.format(value.activeHabits),
                        ),
                        _StatisticCard(
                          width: cardWidth,
                          icon: Icons.check_circle_rounded,
                          label: strings.totalCompletionsStatistic,
                          value: format.format(value.totalCompletions),
                        ),
                        _StatisticCard(
                          width: cardWidth,
                          icon: Icons.calendar_view_week_rounded,
                          label: strings.weekCompletionsStatistic,
                          value: format.format(value.periodCompletions),
                        ),
                        _StatisticCard(
                          width: cardWidth,
                          icon: Icons.auto_awesome_rounded,
                          label: strings.totalXpStatistic,
                          value: format.format(value.totalExperience),
                        ),
                        _StatisticCard(
                          width: cardWidth,
                          icon: Icons.event_available_rounded,
                          label: strings.trackedDaysStatistic,
                          value: format.format(value.trackedDays),
                        ),
                      ],
                    );
                  },
                ),
                SizedBox(height: context.spacing.xl),
                const CompletionChartPanel(),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Semantics(
        container: true,
        label: '$label: $value',
        excludeSemantics: true,
        child: HqCard(
          child: Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              SizedBox(width: context.spacing.lg),
              Expanded(child: Text(label)),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
        ),
      ),
    );
  }
}

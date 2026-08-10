import 'package:flutter/material.dart';

import '../../../../app/theme/design_tokens.dart';
import '../../../../core/presentation/components/hq_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/today_dashboard.dart';

class DailyCompletionCard extends StatelessWidget {
  const DailyCompletionCard({required this.summary, super.key});

  final DailyCompletionSummary summary;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final percentage = summary.percentage;
    final semanticLabel = strings.dailyCompletionPercent(percentage);
    return HqCard(
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: Row(
        children: [
          Semantics(
            label: semanticLabel,
            value: strings.dailyHabitsCompleted(
              summary.completedHabits,
              summary.totalScheduled,
            ),
            child: SizedBox.square(
              dimension: 88,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: summary.fraction,
                      strokeWidth: 9,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  ExcludeSemantics(
                    child: Text(
                      '$percentage%',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: context.spacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.dailyProgress,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: context.spacing.xs),
                Text(
                  strings.dailyHabitsCompleted(
                    summary.completedHabits,
                    summary.totalScheduled,
                  ),
                ),
                SizedBox(height: context.spacing.xs),
                Text(_motivation(strings, summary.fraction)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _motivation(AppLocalizations strings, double fraction) {
  if (fraction >= 1) return strings.dailyProgressPerfect;
  if (fraction >= 0.6) return strings.dailyProgressAlmostThere;
  if (fraction > 0) return strings.dailyProgressKeepGoing;
  return strings.dailyProgressStart;
}

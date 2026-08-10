import 'package:flutter/material.dart';

import '../../../../app/theme/design_tokens.dart';
import '../../../../core/presentation/components/hq_card.dart';
import '../../../../l10n/app_localizations.dart';

class StreakSummaryCard extends StatelessWidget {
  const StreakSummaryCard({required this.perfectDayStreak, super.key});

  final int perfectDayStreak;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return HqCard(
      child: Row(
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            color: context.habitQuestColors.streak,
            size: 32,
          ),
          SizedBox(width: context.spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.perfectDayStreak,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(strings.perfectDayStreakValue(perfectDayStreak)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

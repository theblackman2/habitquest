import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/design_tokens.dart';
import '../../../../core/presentation/components/hq_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../gamification/domain/level_progress.dart';

class LevelSummaryCard extends StatelessWidget {
  const LevelSummaryCard({required this.progress, super.key});

  final LevelProgress progress;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final format = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final xpLabel = strings.levelXpProgress(
      format.format(progress.experienceInLevel),
      format.format(progress.experienceForNextLevel),
    );
    return HqCard(
      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: context.habitQuestColors.experience,
              ),
              SizedBox(width: context.spacing.sm),
              Expanded(
                child: Text(
                  strings.levelSummary(
                    progress.level,
                    _title(strings, progress.title),
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          SizedBox(height: context.spacing.md),
          Semantics(
            label: strings.experienceProgress,
            value: xpLabel,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: progress.fraction),
              duration: context.motion.medium,
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                borderRadius: BorderRadius.circular(context.radii.small),
                color: context.habitQuestColors.experience,
              ),
            ),
          ),
          SizedBox(height: context.spacing.sm),
          Text(xpLabel),
        ],
      ),
    );
  }
}

String _title(AppLocalizations strings, LevelTitle title) => switch (title) {
  LevelTitle.beginner => strings.levelBeginner,
  LevelTitle.explorer => strings.levelExplorer,
  LevelTitle.builder => strings.levelBuilder,
  LevelTitle.achiever => strings.levelAchiever,
  LevelTitle.champion => strings.levelChampion,
  LevelTitle.master => strings.levelMaster,
  LevelTitle.legend => strings.levelLegend,
};

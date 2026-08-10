import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/design_tokens.dart';
import '../../../../core/presentation/components/hq_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../habits/domain/habit_models.dart';
import '../../../quests/application/quest_providers.dart';
import '../../../quests/domain/daily_quest.dart';

class DailyQuestPanel extends ConsumerWidget {
  const DailyQuestPanel({required this.date, super.key});

  final LocalDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quest = ref.watch(dailyQuestProvider(date));
    return quest.when(
      data: (value) => DailyQuestCard(quest: value),
      loading: () => const LinearProgressIndicator(),
      error: (error, stackTrace) => const SizedBox.shrink(),
    );
  }
}

class DailyQuestCard extends StatelessWidget {
  const DailyQuestCard({required this.quest, super.key});

  final DailyQuest quest;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final completed = quest.status == DailyQuestStatus.completed;
    return HqCard(
      backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(completed ? Icons.stars_rounded : Icons.flag_rounded),
              SizedBox(width: context.spacing.sm),
              Expanded(
                child: Text(
                  strings.dailyQuestTitle,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              Text(strings.questXpReward(quest.rewardExperience)),
            ],
          ),
          SizedBox(height: context.spacing.md),
          Text(
            _title(strings, quest.template),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: context.spacing.xs),
          Text(_description(strings, quest)),
          SizedBox(height: context.spacing.md),
          Semantics(
            label: completed ? strings.questCompleted : strings.dailyQuestTitle,
            value: strings.questProgress(quest.currentValue, quest.targetValue),
            child: LinearProgressIndicator(
              value: quest.fraction,
              minHeight: 8,
              borderRadius: BorderRadius.circular(context.radii.small),
            ),
          ),
          SizedBox(height: context.spacing.xs),
          Text(
            completed
                ? strings.questCompleted
                : strings.questProgress(quest.currentValue, quest.targetValue),
          ),
        ],
      ),
    );
  }
}

String _title(AppLocalizations strings, DailyQuestTemplate template) =>
    switch (template) {
      DailyQuestTemplate.completeThree => strings.questCompleteThreeTitle,
      DailyQuestTemplate.completeTwo => strings.questCompleteTwoTitle,
      DailyQuestTemplate.completeHard => strings.questCompleteHardTitle,
    };

String _description(AppLocalizations strings, DailyQuest quest) =>
    switch (quest.template) {
      DailyQuestTemplate.completeThree => strings.questCompleteThreeDescription(
        quest.targetValue,
      ),
      DailyQuestTemplate.completeTwo => strings.questCompleteTwoDescription(
        quest.targetValue,
      ),
      DailyQuestTemplate.completeHard => strings.questCompleteHardDescription,
    };

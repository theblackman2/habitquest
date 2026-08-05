import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/application/habit_preferences_controller.dart';

class OnboardingReminderScreen extends ConsumerWidget {
  const OnboardingReminderScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final preferences =
        ref.watch(habitPreferencesControllerProvider).value ??
        const HabitPreferences();
    final time = TimeOfDay(
      hour: preferences.dailyReminderMinuteOfDay ~/ 60,
      minute: preferences.dailyReminderMinuteOfDay % 60,
    );

    return Scaffold(
      appBar: AppBar(title: Text(strings.reminderSetupTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(context.spacing.lg),
          children: [
            Icon(
              Icons.notifications_active_rounded,
              size: 88,
              color: Theme.of(context).colorScheme.primary,
            ),
            SizedBox(height: context.spacing.lg),
            Text(
              strings.reminderSetupHeadline,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.spacing.sm),
            Text(
              strings.reminderSetupDescription,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.spacing.xl),
            HqCard(
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.dailyReminder),
                    subtitle: Text(strings.dailyReminderDescription),
                    value: preferences.dailyReminderEnabled,
                    onChanged: (enabled) => ref
                        .read(habitPreferencesControllerProvider.notifier)
                        .setDailyReminder(enabled: enabled),
                  ),
                  if (preferences.dailyReminderEnabled) ...[
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.schedule_rounded),
                      title: Text(strings.reminderTime),
                      trailing: Text(
                        MaterialLocalizations.of(context).formatTimeOfDay(time),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      onTap: () => _selectTime(context, ref, time),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: context.spacing.lg),
            HqCard(
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.privacy_tip_outlined,
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                  SizedBox(width: context.spacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.notificationPermissionTitle,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        SizedBox(height: context.spacing.xs),
                        Text(strings.notificationPermissionEducation),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: context.spacing.xl),
            HqButton(
              label: strings.continueAction,
              onPressed: onContinue,
              icon: Icons.arrow_forward_rounded,
              expand: true,
            ),
            HqButton(
              label: strings.notNow,
              variant: HqButtonVariant.text,
              onPressed: onContinue,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectTime(
    BuildContext context,
    WidgetRef ref,
    TimeOfDay initialTime,
  ) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (selected == null || !context.mounted) return;
    await ref
        .read(habitPreferencesControllerProvider.notifier)
        .setDailyReminder(
          enabled: true,
          minuteOfDay: selected.hour * 60 + selected.minute,
        );
  }
}

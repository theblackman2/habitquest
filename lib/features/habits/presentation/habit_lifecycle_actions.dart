import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/presentation/components/hq_button.dart';
import '../../../l10n/app_localizations.dart';
import '../application/habit_lifecycle_service.dart';
import '../application/habit_services.dart';
import '../domain/habit_models.dart';

class HabitLifecycleActions extends ConsumerWidget {
  const HabitLifecycleActions({
    required this.habit,
    required this.onChanged,
    super.key,
  });

  final Habit habit;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final today = ref.watch(currentLocalDateProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        if (habit.status == HabitStatus.active)
          HqButton(
            label: s.pauseHabit,
            variant: HqButtonVariant.text,
            onPressed: () async {
              await ref
                  .read(habitLifecycleServiceProvider)
                  .pause(habit.id, today);
              onChanged();
            },
          ),
        if (habit.status == HabitStatus.paused)
          HqButton(
            label: s.resumeHabit,
            variant: HqButtonVariant.text,
            onPressed: () async {
              await ref
                  .read(habitLifecycleServiceProvider)
                  .resume(habit.id, today);
              onChanged();
            },
          ),
        if (habit.status == HabitStatus.archived)
          HqButton(
            label: s.restoreHabit,
            variant: HqButtonVariant.text,
            onPressed: () async {
              await ref.read(habitLifecycleServiceProvider).restore(habit.id);
              onChanged();
            },
          )
        else
          HqButton(
            label: s.archiveHabit,
            variant: HqButtonVariant.text,
            onPressed: () async {
              await ref.read(habitLifecycleServiceProvider).archive(habit.id);
              onChanged();
            },
          ),
        HqButton(
          label: s.deleteHabit,
          variant: HqButtonVariant.destructive,
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(s.deleteHabitTitle),
                content: Text(s.deleteHabitDescription),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(s.cancelAction),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(s.deleteHabit),
                  ),
                ],
              ),
            );
            if (confirmed != true || !context.mounted) return;
            final service = ref.read(habitLifecycleServiceProvider);
            await service.delete(habit.id);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(s.habitDeleted),
                action: SnackBarAction(
                  label: s.undoAction,
                  onPressed: () => service.undoDelete(habit.id),
                ),
              ),
            );
            onChanged();
          },
        ),
      ],
    );
  }
}

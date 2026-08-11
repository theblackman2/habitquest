import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../core/presentation/components/hq_state_panel.dart';
import '../../../l10n/app_localizations.dart';
import '../application/habit_services.dart';
import '../domain/habit_models.dart';

class HabitLibraryScreen extends ConsumerStatefulWidget {
  const HabitLibraryScreen({required this.onOpenHabit, super.key});

  final ValueChanged<String> onOpenHabit;

  @override
  ConsumerState<HabitLibraryScreen> createState() => _HabitLibraryScreenState();
}

class _HabitLibraryScreenState extends ConsumerState<HabitLibraryScreen> {
  String _query = '';
  HabitType? _type;
  HabitStatus? _status;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final habits = ref.watch(allHabitsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s.habitLibrary)),
      body: SafeArea(
        child: habits.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => HqStatePanel(
            title: s.errorStateTitle,
            message: s.errorStateDescription,
            icon: Icons.error_outline_rounded,
          ),
          data: (values) {
            final normalized = _query.trim().toLowerCase();
            final filtered = values.where((item) {
              final habit = item.habit;
              final matchesText =
                  normalized.isEmpty ||
                  habit.name.toLowerCase().contains(normalized) ||
                  (habit.description?.toLowerCase().contains(normalized) ??
                      false);
              return matchesText &&
                  (_type == null || habit.type == _type) &&
                  (_status == null || habit.status == _status);
            }).toList();
            return ListView(
              padding: EdgeInsets.all(context.spacing.lg),
              children: [
                SearchBar(
                  hintText: s.searchHabits,
                  leading: const Icon(Icons.search_rounded),
                  onChanged: (value) => setState(() => _query = value),
                  elevation: WidgetStatePropertyAll(0.0),
                ),
                SizedBox(height: context.spacing.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: Text(s.allHabits),
                        selected: _type == null,
                        onSelected: (_) => setState(() => _type = null),
                      ),
                      ...HabitType.values.map(
                        (type) => Padding(
                          padding: EdgeInsets.only(left: context.spacing.sm),
                          child: FilterChip(
                            label: Text(_typeLabel(s, type)),
                            selected: _type == type,
                            onSelected: (_) => setState(() => _type = type),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: context.spacing.sm),
                DropdownButtonFormField<HabitStatus?>(
                  initialValue: _status,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: s.statusFilter),
                  items: [
                    DropdownMenuItem(value: null, child: Text(s.anyStatus)),
                    DropdownMenuItem(
                      value: HabitStatus.active,
                      child: Text(s.statusActive),
                    ),
                    DropdownMenuItem(
                      value: HabitStatus.paused,
                      child: Text(s.statusPaused),
                    ),
                    DropdownMenuItem(
                      value: HabitStatus.archived,
                      child: Text(s.statusArchived),
                    ),
                  ],
                  onChanged: (value) => setState(() => _status = value),
                ),
                SizedBox(height: context.spacing.lg),
                if (filtered.isEmpty)
                  HqStatePanel(
                    title: s.noHabitsFound,
                    message: s.adjustHabitFilters,
                    icon: Icons.search_off_rounded,
                  )
                else
                  ...filtered.map(
                    (item) => Padding(
                      padding: EdgeInsets.only(bottom: context.spacing.sm),
                      child: HqCard(
                        onTap: () => widget.onOpenHabit(item.habit.id),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Color(item.habit.colorValue),
                            child: const Icon(
                              Icons.flag_rounded,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(item.habit.name),
                          subtitle: Text(
                            '${_typeLabel(s, item.habit.type)} • '
                            '${_statusLabel(s, item.habit.status)}',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

String _typeLabel(AppLocalizations s, HabitType type) => switch (type) {
  HabitType.binary => s.binaryHabit,
  HabitType.numeric => s.numericHabit,
  HabitType.timed => s.timedHabit,
  HabitType.avoidance => s.avoidanceHabit,
};

String _statusLabel(AppLocalizations s, HabitStatus status) => switch (status) {
  HabitStatus.active => s.statusActive,
  HabitStatus.paused => s.statusPaused,
  HabitStatus.archived => s.statusArchived,
  HabitStatus.deleted => s.statusDeleted,
};

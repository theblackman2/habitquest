import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../core/presentation/components/hq_state_panel.dart';
import '../../../core/time/app_clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../habits/application/habit_services.dart';
import '../../habits/domain/habit_models.dart';
import '../../habits/presentation/habit_entry_actions.dart';
import '../../settings/application/habit_preferences_controller.dart';
import '../application/month_calendar_service.dart';
import '../domain/month_calendar.dart';

class MonthCalendarScreen extends ConsumerStatefulWidget {
  const MonthCalendarScreen({super.key});

  @override
  ConsumerState<MonthCalendarScreen> createState() =>
      _MonthCalendarScreenState();
}

class _MonthCalendarScreenState extends ConsumerState<MonthCalendarScreen> {
  late MonthKey _visibleMonth;
  late LocalDate _selectedDate;
  late LocalDate _weekAnchor;
  _CalendarView _view = _CalendarView.month;

  @override
  void initState() {
    super.initState();
    final now = ref.read(appClockProvider).nowUtc().toLocal();
    _visibleMonth = (year: now.year, month: now.month);
    _selectedDate = LocalDate.fromDateTime(now);
    _weekAnchor = _selectedDate;
  }

  void _showPreviousMonth() {
    setState(() {
      _visibleMonth = _visibleMonth.month == 1
          ? (year: _visibleMonth.year - 1, month: 12)
          : (year: _visibleMonth.year, month: _visibleMonth.month - 1);
      _selectedDate = LocalDate(_visibleMonth.year, _visibleMonth.month, 1);
      _weekAnchor = _selectedDate;
    });
  }

  void _showNextMonth() {
    if (!_canShowNextMonth) return;
    setState(() {
      _visibleMonth = _visibleMonth.month == 12
          ? (year: _visibleMonth.year + 1, month: 1)
          : (year: _visibleMonth.year, month: _visibleMonth.month + 1);
      _selectedDate = LocalDate(_visibleMonth.year, _visibleMonth.month, 1);
      _weekAnchor = _selectedDate;
    });
  }

  void _showPreviousWeek() => setState(() {
    _weekAnchor = _weekAnchor.addDays(-7);
    _selectedDate = _selectedDate.addDays(-7);
  });

  void _showNextWeek() {
    if (!_canShowNextWeek) return;
    setState(() {
      _weekAnchor = _weekAnchor.addDays(7);
      _selectedDate = _selectedDate.addDays(7);
    });
  }

  bool get _canShowNextMonth {
    final now = ref.read(appClockProvider).nowUtc().toLocal();
    return _visibleMonth.year < now.year ||
        (_visibleMonth.year == now.year && _visibleMonth.month < now.month);
  }

  bool get _canShowNextWeek {
    final today = LocalDate.fromDateTime(
      ref.read(appClockProvider).nowUtc().toLocal(),
    );
    return _weekAnchor.addDays(6).isBefore(today);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final preferences =
        ref.watch(habitPreferencesControllerProvider).value ??
        const HabitPreferences();
    final weekStart = _startOfWeek(_weekAnchor, preferences.weekStart);
    final month = ref.watch(monthCalendarProvider(_visibleMonth));
    final week = ref.watch(weekCalendarProvider(weekStart));
    return Scaffold(
      appBar: AppBar(title: Text(strings.calendar)),
      body: SafeArea(
        child: (_view == _CalendarView.month ? month : week).when(
          loading: () => HqLoadingPanel(label: strings.loading),
          error: (error, stackTrace) => HqStatePanel(
            icon: Icons.error_outline_rounded,
            title: strings.errorStateTitle,
            message: strings.errorStateDescription,
          ),
          data: (value) => ListView(
            padding: EdgeInsets.all(context.spacing.lg),
            children: [
              SegmentedButton<_CalendarView>(
                segments: [
                  ButtonSegment(
                    value: _CalendarView.month,
                    label: Text(strings.monthlyView),
                    icon: const Icon(Icons.calendar_view_month_rounded),
                  ),
                  ButtonSegment(
                    value: _CalendarView.week,
                    label: Text(strings.weeklyView),
                    icon: const Icon(Icons.view_week_rounded),
                  ),
                ],
                selected: {_view},
                onSelectionChanged: (selection) => setState(() {
                  _view = selection.single;
                  _weekAnchor = _selectedDate;
                }),
              ),
              SizedBox(height: context.spacing.lg),
              if (value is MonthCalendar) ...[
                _MonthHeader(
                  calendar: value,
                  canShowNextMonth: _canShowNextMonth,
                  onPrevious: _showPreviousMonth,
                  onNext: _showNextMonth,
                ),
                SizedBox(height: context.spacing.lg),
                HqCard(
                  child: MonthCalendarGrid(
                    calendar: value,
                    selectedDate: _selectedDate,
                    onSelected: _selectDate,
                  ),
                ),
              ] else if (value is WeekCalendar) ...[
                _WeekHeader(
                  calendar: value,
                  canShowNextWeek: _canShowNextWeek,
                  onPrevious: _showPreviousWeek,
                  onNext: _showNextWeek,
                ),
                SizedBox(height: context.spacing.lg),
                HqCard(
                  child: WeekCalendarGrid(
                    calendar: value,
                    selectedDate: _selectedDate,
                    onSelected: _selectDate,
                  ),
                ),
              ],
              SizedBox(height: context.spacing.lg),
              const MonthCalendarLegend(),
              SizedBox(height: context.spacing.xl),
              SelectedHistoryDayPanel(date: _selectedDate),
            ],
          ),
        ),
      ),
    );
  }

  void _selectDate(LocalDate date) {
    setState(() {
      _selectedDate = date;
      _weekAnchor = date;
    });
  }
}

enum _CalendarView { month, week }

class _WeekHeader extends StatelessWidget {
  const _WeekHeader({
    required this.calendar,
    required this.canShowNextWeek,
    required this.onPrevious,
    required this.onNext,
  });

  final WeekCalendar calendar;
  final bool canShowNextWeek;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final localizations = MaterialLocalizations.of(context);
    final start = calendar.startDate;
    final end = calendar.endDate;
    final label = strings.weekDateRange(
      localizations.formatShortDate(
        DateTime(start.year, start.month, start.day),
      ),
      localizations.formatShortDate(DateTime(end.year, end.month, end.day)),
    );
    return Row(
      children: [
        IconButton(
          key: const Key('calendar-previous-week'),
          tooltip: strings.previousWeek,
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        IconButton(
          key: const Key('calendar-next-week'),
          tooltip: strings.nextWeek,
          onPressed: canShowNextWeek ? onNext : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class WeekCalendarGrid extends StatelessWidget {
  const WeekCalendarGrid({
    required this.calendar,
    required this.selectedDate,
    required this.onSelected,
    super.key,
  });

  final WeekCalendar calendar;
  final LocalDate selectedDate;
  final ValueChanged<LocalDate> onSelected;

  @override
  Widget build(BuildContext context) {
    final weekdayLabels = MaterialLocalizations.of(context).narrowWeekdays;
    return Row(
      key: const Key('week-calendar-grid'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final day in calendar.days)
          Expanded(
            child: Column(
              children: [
                ExcludeSemantics(
                  child: Text(
                    weekdayLabels[day.date.weekday % 7],
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
                AspectRatio(
                  aspectRatio: 0.72,
                  child: _CalendarDayCell(
                    summary: day,
                    selected: selectedDate == day.date,
                    onTap: () => onSelected(day.date),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class SelectedHistoryDayPanel extends ConsumerWidget {
  const SelectedHistoryDayPanel({required this.date, super.key});

  final LocalDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final value = ref.watch(historyDayProvider(date));
    final preferences =
        ref.watch(habitPreferencesControllerProvider).value ??
        const HabitPreferences();
    final today = ref.watch(currentLocalDateProvider);
    final editable = isHistoryDateEditable(date, today, preferences);
    final formattedDate = MaterialLocalizations.of(
      context,
    ).formatFullDate(DateTime(date.year, date.month, date.day));
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.selectedDayTitle(formattedDate),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (!editable) ...[
            SizedBox(height: context.spacing.sm),
            Row(
              children: [
                const Icon(Icons.lock_outline_rounded, size: 18),
                SizedBox(width: context.spacing.sm),
                Expanded(child: Text(strings.historyEditingUnavailable)),
              ],
            ),
          ],
          SizedBox(height: context.spacing.md),
          value.when(
            loading: () => HqLoadingPanel(label: strings.loading),
            error: (error, stackTrace) => Text(strings.errorStateDescription),
            data: (day) {
              if (day.items.isEmpty) {
                return Text(strings.noScheduledHabitsDay);
              }
              return Column(
                children: [
                  for (final item in day.items)
                    Padding(
                      padding: EdgeInsets.only(bottom: context.spacing.sm),
                      child: HqCard(
                        child: Row(
                          children: [
                            Icon(
                              _entryIcon(item.entry),
                              color: Color(item.aggregate.habit.colorValue),
                            ),
                            SizedBox(width: context.spacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.aggregate.habit.name,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  Text(_entryStatus(strings, item.entry)),
                                ],
                              ),
                            ),
                            if (editable)
                              HabitEntryActionsButton(
                                habitId: item.aggregate.habit.id,
                                date: date,
                                compact: true,
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

bool isHistoryDateEditable(
  LocalDate date,
  LocalDate today,
  HabitPreferences preferences,
) {
  if (date.isAfter(today)) return false;
  final age = today.daysSince(date);
  return switch (preferences.historicalEditingWindow) {
    HistoricalEditingWindow.allHistory => true,
    HistoricalEditingWindow.lastSevenDays => age <= 6,
    HistoricalEditingWindow.disabled => age == 0,
  };
}

LocalDate _startOfWeek(LocalDate date, WeekStart weekStart) {
  final first = weekStart == WeekStart.monday
      ? DateTime.monday
      : DateTime.sunday;
  return date.addDays(-((date.weekday - first + 7) % 7));
}

IconData _entryIcon(HabitEntry? entry) => switch (entry?.status) {
  HabitEntryStatus.completed => Icons.check_circle_rounded,
  HabitEntryStatus.partial => Icons.timelapse_rounded,
  HabitEntryStatus.skipped => Icons.fast_forward_rounded,
  HabitEntryStatus.failed => Icons.cancel_rounded,
  null => Icons.radio_button_unchecked_rounded,
};

String _entryStatus(AppLocalizations strings, HabitEntry? entry) =>
    switch (entry?.status) {
      HabitEntryStatus.completed => strings.historyCompleted,
      HabitEntryStatus.partial => strings.historyPartial,
      HabitEntryStatus.skipped => strings.historySkipped,
      HabitEntryStatus.failed => strings.historyMissed,
      null => strings.historyPending,
    };

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.calendar,
    required this.canShowNextMonth,
    required this.onPrevious,
    required this.onNext,
  });

  final MonthCalendar calendar;
  final bool canShowNextMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final monthName = MaterialLocalizations.of(
      context,
    ).formatMonthYear(DateTime(calendar.year, calendar.month));
    return Row(
      children: [
        IconButton(
          key: const Key('calendar-previous-month'),
          tooltip: strings.previousMonth,
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Text(
            monthName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        IconButton(
          key: const Key('calendar-next-month'),
          tooltip: strings.nextMonth,
          onPressed: canShowNextMonth ? onNext : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class MonthCalendarGrid extends StatelessWidget {
  const MonthCalendarGrid({
    required this.calendar,
    this.selectedDate,
    this.onSelected,
    super.key,
  });

  final MonthCalendar calendar;
  final LocalDate? selectedDate;
  final ValueChanged<LocalDate>? onSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final weekdayLabels = _orderedWeekdays(
      localizations.narrowWeekdays,
      calendar.firstWeekday,
    );
    final firstDate = DateTime(calendar.year, calendar.month);
    final leadingCells = (firstDate.weekday - calendar.firstWeekday + 7) % 7;
    final cells = <Widget>[
      for (final label in weekdayLabels)
        Center(
          child: ExcludeSemantics(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      for (var index = 0; index < leadingCells; index++)
        const SizedBox.shrink(),
      for (final day in calendar.days)
        _CalendarDayCell(
          summary: day,
          selected: selectedDate == day.date,
          onTap: onSelected == null ? null : () => onSelected!(day.date),
        ),
    ];
    final trailingCells = (7 - (cells.length % 7)) % 7;
    cells.addAll(List.filled(trailingCells, const SizedBox.shrink()));
    return GridView.count(
      key: const Key('month-calendar-grid'),
      crossAxisCount: 7,
      childAspectRatio: 0.84,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      children: cells,
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.summary,
    required this.selected,
    this.onTap,
  });

  final CalendarDaySummary summary;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final date = DateTime(
      summary.date.year,
      summary.date.month,
      summary.date.day,
    );
    final formattedDate = MaterialLocalizations.of(
      context,
    ).formatFullDate(date);
    final label = summary.state == CalendarDayState.none
        ? strings.calendarDayNoActivity(formattedDate)
        : strings.calendarDayProgress(
            formattedDate,
            summary.percentage,
            summary.scheduled,
          );
    final (background, foreground) = switch (summary.state) {
      CalendarDayState.complete => (
        context.habitQuestColors.successSurface,
        colors.onSurface,
      ),
      CalendarDayState.partial => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      CalendarDayState.missed => (
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      CalendarDayState.none => (
        colors.surfaceContainerLow,
        colors.onSurfaceVariant,
      ),
    };
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.all(context.spacing.xs),
        child: InkWell(
          key: Key('calendar-day-${summary.date}'),
          borderRadius: BorderRadius.circular(context.radii.medium),
          onTap: onTap,
          child: AnimatedContainer(
            duration: context.motion.fast,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(context.radii.medium),
              border: Border.all(
                color: selected ? colors.primary : Colors.transparent,
                width: 2,
              ),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${summary.date.day}',
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: foreground),
                ),
                if (summary.state != CalendarDayState.none) ...[
                  SizedBox(height: context.spacing.xs),
                  Container(
                    width: 16,
                    height: 3,
                    decoration: BoxDecoration(
                      color: _indicatorColor(context, summary.state),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MonthCalendarLegend extends StatelessWidget {
  const MonthCalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: strings.calendarLegend,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: context.spacing.lg,
        runSpacing: context.spacing.sm,
        children: [
          _LegendItem(
            color: _indicatorColor(context, CalendarDayState.complete),
            label: strings.completedDay,
          ),
          _LegendItem(
            color: _indicatorColor(context, CalendarDayState.partial),
            label: strings.partialDay,
          ),
          _LegendItem(
            color: _indicatorColor(context, CalendarDayState.missed),
            label: strings.missedDay,
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: context.spacing.sm),
        Text(label),
      ],
    );
  }
}

List<String> _orderedWeekdays(List<String> sundayFirst, int firstWeekday) {
  if (firstWeekday == DateTime.sunday) return sundayFirst;
  return [...sundayFirst.skip(1), sundayFirst.first];
}

Color _indicatorColor(BuildContext context, CalendarDayState state) {
  final colors = Theme.of(context).colorScheme;
  return switch (state) {
    CalendarDayState.complete => context.habitQuestColors.questEnd,
    CalendarDayState.partial => colors.secondary,
    CalendarDayState.missed => colors.error,
    CalendarDayState.none => colors.outlineVariant,
  };
}

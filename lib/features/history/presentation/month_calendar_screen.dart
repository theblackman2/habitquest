import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../core/presentation/components/hq_state_panel.dart';
import '../../../core/time/app_clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../habits/domain/habit_models.dart';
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
  LocalDate? _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = ref.read(appClockProvider).nowUtc().toLocal();
    _visibleMonth = (year: now.year, month: now.month);
  }

  void _showPreviousMonth() {
    setState(() {
      _visibleMonth = _visibleMonth.month == 1
          ? (year: _visibleMonth.year - 1, month: 12)
          : (year: _visibleMonth.year, month: _visibleMonth.month - 1);
      _selectedDate = null;
    });
  }

  void _showNextMonth() {
    if (!_canShowNextMonth) return;
    setState(() {
      _visibleMonth = _visibleMonth.month == 12
          ? (year: _visibleMonth.year + 1, month: 1)
          : (year: _visibleMonth.year, month: _visibleMonth.month + 1);
      _selectedDate = null;
    });
  }

  bool get _canShowNextMonth {
    final now = ref.read(appClockProvider).nowUtc().toLocal();
    return _visibleMonth.year < now.year ||
        (_visibleMonth.year == now.year && _visibleMonth.month < now.month);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final calendar = ref.watch(monthCalendarProvider(_visibleMonth));
    return Scaffold(
      appBar: AppBar(title: Text(strings.calendar)),
      body: SafeArea(
        child: calendar.when(
          loading: () => HqLoadingPanel(label: strings.loading),
          error: (error, stackTrace) => HqStatePanel(
            icon: Icons.error_outline_rounded,
            title: strings.errorStateTitle,
            message: strings.errorStateDescription,
          ),
          data: (value) => ListView(
            padding: EdgeInsets.all(context.spacing.lg),
            children: [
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
                  onSelected: (date) => setState(() => _selectedDate = date),
                ),
              ),
              SizedBox(height: context.spacing.lg),
              const MonthCalendarLegend(),
            ],
          ),
        ),
      ),
    );
  }
}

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

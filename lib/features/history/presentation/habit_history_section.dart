import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../core/presentation/components/hq_state_panel.dart';
import '../../../l10n/app_localizations.dart';
import '../../habits/domain/habit_models.dart';
import '../../gamification/domain/streak_service.dart';
import '../application/habit_history_service.dart';
import '../domain/habit_history.dart';

class HabitHistorySection extends ConsumerWidget {
  const HabitHistorySection({required this.habitId, super.key});

  final String habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    return ref
        .watch(habitHistoryProvider(habitId))
        .when(
          loading: () => HqLoadingPanel(label: strings.loading),
          error: (error, stackTrace) => HqStatePanel(
            icon: Icons.error_outline_rounded,
            title: strings.errorStateTitle,
            message: strings.errorStateDescription,
          ),
          data: (history) => history == null
              ? const SizedBox.shrink()
              : HabitHistoryView(history: history),
        );
  }
}

class HabitHistoryView extends StatelessWidget {
  const HabitHistoryView({required this.history, super.key});

  final HabitHistory history;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HabitStatisticsSummary(statistics: history.statistics),
        SizedBox(height: context.spacing.xl),
        HqCard(
          key: const Key('habit-history-card'),
          padding: EdgeInsets.all(context.spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.habitHistoryTitle,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: context.spacing.xs),
              Text(
                strings.lastTwelveWeeks,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: context.spacing.lg),
              HabitHeatmap(days: history.days),
              SizedBox(height: context.spacing.lg),
              Divider(color: Theme.of(context).colorScheme.outlineVariant),
              SizedBox(height: context.spacing.md),
              const _HabitHeatmapLegend(),
            ],
          ),
        ),
        SizedBox(height: context.spacing.xl),
        Text(
          strings.recentEntries,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        SizedBox(height: context.spacing.sm),
        if (history.entries.isEmpty)
          HqCard(
            key: const Key('habit-history-empty-state'),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
            child: Row(
              children: [
                Icon(
                  Icons.auto_graph_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                SizedBox(width: context.spacing.md),
                Expanded(child: Text(strings.noHabitHistory)),
              ],
            ),
          )
        else
          PaginatedHabitTimeline(
            habitId: history.aggregate.habit.id,
            unit: history.aggregate.habit.unit,
          ),
      ],
    );
  }
}

class PaginatedHabitTimeline extends ConsumerStatefulWidget {
  const PaginatedHabitTimeline({
    required this.habitId,
    required this.unit,
    super.key,
  });

  final String habitId;
  final String? unit;

  @override
  ConsumerState<PaginatedHabitTimeline> createState() =>
      _PaginatedHabitTimelineState();
}

class _PaginatedHabitTimelineState
    extends ConsumerState<PaginatedHabitTimeline> {
  static const _pageSize = 20;
  final _entries = <HabitEntry>[];
  bool _loading = false;
  bool _hasMore = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_loadMore);
  }

  Future<void> _loadMore() async {
    if (!mounted || _loading || !_hasMore) return;
    setState(() {
      _loading = true;
    });
    final key = (
      habitId: widget.habitId,
      offset: _entries.length,
      limit: _pageSize,
    );
    if (_error != null) ref.invalidate(habitEntryPageProvider(key));
    _error = null;
    try {
      final page = await ref.read(habitEntryPageProvider(key).future);
      if (!mounted) return;
      setState(() {
        _entries.addAll(page);
        _hasMore = page.length == _pageSize;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    if (_entries.isEmpty && _loading) {
      return HqLoadingPanel(label: strings.loading);
    }
    if (_entries.isEmpty && _error != null) {
      return Text(strings.errorStateDescription);
    }
    return Column(
      children: [
        for (final entry in _entries)
          _HistoryEntryTile(entry: entry, unit: widget.unit),
        if (_hasMore || _error != null)
          TextButton.icon(
            key: const Key('habit-history-load-more'),
            onPressed: _loading ? null : _loadMore,
            icon: _loading
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.expand_more_rounded),
            label: Text(strings.loadMoreEntries),
          ),
      ],
    );
  }
}

class _HabitStatisticsSummary extends StatelessWidget {
  const _HabitStatisticsSummary({required this.statistics});

  final HabitStatistics statistics;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final streak = switch (statistics.currentStreak.unit) {
      HabitStreakUnit.days => strings.habitDayStreak(
        statistics.currentStreak.count,
      ),
      HabitStreakUnit.weeks => strings.habitWeekStreak(
        statistics.currentStreak.count,
      ),
      HabitStreakUnit.months => strings.habitMonthStreak(
        statistics.currentStreak.count,
      ),
    };
    return HqCard(
      key: const Key('habit-statistics-card'),
      padding: EdgeInsets.symmetric(
        horizontal: context.spacing.sm,
        vertical: context.spacing.lg,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _HabitStatistic(
                icon: Icons.check_circle_outline_rounded,
                label: strings.totalCompletionsStatistic,
                value: '${statistics.totalCompletions}',
              ),
            ),
            const VerticalDivider(),
            Expanded(
              child: _HabitStatistic(
                icon: Icons.donut_large_rounded,
                label: strings.habitCompletionRate,
                value: '${statistics.completionPercentage}%',
              ),
            ),
            const VerticalDivider(),
            Expanded(
              child: _HabitStatistic(
                icon: Icons.local_fire_department_outlined,
                label: strings.currentStreakStatistic,
                value: streak,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitStatistic extends StatelessWidget {
  const _HabitStatistic({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.spacing.xs),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            SizedBox(height: context.spacing.sm),
            SizedBox(
              width: double.infinity,
              height: 28,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  maxLines: 1,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            SizedBox(height: context.spacing.xs),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HabitHeatmap extends StatelessWidget {
  const HabitHeatmap({required this.days, super.key});

  final List<HabitHeatmapDay> days;

  @override
  Widget build(BuildContext context) {
    assert(days.length == 84);
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).habitHeatmapLabel,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                for (var day = 0; day < 7; day++)
                  SizedBox(
                    height: 22,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        DateFormat.E(
                          Localizations.localeOf(context).toLanguageTag(),
                        ).format(
                          DateTime(
                            days[day].date.year,
                            days[day].date.month,
                            days[day].date.day,
                          ),
                        )[0],
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: context.spacing.sm),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var week = 0; week < 12; week++)
                    Padding(
                      padding: EdgeInsets.only(right: context.spacing.xs),
                      child: Column(
                        children: [
                          for (var day = 0; day < 7; day++)
                            _HeatmapCell(value: days[(week * 7) + day]),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeatmapCell extends StatelessWidget {
  const _HeatmapCell({required this.value});

  final HabitHeatmapDay value;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final date = MaterialLocalizations.of(context).formatFullDate(
      DateTime(value.date.year, value.date.month, value.date.day),
    );
    final state = _stateLabel(strings, value.state);
    return Semantics(
      label: strings.habitHeatmapDay(date, state),
      excludeSemantics: true,
      child: Tooltip(
        message: strings.habitHeatmapDay(date, state),
        child: Container(
          key: Key('heatmap-${value.date}'),
          width: 18,
          height: 18,
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: _stateColor(context, value.state),
            borderRadius: BorderRadius.circular(context.radii.small / 2),
            border: Border.all(
              color: value.state == HabitHeatmapState.unscheduled
                  ? Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1)
                  : Colors.transparent,
            ),
          ),
        ),
      ),
    );
  }
}

class _HabitHeatmapLegend extends StatelessWidget {
  const _HabitHeatmapLegend();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - context.spacing.md) / 2;
        return Wrap(
          spacing: context.spacing.md,
          runSpacing: context.spacing.sm,
          children: [
            for (final state in [
              HabitHeatmapState.completed,
              HabitHeatmapState.partial,
              HabitHeatmapState.missed,
              HabitHeatmapState.skipped,
              HabitHeatmapState.paused,
            ])
              SizedBox(
                width: itemWidth,
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _stateColor(context, state),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: context.spacing.xs),
                    Expanded(
                      child: Text(
                        _stateLabel(strings, state),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HistoryEntryTile extends StatelessWidget {
  const _HistoryEntryTile({required this.entry, this.unit});

  final HabitEntry entry;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final date = MaterialLocalizations.of(context).formatMediumDate(
      DateTime(
        entry.logicalDate.year,
        entry.logicalDate.month,
        entry.logicalDate.day,
      ),
    );
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(_entryIcon(entry.status)),
      title: Text(date),
      subtitle: Text(
        [
          _stateLabel(strings, _entryState(entry.status)),
          if (entry.numericValue case final value?)
            strings.historyEntryAmount(numberFormat.format(value), unit ?? ''),
          if (entry.durationSeconds case final seconds?)
            strings.historyEntryMinutes((seconds / 60).round()),
          ?entry.note,
        ].join(' · '),
      ),
    );
  }
}

HabitHeatmapState _entryState(HabitEntryStatus status) => switch (status) {
  HabitEntryStatus.completed => HabitHeatmapState.completed,
  HabitEntryStatus.partial => HabitHeatmapState.partial,
  HabitEntryStatus.skipped => HabitHeatmapState.skipped,
  HabitEntryStatus.failed => HabitHeatmapState.missed,
};

IconData _entryIcon(HabitEntryStatus status) => switch (status) {
  HabitEntryStatus.completed => Icons.check_circle_rounded,
  HabitEntryStatus.partial => Icons.timelapse_rounded,
  HabitEntryStatus.skipped => Icons.fast_forward_rounded,
  HabitEntryStatus.failed => Icons.cancel_rounded,
};

String _stateLabel(AppLocalizations strings, HabitHeatmapState state) =>
    switch (state) {
      HabitHeatmapState.unscheduled => strings.heatmapUnscheduled,
      HabitHeatmapState.missed => strings.historyMissed,
      HabitHeatmapState.partial => strings.historyPartial,
      HabitHeatmapState.completed => strings.historyCompleted,
      HabitHeatmapState.skipped => strings.historySkipped,
      HabitHeatmapState.paused => strings.heatmapPaused,
    };

Color _stateColor(BuildContext context, HabitHeatmapState state) {
  final colors = Theme.of(context).colorScheme;
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return switch (state) {
    HabitHeatmapState.completed =>
      isDark ? const Color(0xFF35C79A) : const Color(0xFF087F62),
    HabitHeatmapState.partial =>
      isDark ? const Color(0xFFCE9FE8) : const Color(0xFF8052A0),
    HabitHeatmapState.missed =>
      isDark ? const Color(0xFFFF8585) : const Color(0xFFB93C47),
    HabitHeatmapState.skipped =>
      isDark ? const Color(0xFFF2B880) : const Color(0xFFA45A19),
    HabitHeatmapState.paused =>
      isDark ? const Color(0xFF8F929D) : const Color(0xFF686B75),
    HabitHeatmapState.unscheduled => colors.surfaceContainerHighest,
  };
}

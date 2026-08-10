import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../habits/domain/habit_models.dart';
import '../application/statistics_providers.dart';
import '../domain/overview_statistics.dart';

class CompletionChartPanel extends ConsumerWidget {
  const CompletionChartPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final range = ref.watch(statisticsTimeRangeProvider);
    final chart = ref.watch(completionChartProvider);
    return HqCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.completionChartTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(height: context.spacing.md),
          DropdownButtonFormField<StatisticsTimeRange>(
            key: const Key('statistics-time-range'),
            initialValue: range,
            decoration: InputDecoration(labelText: strings.timeRangeLabel),
            items: [
              for (final value in StatisticsTimeRange.values)
                DropdownMenuItem(
                  value: value,
                  child: Text(_rangeLabel(strings, value)),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                ref.read(statisticsTimeRangeProvider.notifier).select(value);
              }
            },
          ),
          SizedBox(height: context.spacing.lg),
          chart.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, stackTrace) => Text(strings.errorStateDescription),
            data: (value) => CompletionBarChart(data: value),
          ),
        ],
      ),
    );
  }
}

class CompletionBarChart extends StatelessWidget {
  const CompletionBarChart({required this.data, super.key});

  final CompletionChartData data;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    if (data.buckets.isEmpty) return Text(strings.noCompletionData);
    final start = LocalDate.parse(data.buckets.first.startDate);
    final end = LocalDate.parse(data.buckets.last.endDate);
    final localizations = MaterialLocalizations.of(context);
    return Semantics(
      container: true,
      image: true,
      excludeSemantics: true,
      label: strings.completionChartSummary(
        data.totalCompletions,
        _rangeLabel(strings, data.range),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            width: double.infinity,
            child: CustomPaint(
              painter: _CompletionChartPainter(
                buckets: data.buckets,
                barColor: Theme.of(context).colorScheme.primary,
                gridColor: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          SizedBox(height: context.spacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localizations.formatShortDate(
                  DateTime(start.year, start.month, start.day),
                ),
              ),
              Text(
                localizations.formatShortDate(
                  DateTime(end.year, end.month, end.day),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompletionChartPainter extends CustomPainter {
  const _CompletionChartPainter({
    required this.buckets,
    required this.barColor,
    required this.gridColor,
  });

  final List<CompletionChartBucket> buckets;
  final Color barColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var line = 0; line <= 4; line++) {
      final y = (size.height / 4) * line;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final maximum = buckets.fold<int>(
      1,
      (value, bucket) => math.max(value, bucket.completions),
    );
    final slot = size.width / buckets.length;
    final barWidth = math.max(2.0, slot * 0.64);
    final paint = Paint()..color = barColor;
    for (var index = 0; index < buckets.length; index++) {
      final height = (buckets[index].completions / maximum) * size.height;
      final left = (slot * index) + ((slot - barWidth) / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, size.height - height, barWidth, height),
          const Radius.circular(3),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CompletionChartPainter oldDelegate) {
    return oldDelegate.buckets != buckets ||
        oldDelegate.barColor != barColor ||
        oldDelegate.gridColor != gridColor;
  }
}

String _rangeLabel(AppLocalizations strings, StatisticsTimeRange range) =>
    switch (range) {
      StatisticsTimeRange.sevenDays => strings.lastSevenDays,
      StatisticsTimeRange.thirtyDays => strings.lastThirtyDays,
      StatisticsTimeRange.twelveWeeks => strings.lastTwelveWeeks,
    };

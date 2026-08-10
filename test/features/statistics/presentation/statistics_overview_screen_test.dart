import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/statistics/application/statistics_providers.dart';
import 'package:habitquest/features/statistics/domain/overview_statistics.dart';
import 'package:habitquest/features/statistics/presentation/statistics_overview_screen.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('renders localized, accessible overview statistics', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          overviewStatisticsProvider.overrideWith(
            (ref) => Stream.value(
              const OverviewStatistics(
                activeHabits: 5,
                totalCompletions: 12345,
                totalExperience: 850,
                periodCompletions: 8,
                trackedDays: 42,
              ),
            ),
          ),
          completionChartProvider.overrideWith(
            (ref) => Stream.value(
              const CompletionChartData(
                range: StatisticsTimeRange.sevenDays,
                buckets: [
                  CompletionChartBucket(
                    startDate: '2026-08-04',
                    endDate: '2026-08-04',
                    completions: 2,
                  ),
                  CompletionChartBucket(
                    startDate: '2026-08-05',
                    endDate: '2026-08-10',
                    completions: 3,
                  ),
                ],
              ),
            ),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(
            brightness: Brightness.dark,
            accent: HabitQuestAccent.blue,
            reducedMotion: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const StatisticsOverviewScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your progress at a glance'), findsOneWidget);
    expect(find.text('12,345'), findsOneWidget);
    expect(find.bySemanticsLabel('Total XP: 850'), findsOneWidget);
    expect(find.text('Days with activity'), findsOneWidget);
    expect(find.text('Completion trend'), findsOneWidget);
    expect(
      find.bySemanticsLabel('5 completions in the Last 7 days'),
      findsOneWidget,
    );
  });
}

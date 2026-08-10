import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/history/domain/month_calendar.dart';
import 'package:habitquest/features/history/presentation/month_calendar_screen.dart';
import 'package:habitquest/features/settings/application/habit_preferences_controller.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('renders localized completion indicators and semantic labels', (
    tester,
  ) async {
    await _pumpGrid(tester, calendar: _calendar());

    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Partial'), findsOneWidget);
    expect(find.text('Missed'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Monday, August 3, 2026: 100% complete across 2 scheduled habits',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Thursday, August 6, 2026: no habits scheduled'),
      findsOneWidget,
    );
  });

  testWidgets('uses French labels and supports selection without color alone', (
    tester,
  ) async {
    LocalDate? selected;
    await _pumpGrid(
      tester,
      locale: const Locale('fr'),
      calendar: _calendar(),
      onSelected: (date) => selected = date,
    );

    expect(find.text('Terminée'), findsOneWidget);
    expect(find.text('Partielle'), findsOneWidget);
    await tester.tap(find.byKey(const Key('calendar-day-2026-08-04')));
    expect(selected, LocalDate(2026, 8, 4));
    expect(
      find.bySemanticsLabel(
        'mardi 4 août 2026 : 50 % terminés sur 2 habitudes planifiées',
      ),
      findsOneWidget,
    );
  });

  testWidgets('weekly grid spans seven days and reports selection', (
    tester,
  ) async {
    LocalDate? selected;
    final month = _calendar();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAppTheme(
          brightness: Brightness.dark,
          accent: HabitQuestAccent.teal,
          reducedMotion: true,
        ),
        home: Scaffold(
          body: WeekCalendarGrid(
            calendar: WeekCalendar(
              startDate: LocalDate(2026, 8, 3),
              days: month.days.sublist(2, 9),
            ),
            selectedDate: LocalDate(2026, 8, 3),
            onSelected: (date) => selected = date,
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('week-calendar-grid')), findsOneWidget);
    await tester.tap(find.byKey(const Key('calendar-day-2026-08-05')));
    expect(selected, LocalDate(2026, 8, 5));
  });

  test(
    'historical editing window allows exactly the most recent seven days',
    () {
      final today = LocalDate(2026, 8, 10);
      const preferences = HabitPreferences();

      expect(
        isHistoryDateEditable(LocalDate(2026, 8, 4), today, preferences),
        isTrue,
      );
      expect(
        isHistoryDateEditable(LocalDate(2026, 8, 3), today, preferences),
        isFalse,
      );
      expect(
        isHistoryDateEditable(LocalDate(2026, 8, 11), today, preferences),
        isFalse,
      );
    },
  );
}

Future<void> _pumpGrid(
  WidgetTester tester, {
  required MonthCalendar calendar,
  Locale locale = const Locale('en'),
  ValueChanged<LocalDate>? onSelected,
}) {
  return tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAppTheme(
        brightness: Brightness.light,
        accent: HabitQuestAccent.violet,
        reducedMotion: true,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              MonthCalendarGrid(calendar: calendar, onSelected: onSelected),
              const MonthCalendarLegend(),
            ],
          ),
        ),
      ),
    ),
  );
}

MonthCalendar _calendar() {
  return MonthCalendar(
    year: 2026,
    month: 8,
    firstWeekday: DateTime.monday,
    days: [
      for (var day = 1; day <= 31; day++)
        CalendarDaySummary(
          date: LocalDate(2026, 8, day),
          scheduled: switch (day) {
            3 || 4 || 5 => 2,
            _ => 0,
          },
          completed: switch (day) {
            3 => 2,
            4 => 1,
            _ => 0,
          },
          completedEquivalent: switch (day) {
            3 => 2,
            4 => 1,
            _ => 0,
          },
        ),
    ],
  );
}

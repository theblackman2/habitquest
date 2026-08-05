import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/habits/application/habit_services.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/habits/presentation/binary_habit_form_screen.dart';
import 'package:habitquest/features/habits/presentation/avoidance_habit_form_screen.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('validates and submits a daily binary habit', (tester) async {
    final commands = _RecordingHabitCommandService();
    var saved = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitCommandServiceProvider.overrideWithValue(commands),
          currentLocalDateProvider.overrideWithValue(LocalDate(2026, 8, 5)),
        ],
        child: _testApp(BinaryHabitFormScreen(onSaved: () => saved = true)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.fling(find.byType(ListView), const Offset(0, -1000), 1000);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create habit'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a habit name.'), findsOneWidget);

    await tester.fling(find.byType(ListView), const Offset(0, 1000), 1000);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Morning walk');
    await tester.fling(find.byType(ListView), const Offset(0, -1000), 1000);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create habit'));
    await tester.pumpAndSettle();

    expect(commands.created?.name, 'Morning walk');
    expect(commands.created?.startDate, LocalDate(2026, 8, 5));
    expect(commands.created?.isDaily, isTrue);
    expect(saved, isTrue);
  });

  testWidgets('editing exposes binary completion for the logical date', (
    tester,
  ) async {
    final completion = _RecordingCompletionService();
    final initial = _aggregate();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitCommandServiceProvider.overrideWithValue(
            _RecordingHabitCommandService(),
          ),
          completionServiceProvider.overrideWithValue(completion),
          currentLocalDateProvider.overrideWithValue(LocalDate(2026, 8, 5)),
        ],
        child: _testApp(
          BinaryHabitFormScreen(initial: initial, onSaved: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.fling(find.byType(ListView), const Offset(0, -1200), 1000);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete today'));
    await tester.pumpAndSettle();

    expect(completion.habitId, initial.habit.id);
    expect(completion.date, LocalDate(2026, 8, 5));
    expect(find.text('Habit completed!'), findsOneWidget);
  });

  testWidgets('avoidance success requires explicit confirmation', (
    tester,
  ) async {
    final completion = _RecordingCompletionService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitCommandServiceProvider.overrideWithValue(
            _RecordingHabitCommandService(),
          ),
          completionServiceProvider.overrideWithValue(completion),
          currentLocalDateProvider.overrideWithValue(LocalDate(2026, 8, 5)),
        ],
        child: _testApp(
          AvoidanceHabitFormScreen(
            initial: _avoidanceAggregate(),
            onSaved: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('I avoided it today'));
    await tester.pumpAndSettle();
    expect(completion.avoidanceConfirmed, isFalse);

    await tester.tap(find.text('Confirm success'));
    await tester.pumpAndSettle();
    expect(completion.avoidanceConfirmed, isTrue);
  });
}

Widget _testApp(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(
      brightness: Brightness.light,
      accent: HabitQuestAccent.violet,
      reducedMotion: true,
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

final class _RecordingHabitCommandService implements HabitCommandService {
  BinaryHabitDraft? created;
  BinaryHabitDraft? updated;

  @override
  Future<HabitAggregate> createAvoidance(AvoidanceHabitDraft draft) {
    throw UnimplementedError();
  }

  @override
  Future<HabitAggregate> createBinary(BinaryHabitDraft draft) async {
    created = draft;
    return _aggregate();
  }

  @override
  Future<HabitAggregate> createNumeric(NumericHabitDraft draft) {
    throw UnimplementedError();
  }

  @override
  Future<HabitAggregate> createTimed(TimedHabitDraft draft) {
    throw UnimplementedError();
  }

  @override
  Future<HabitAggregate> updateAvoidance({
    required HabitAggregate existing,
    required AvoidanceHabitDraft draft,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<HabitAggregate> updateBinary({
    required HabitAggregate existing,
    required BinaryHabitDraft draft,
  }) async {
    updated = draft;
    return existing;
  }

  @override
  Future<HabitAggregate> updateNumeric({
    required HabitAggregate existing,
    required NumericHabitDraft draft,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<HabitAggregate> updateTimed({
    required HabitAggregate existing,
    required TimedHabitDraft draft,
  }) {
    throw UnimplementedError();
  }
}

final class _RecordingCompletionService implements CompletionService {
  String? habitId;
  LocalDate? date;
  bool avoidanceConfirmed = false;

  @override
  Future<HabitEntry> confirmAvoidanceSuccess({
    required String habitId,
    required LocalDate logicalDate,
  }) {
    avoidanceConfirmed = true;
    final now = DateTime.utc(2026, 8, 5);
    return Future.value(
      HabitEntry(
        id: 'avoid-entry',
        habitId: habitId,
        logicalDate: logicalDate,
        status: HabitEntryStatus.completed,
        completedAt: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  @override
  Future<HabitEntry> completeBinary({
    required String habitId,
    required LocalDate logicalDate,
  }) async {
    this.habitId = habitId;
    date = logicalDate;
    final now = DateTime.utc(2026, 8, 5);
    return HabitEntry(
      id: 'entry-1',
      habitId: habitId,
      logicalDate: logicalDate,
      status: HabitEntryStatus.completed,
      completedAt: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  Future<HabitEntry> recordNumeric({
    required String habitId,
    required LocalDate logicalDate,
    required double value,
  }) {
    throw UnimplementedError();
  }
}

HabitAggregate _aggregate() {
  final now = DateTime.utc(2026, 8, 5);
  final habit = Habit(
    id: 'habit-1',
    name: 'Read',
    type: HabitType.binary,
    iconCode: 'book',
    colorValue: 0xFF6C5CE7,
    difficulty: HabitDifficulty.easy,
    startDate: LocalDate(2026, 8, 5),
    status: HabitStatus.active,
    createdAt: now,
    updatedAt: now,
  );
  return HabitAggregate(
    habit: habit,
    schedule: HabitSchedule.daily(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}

HabitAggregate _avoidanceAggregate() {
  final base = _aggregate();
  final habit = Habit(
    id: base.habit.id,
    name: 'No soda',
    type: HabitType.avoidance,
    iconCode: 'shield',
    colorValue: 1,
    difficulty: HabitDifficulty.easy,
    startDate: base.habit.startDate,
    status: HabitStatus.active,
    createdAt: base.habit.createdAt,
    updatedAt: base.habit.updatedAt,
  );
  return HabitAggregate(
    habit: habit,
    schedule: HabitSchedule.daily(
      id: 'avoid-schedule',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}

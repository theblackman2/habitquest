import 'dart:convert';

enum WidgetHabitState { pending, partial, completed, skipped, failed }

final class DailyProgressWidgetSnapshot {
  const DailyProgressWidgetSnapshot({
    required this.logicalDate,
    required this.completedHabits,
    required this.totalHabits,
    required this.percentage,
  });

  final String logicalDate;
  final int completedHabits;
  final int totalHabits;
  final int percentage;

  Map<String, Object> toJson() => {
    'logicalDate': logicalDate,
    'completedHabits': completedHabits,
    'totalHabits': totalHabits,
    'percentage': percentage,
  };
}

final class HabitWidgetSnapshot {
  const HabitWidgetSnapshot({
    required this.habitId,
    required this.title,
    required this.iconCode,
    required this.colorValue,
    required this.state,
    required this.progress,
    required this.streak,
    required this.openRoute,
    this.completeRoute,
  });

  final String habitId;
  final String title;
  final String iconCode;
  final int colorValue;
  final WidgetHabitState state;
  final double progress;
  final int streak;
  final String openRoute;
  final String? completeRoute;

  Map<String, Object?> toJson() => {
    'habitId': habitId,
    'title': title,
    'iconCode': iconCode,
    'colorValue': colorValue,
    'state': state.name,
    'progress': progress,
    'streak': streak,
    'openRoute': openRoute,
    'completeRoute': completeRoute,
  };
}

final class WidgetSnapshotBundle {
  const WidgetSnapshotBundle({
    required this.generatedAtUtc,
    required this.daily,
    required this.habits,
  });

  static const schemaVersion = 1;

  final DateTime generatedAtUtc;
  final DailyProgressWidgetSnapshot daily;
  final List<HabitWidgetSnapshot> habits;

  Map<String, Object> toJson() => {
    'schemaVersion': schemaVersion,
    'generatedAtUtc': generatedAtUtc.toUtc().toIso8601String(),
    'daily': daily.toJson(),
    'habits': habits.map((habit) => habit.toJson()).toList(),
  };

  String encode() => jsonEncode(toJson());
}

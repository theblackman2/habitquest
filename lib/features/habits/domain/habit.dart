import 'package:flutter/foundation.dart';

import 'domain_validation.dart';
import 'local_date.dart';

enum HabitType { binary, numeric, timed, avoidance }

enum HabitDifficulty { easy, medium, hard }

enum HabitStatus { active, paused, archived, deleted }

@immutable
final class Habit {
  Habit({
    required this.id,
    required String name,
    required this.type,
    required this.iconCode,
    required this.colorValue,
    required this.difficulty,
    required this.startDate,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.description,
    this.categoryId,
    this.targetValue,
    this.unit,
    this.endDate,
    this.shareName = false,
    this.archivedAt,
    this.deletedAt,
  }) : name = name.trim() {
    requireDomainId(id, 'id');
    if (this.name.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Habit name cannot be empty');
    }
    requireUtcTimestamp(createdAt, 'createdAt');
    requireUtcTimestamp(updatedAt, 'updatedAt');
    if (endDate != null && endDate!.isBefore(startDate)) {
      throw ArgumentError.value(endDate, 'endDate', 'Must not precede start');
    }
    if (type == HabitType.numeric || type == HabitType.timed) {
      if (targetValue == null || targetValue! <= 0) {
        throw ArgumentError.value(
          targetValue,
          'targetValue',
          'Numeric and timed habits require a positive target',
        );
      }
    } else if (targetValue != null) {
      throw ArgumentError.value(
        targetValue,
        'targetValue',
        'Only numeric and timed habits have targets',
      );
    }
  }

  final String id;
  final String name;
  final String? description;
  final HabitType type;
  final String? categoryId;
  final String iconCode;
  final int colorValue;
  final HabitDifficulty difficulty;
  final double? targetValue;
  final String? unit;
  final LocalDate startDate;
  final LocalDate? endDate;
  final HabitStatus status;
  final bool shareName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? archivedAt;
  final DateTime? deletedAt;

  Habit copyWith({
    String? name,
    String? description,
    String? categoryId,
    String? iconCode,
    int? colorValue,
    HabitDifficulty? difficulty,
    double? targetValue,
    String? unit,
    LocalDate? endDate,
    HabitStatus? status,
    bool? shareName,
    DateTime? updatedAt,
    DateTime? archivedAt,
    DateTime? deletedAt,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type,
      categoryId: categoryId ?? this.categoryId,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
      difficulty: difficulty ?? this.difficulty,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      startDate: startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      shareName: shareName ?? this.shareName,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archivedAt: archivedAt ?? this.archivedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}

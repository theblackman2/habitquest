import 'dart:math' as math;

enum LevelTitle {
  beginner,
  explorer,
  builder,
  achiever,
  champion,
  master,
  legend,
}

final class LevelProgress {
  const LevelProgress({
    required this.totalExperience,
    required this.level,
    required this.title,
    required this.experienceInLevel,
    required this.experienceForNextLevel,
  });

  final int totalExperience;
  final int level;
  final LevelTitle title;
  final int experienceInLevel;
  final int experienceForNextLevel;

  double get fraction =>
      (experienceInLevel / experienceForNextLevel).clamp(0, 1);
}

final class LevelCalculator {
  const LevelCalculator({this.baseExperience = 100})
    : assert(baseExperience > 0);

  final int baseExperience;

  LevelProgress calculate(int totalExperience) {
    if (totalExperience < 0) {
      throw ArgumentError.value(
        totalExperience,
        'totalExperience',
        'Cannot be negative',
      );
    }
    var level = 1;
    var experienceInLevel = totalExperience;
    var next = _requiredForNextLevel(level);
    while (experienceInLevel >= next) {
      experienceInLevel -= next;
      level++;
      next = _requiredForNextLevel(level);
    }
    return LevelProgress(
      totalExperience: totalExperience,
      level: level,
      title: _titleFor(level),
      experienceInLevel: experienceInLevel,
      experienceForNextLevel: next,
    );
  }

  int _requiredForNextLevel(int level) =>
      (baseExperience * math.pow(level, 1.5)).round();

  LevelTitle _titleFor(int level) {
    if (level >= 20) return LevelTitle.legend;
    if (level >= 10) return LevelTitle.master;
    if (level >= 5) return LevelTitle.champion;
    return switch (level) {
      1 => LevelTitle.beginner,
      2 => LevelTitle.explorer,
      3 => LevelTitle.builder,
      _ => LevelTitle.achiever,
    };
  }
}

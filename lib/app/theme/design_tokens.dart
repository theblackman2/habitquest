import 'package:flutter/material.dart';

@immutable
final class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.xxl = 32,
    this.xxxl = 48,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double xxxl;

  @override
  AppSpacing copyWith() => this;

  @override
  AppSpacing lerp(AppSpacing? other, double t) => this;
}

@immutable
final class AppRadii extends ThemeExtension<AppRadii> {
  const AppRadii({
    this.small = 8,
    this.medium = 12,
    this.large = 16,
    this.extraLarge = 24,
  });

  final double small;
  final double medium;
  final double large;
  final double extraLarge;

  @override
  AppRadii copyWith() => this;

  @override
  AppRadii lerp(AppRadii? other, double t) => this;
}

@immutable
final class AppMotion extends ThemeExtension<AppMotion> {
  const AppMotion({
    required this.fast,
    required this.medium,
    required this.celebration,
  });

  factory AppMotion.standard({required bool reducedMotion}) {
    return AppMotion(
      fast: reducedMotion ? Duration.zero : const Duration(milliseconds: 150),
      medium: reducedMotion ? Duration.zero : const Duration(milliseconds: 300),
      celebration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 1500),
    );
  }

  final Duration fast;
  final Duration medium;
  final Duration celebration;

  @override
  AppMotion copyWith({
    Duration? fast,
    Duration? medium,
    Duration? celebration,
  }) {
    return AppMotion(
      fast: fast ?? this.fast,
      medium: medium ?? this.medium,
      celebration: celebration ?? this.celebration,
    );
  }

  @override
  AppMotion lerp(AppMotion? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}

@immutable
final class HabitQuestPalette extends ThemeExtension<HabitQuestPalette> {
  const HabitQuestPalette({
    required this.questStart,
    required this.questEnd,
    required this.experience,
    required this.streak,
    required this.successSurface,
  });

  factory HabitQuestPalette.forBrightness(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return HabitQuestPalette(
      questStart: isDark ? const Color(0xFF5541D8) : const Color(0xFF6C5CE7),
      questEnd: isDark ? const Color(0xFF007A68) : const Color(0xFF00B894),
      experience: isDark ? const Color(0xFFA29BFE) : const Color(0xFF6C5CE7),
      streak: isDark ? const Color(0xFFFDCB6E) : const Color(0xFFF39C12),
      successSurface: isDark
          ? const Color(0xFF183B31)
          : const Color(0xFFE9F9F1),
    );
  }

  final Color questStart;
  final Color questEnd;
  final Color experience;
  final Color streak;
  final Color successSurface;

  @override
  HabitQuestPalette copyWith({
    Color? questStart,
    Color? questEnd,
    Color? experience,
    Color? streak,
    Color? successSurface,
  }) {
    return HabitQuestPalette(
      questStart: questStart ?? this.questStart,
      questEnd: questEnd ?? this.questEnd,
      experience: experience ?? this.experience,
      streak: streak ?? this.streak,
      successSurface: successSurface ?? this.successSurface,
    );
  }

  @override
  HabitQuestPalette lerp(HabitQuestPalette? other, double t) {
    if (other == null) return this;
    return HabitQuestPalette(
      questStart: Color.lerp(questStart, other.questStart, t)!,
      questEnd: Color.lerp(questEnd, other.questEnd, t)!,
      experience: Color.lerp(experience, other.experience, t)!,
      streak: Color.lerp(streak, other.streak, t)!,
      successSurface: Color.lerp(successSurface, other.successSurface, t)!,
    );
  }
}

extension DesignTokenContext on BuildContext {
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  AppRadii get radii => Theme.of(this).extension<AppRadii>()!;
  AppMotion get motion => Theme.of(this).extension<AppMotion>()!;
  HabitQuestPalette get habitQuestColors =>
      Theme.of(this).extension<HabitQuestPalette>()!;
}

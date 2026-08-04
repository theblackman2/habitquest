import 'package:flutter/material.dart';

import 'design_tokens.dart';

enum HabitQuestAccent {
  violet(Color(0xFF6C5CE7)),
  teal(Color(0xFF00B894)),
  blue(Color(0xFF0984E3)),
  orange(Color(0xFFF39C12)),
  pink(Color(0xFFFD79A8));

  const HabitQuestAccent(this.seedColor);

  final Color seedColor;
}

ThemeData buildAppTheme({
  required Brightness brightness,
  required HabitQuestAccent accent,
  required bool reducedMotion,
}) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: accent.seedColor,
    brightness: brightness,
  );
  final isDark = brightness == Brightness.dark;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    fontFamily: 'Manrope',
    extensions: [
      const AppSpacing(),
      const AppRadii(),
      AppMotion.standard(reducedMotion: reducedMotion),
      HabitQuestPalette.forBrightness(brightness),
    ],
    scaffoldBackgroundColor: isDark ? const Color(0xFF121318) : null,
    cardTheme: CardThemeData(
      color: isDark ? const Color(0xFF1C1E26) : colorScheme.surface,
      elevation: isDark ? 0 : 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: colorScheme.primaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    pageTransitionsTheme: reducedMotion
        ? const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: _NoMotionPageTransitionsBuilder(),
              TargetPlatform.iOS: _NoMotionPageTransitionsBuilder(),
              TargetPlatform.macOS: _NoMotionPageTransitionsBuilder(),
              TargetPlatform.linux: _NoMotionPageTransitionsBuilder(),
              TargetPlatform.windows: _NoMotionPageTransitionsBuilder(),
            },
          )
        : const PageTransitionsTheme(),
  );
}

final class _NoMotionPageTransitionsBuilder extends PageTransitionsBuilder {
  const _NoMotionPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}

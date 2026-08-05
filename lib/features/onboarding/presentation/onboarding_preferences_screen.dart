import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/locale_controller.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/application/habit_preferences_controller.dart';

class OnboardingPreferencesScreen extends ConsumerWidget {
  const OnboardingPreferencesScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final locale = ref.watch(localeControllerProvider).value;
    final theme =
        ref.watch(themeControllerProvider).value ?? const AppThemeSettings();
    final preferences =
        ref.watch(habitPreferencesControllerProvider).value ??
        const HabitPreferences();

    return Scaffold(
      appBar: AppBar(title: Text(strings.personalizeTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(context.spacing.lg),
          children: [
            Text(
              strings.personalizeDescription,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            SizedBox(height: context.spacing.xl),
            _PreferenceSection(
              title: strings.languageTitle,
              icon: Icons.translate_rounded,
              child: SegmentedButton<String?>(
                segments: [
                  ButtonSegment(value: null, label: Text(strings.followDevice)),
                  ButtonSegment(value: 'en', label: Text(strings.english)),
                  ButtonSegment(value: 'fr', label: Text(strings.french)),
                ],
                selected: {locale?.languageCode},
                onSelectionChanged: (selection) {
                  final languageCode = selection.first;
                  ref
                      .read(localeControllerProvider.notifier)
                      .setLocale(
                        languageCode == null ? null : Locale(languageCode),
                      );
                },
              ),
            ),
            SizedBox(height: context.spacing.lg),
            _PreferenceSection(
              title: strings.appearanceTitle,
              icon: Icons.palette_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: context.spacing.sm,
                    runSpacing: context.spacing.sm,
                    children: ThemeMode.values.map((mode) {
                      final label = switch (mode) {
                        ThemeMode.system => strings.followSystem,
                        ThemeMode.light => strings.lightMode,
                        ThemeMode.dark => strings.darkMode,
                      };
                      return ChoiceChip(
                        label: Text(label),
                        selected: theme.mode == mode,
                        onSelected: (_) => ref
                            .read(themeControllerProvider.notifier)
                            .setSettings(theme.copyWith(mode: mode)),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: context.spacing.lg),
                  Text(
                    strings.accentColor,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  SizedBox(height: context.spacing.sm),
                  Wrap(
                    spacing: context.spacing.md,
                    runSpacing: context.spacing.md,
                    children: HabitQuestAccent.values.map((accent) {
                      final selected = theme.accent == accent;
                      return Semantics(
                        button: true,
                        selected: selected,
                        label: strings.accentColorOption(accent.name),
                        child: InkWell(
                          onTap: () => ref
                              .read(themeControllerProvider.notifier)
                              .setSettings(theme.copyWith(accent: accent)),
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: accent.seedColor,
                              shape: BoxShape.circle,
                              border: selected
                                  ? Border.all(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                      width: 3,
                                    )
                                  : null,
                            ),
                            child: selected
                                ? const Icon(Icons.check, color: Colors.white)
                                : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            SizedBox(height: context.spacing.lg),
            _PreferenceSection(
              title: strings.weekStartsOn,
              icon: Icons.date_range_rounded,
              child: SegmentedButton<WeekStart>(
                segments: [
                  ButtonSegment(
                    value: WeekStart.monday,
                    label: Text(strings.monday),
                  ),
                  ButtonSegment(
                    value: WeekStart.sunday,
                    label: Text(strings.sunday),
                  ),
                ],
                selected: {preferences.weekStart},
                onSelectionChanged: (selection) => ref
                    .read(habitPreferencesControllerProvider.notifier)
                    .setWeekStart(selection.first),
              ),
            ),
            SizedBox(height: context.spacing.xl),
            HqButton(
              label: strings.continueAction,
              onPressed: onContinue,
              icon: Icons.arrow_forward_rounded,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _PreferenceSection extends StatelessWidget {
  const _PreferenceSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return HqCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              SizedBox(width: context.spacing.sm),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          SizedBox(height: context.spacing.lg),
          child,
        ],
      ),
    );
  }
}

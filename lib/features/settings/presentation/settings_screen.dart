import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/locale_controller.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../notifications/presentation/notification_permission_panel.dart';
import '../application/habit_preferences_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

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
      appBar: AppBar(title: Text(strings.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(context.spacing.lg),
          children: [
            HqCard(
              onTap: () => context.push('/habits'),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.flag_outlined),
                title: Text(strings.habitLibrary),
                subtitle: Text(strings.habitLibraryDescription),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            ),
            SizedBox(height: context.spacing.lg),
            _SettingsSection(
              title: strings.languageTitle,
              icon: Icons.translate_rounded,
              child: DropdownButtonFormField<String?>(
                initialValue: locale?.languageCode,
                isExpanded: true,
                decoration: InputDecoration(labelText: strings.languageTitle),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(strings.followDevice),
                  ),
                  DropdownMenuItem(value: 'en', child: Text(strings.english)),
                  DropdownMenuItem(value: 'fr', child: Text(strings.french)),
                ],
                onChanged: (languageCode) => ref
                    .read(localeControllerProvider.notifier)
                    .setLocale(
                      languageCode == null ? null : Locale(languageCode),
                    ),
              ),
            ),
            SizedBox(height: context.spacing.lg),
            _SettingsSection(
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
                      final selected = accent == theme.accent;
                      return Semantics(
                        button: true,
                        selected: selected,
                        label: strings.accentColorOption(accent.name),
                        child: InkWell(
                          onTap: () => ref
                              .read(themeControllerProvider.notifier)
                              .setSettings(theme.copyWith(accent: accent)),
                          customBorder: const CircleBorder(),
                          child: SizedBox.square(
                            dimension: 48,
                            child: DecoratedBox(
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
                        ),
                      );
                    }).toList(),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.reducedMotionTitle),
                    subtitle: Text(strings.reducedMotionDescription),
                    value: theme.reducedMotion,
                    onChanged: (enabled) => ref
                        .read(themeControllerProvider.notifier)
                        .setSettings(theme.copyWith(reducedMotion: enabled)),
                  ),
                  SwitchListTile.adaptive(
                    key: const Key('haptics-setting'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.hapticsTitle),
                    subtitle: Text(strings.hapticsDescription),
                    value: preferences.hapticsEnabled,
                    onChanged: (enabled) => ref
                        .read(habitPreferencesControllerProvider.notifier)
                        .setCompletionFeedback(hapticsEnabled: enabled),
                  ),
                  SwitchListTile.adaptive(
                    key: const Key('sound-setting'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.soundTitle),
                    subtitle: Text(strings.soundDescription),
                    value: preferences.soundEnabled,
                    onChanged: (enabled) => ref
                        .read(habitPreferencesControllerProvider.notifier)
                        .setCompletionFeedback(soundEnabled: enabled),
                  ),
                ],
              ),
            ),
            SizedBox(height: context.spacing.lg),
            _SettingsSection(
              title: strings.habitPreferencesTitle,
              icon: Icons.tune_rounded,
              child: Column(
                children: [
                  DropdownButtonFormField<WeekStart>(
                    initialValue: preferences.weekStart,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: strings.weekStartsOn,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: WeekStart.monday,
                        child: Text(strings.monday),
                      ),
                      DropdownMenuItem(
                        value: WeekStart.sunday,
                        child: Text(strings.sunday),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        ref
                            .read(habitPreferencesControllerProvider.notifier)
                            .setWeekStart(value);
                      }
                    },
                  ),
                  SizedBox(height: context.spacing.lg),
                  DropdownButtonFormField<HistoricalEditingWindow>(
                    key: const Key('historical-editing-window'),
                    initialValue: preferences.historicalEditingWindow,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: strings.historicalEditingTitle,
                      helperText: strings.historicalEditingDescription,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: HistoricalEditingWindow.lastSevenDays,
                        child: Text(strings.lastSevenDays),
                      ),
                      DropdownMenuItem(
                        value: HistoricalEditingWindow.allHistory,
                        child: Text(strings.allHistory),
                      ),
                      DropdownMenuItem(
                        value: HistoricalEditingWindow.disabled,
                        child: Text(strings.historicalEditingDisabled),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        ref
                            .read(habitPreferencesControllerProvider.notifier)
                            .setHistoricalEditingWindow(value);
                      }
                    },
                  ),
                  SizedBox(height: context.spacing.md),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.dailyReminder),
                    subtitle: Text(strings.dailyReminderDescription),
                    value: preferences.dailyReminderEnabled,
                    onChanged: (enabled) => ref
                        .read(habitPreferencesControllerProvider.notifier)
                        .setDailyReminder(enabled: enabled),
                  ),
                ],
              ),
            ),
            SizedBox(height: context.spacing.lg),
            HqCard(
              onTap: () => context.push('/backup'),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.backup_outlined),
                title: Text(strings.backupTitle),
                subtitle: Text(strings.backupDescription),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            ),
            SizedBox(height: context.spacing.lg),
            const NotificationPermissionPanel(),
            SizedBox(height: context.spacing.lg),
            HqCard(
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lock_outline_rounded),
                  SizedBox(width: context.spacing.md),
                  Expanded(child: Text(strings.localDataPrivacyNote)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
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
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          SizedBox(height: context.spacing.lg),
          child,
        ],
      ),
    );
  }
}

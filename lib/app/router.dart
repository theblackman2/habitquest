import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/foundation/presentation/app_navigation_shell.dart';
import '../features/backup/presentation/backup_screen.dart';
import '../features/foundation/presentation/component_gallery_screen.dart';
import '../features/foundation/presentation/foundation_destination_screen.dart';
import '../features/habits/presentation/binary_habit_form_screen.dart';
import '../features/habits/presentation/create_habit_screen.dart';
import '../features/habits/presentation/habit_details_screen.dart';
import '../features/habits/presentation/habit_library_screen.dart';
import '../features/history/presentation/month_calendar_screen.dart';
import '../features/onboarding/presentation/onboarding_intro_flow.dart';
import '../features/onboarding/application/onboarding_controller.dart';
import '../features/onboarding/presentation/onboarding_first_habit_screen.dart';
import '../features/onboarding/presentation/onboarding_preferences_screen.dart';
import '../features/onboarding/presentation/onboarding_reminder_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/statistics/presentation/statistics_overview_screen.dart';
import '../features/today/presentation/today_dashboard_screen.dart';
import '../features/widgets/presentation/deep_link_completion_screen.dart';
import '../l10n/app_localizations.dart';

part 'router.g.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter(initialLocation: '/splash');
  ref.onDispose(router.dispose);
  return router;
});

GoRouter createAppRouter({String initialLocation = '/today'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: $appRoutes,
    errorBuilder: (context, state) => RouteErrorScreen(
      location: state.uri.toString(),
      onGoHome: () => const TodayRoute().go(context),
    ),
  );
}

@TypedGoRoute<SplashRoute>(path: '/splash')
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const _SplashGate();
  }
}

class _SplashGate extends ConsumerWidget {
  const _SplashGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SplashScreen(
      onFinished: () async {
        final completed = await ref.read(onboardingControllerProvider.future);
        if (!context.mounted) return;
        if (completed) {
          const TodayRoute().go(context);
        } else {
          const OnboardingRoute().go(context);
        }
      },
    );
  }
}

@TypedGoRoute<OnboardingRoute>(path: '/onboarding')
class OnboardingRoute extends GoRouteData with $OnboardingRoute {
  const OnboardingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return OnboardingIntroFlow(
      onFinished: () => const OnboardingPreferencesRoute().go(context),
      onSkip: () => const OnboardingFirstHabitRoute().go(context),
    );
  }
}

@TypedGoRoute<OnboardingPreferencesRoute>(path: '/onboarding/preferences')
class OnboardingPreferencesRoute extends GoRouteData
    with $OnboardingPreferencesRoute {
  const OnboardingPreferencesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return OnboardingPreferencesScreen(
      onContinue: () => const OnboardingReminderRoute().go(context),
    );
  }
}

@TypedGoRoute<OnboardingReminderRoute>(path: '/onboarding/reminder')
class OnboardingReminderRoute extends GoRouteData
    with $OnboardingReminderRoute {
  const OnboardingReminderRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return OnboardingReminderScreen(
      onContinue: () => const OnboardingFirstHabitRoute().go(context),
    );
  }
}

@TypedGoRoute<OnboardingFirstHabitRoute>(path: '/onboarding/first-habit')
class OnboardingFirstHabitRoute extends GoRouteData
    with $OnboardingFirstHabitRoute {
  const OnboardingFirstHabitRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return OnboardingFirstHabitScreen(
      onCreateHabit: () => const AddRoute().go(context),
      onExplore: () => const TodayRoute().go(context),
    );
  }
}

@TypedStatefulShellRoute<AppShellRoute>(
  branches: [
    TypedStatefulShellBranch<TodayShellBranch>(
      routes: [TypedGoRoute<TodayRoute>(path: '/today')],
    ),
    TypedStatefulShellBranch<CalendarShellBranch>(
      routes: [TypedGoRoute<CalendarRoute>(path: '/calendar')],
    ),
    TypedStatefulShellBranch<AddShellBranch>(
      routes: [TypedGoRoute<AddRoute>(path: '/add')],
    ),
    TypedStatefulShellBranch<ProgressShellBranch>(
      routes: [TypedGoRoute<ProgressRoute>(path: '/progress')],
    ),
    TypedStatefulShellBranch<ProfileShellBranch>(
      routes: [TypedGoRoute<ProfileRoute>(path: '/profile')],
    ),
  ],
)
class AppShellRoute extends StatefulShellRouteData {
  const AppShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return AppNavigationShell(navigationShell: navigationShell);
  }
}

class TodayShellBranch extends StatefulShellBranchData {
  const TodayShellBranch();
}

class CalendarShellBranch extends StatefulShellBranchData {
  const CalendarShellBranch();
}

class AddShellBranch extends StatefulShellBranchData {
  const AddShellBranch();
}

class ProgressShellBranch extends StatefulShellBranchData {
  const ProgressShellBranch();
}

class ProfileShellBranch extends StatefulShellBranchData {
  const ProfileShellBranch();
}

class TodayRoute extends GoRouteData with $TodayRoute {
  const TodayRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return TodayDashboardScreen(
      onAddHabit: () => const AddRoute().go(context),
      onOpenHabit: (habitId) => HabitRoute(habitId: habitId).push(context),
      onStartTimedHabit: (habitId) =>
          EditHabitRoute(habitId: habitId).push(context),
    );
  }
}

class CalendarRoute extends GoRouteData with $CalendarRoute {
  const CalendarRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const MonthCalendarScreen();
  }
}

class AddRoute extends GoRouteData with $AddRoute {
  const AddRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return CreateHabitScreen(onSaved: () => const TodayRoute().go(context));
  }
}

class ProgressRoute extends GoRouteData with $ProgressRoute {
  const ProgressRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const StatisticsOverviewScreen();
  }
}

class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const SettingsScreen();
  }
}

@TypedGoRoute<HabitRoute>(
  path: '/habit/:habitId',
  routes: [TypedGoRoute<EditHabitRoute>(path: 'edit')],
)
class HabitRoute extends GoRouteData with $HabitRoute {
  const HabitRoute({required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return HabitDetailsScreen(
      habitId: habitId,
      onEdit: () => EditHabitRoute(habitId: habitId).push(context),
      onStartTimedHabit: () => EditHabitRoute(habitId: habitId).push(context),
    );
  }
}

class EditHabitRoute extends GoRouteData with $EditHabitRoute {
  const EditHabitRoute({required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return HabitEditorScreen(
      habitId: habitId,
      onSaved: () => const TodayRoute().go(context),
    );
  }
}

@TypedGoRoute<HabitsRoute>(path: '/habits')
class HabitsRoute extends GoRouteData with $HabitsRoute {
  const HabitsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return HabitLibraryScreen(
      onOpenHabit: (habitId) => HabitRoute(habitId: habitId).push(context),
    );
  }
}

@TypedGoRoute<CompleteHabitRoute>(path: '/complete/:habitId')
class CompleteHabitRoute extends GoRouteData with $CompleteHabitRoute {
  const CompleteHabitRoute({required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return DeepLinkCompletionScreen(
      habitId: habitId,
      onDone: () => const TodayRoute().go(context),
    );
  }
}

@TypedGoRoute<QuestRoute>(path: '/quest')
class QuestRoute extends GoRouteData with $QuestRoute {
  const QuestRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return FoundationDestinationScreen(
      title: AppLocalizations.of(context).quest,
      icon: Icons.auto_awesome_rounded,
    );
  }
}

@TypedGoRoute<ErrorRoute>(path: '/error')
class ErrorRoute extends GoRouteData with $ErrorRoute {
  const ErrorRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return RouteErrorScreen(
      location: state.uri.toString(),
      onGoHome: () => const TodayRoute().go(context),
    );
  }
}

@TypedGoRoute<ComponentGalleryRoute>(path: '/components')
class ComponentGalleryRoute extends GoRouteData with $ComponentGalleryRoute {
  const ComponentGalleryRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ComponentGalleryScreen();
  }
}

@TypedGoRoute<BackupRoute>(path: '/backup')
class BackupRoute extends GoRouteData with $BackupRoute {
  const BackupRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const BackupScreen();
}

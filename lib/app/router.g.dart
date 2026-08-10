// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $splashRoute,
  $onboardingRoute,
  $onboardingPreferencesRoute,
  $onboardingReminderRoute,
  $onboardingFirstHabitRoute,
  $appShellRoute,
  $habitRoute,
  $habitsRoute,
  $completeHabitRoute,
  $questRoute,
  $errorRoute,
  $componentGalleryRoute,
  $backupRoute,
];

RouteBase get $splashRoute => GoRouteData.$route(
  path: '/splash',
  hasOverriddenOnExit: false,
  factory: $SplashRoute._fromState,
);

mixin $SplashRoute on GoRouteData {
  static SplashRoute _fromState(GoRouterState state) => const SplashRoute();

  @override
  String get location => GoRouteData.$location('/splash');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $onboardingRoute => GoRouteData.$route(
  path: '/onboarding',
  hasOverriddenOnExit: false,
  factory: $OnboardingRoute._fromState,
);

mixin $OnboardingRoute on GoRouteData {
  static OnboardingRoute _fromState(GoRouterState state) =>
      const OnboardingRoute();

  @override
  String get location => GoRouteData.$location('/onboarding');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $onboardingPreferencesRoute => GoRouteData.$route(
  path: '/onboarding/preferences',
  hasOverriddenOnExit: false,
  factory: $OnboardingPreferencesRoute._fromState,
);

mixin $OnboardingPreferencesRoute on GoRouteData {
  static OnboardingPreferencesRoute _fromState(GoRouterState state) =>
      const OnboardingPreferencesRoute();

  @override
  String get location => GoRouteData.$location('/onboarding/preferences');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $onboardingReminderRoute => GoRouteData.$route(
  path: '/onboarding/reminder',
  hasOverriddenOnExit: false,
  factory: $OnboardingReminderRoute._fromState,
);

mixin $OnboardingReminderRoute on GoRouteData {
  static OnboardingReminderRoute _fromState(GoRouterState state) =>
      const OnboardingReminderRoute();

  @override
  String get location => GoRouteData.$location('/onboarding/reminder');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $onboardingFirstHabitRoute => GoRouteData.$route(
  path: '/onboarding/first-habit',
  hasOverriddenOnExit: false,
  factory: $OnboardingFirstHabitRoute._fromState,
);

mixin $OnboardingFirstHabitRoute on GoRouteData {
  static OnboardingFirstHabitRoute _fromState(GoRouterState state) =>
      const OnboardingFirstHabitRoute();

  @override
  String get location => GoRouteData.$location('/onboarding/first-habit');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $appShellRoute => StatefulShellRouteData.$route(
  factory: $AppShellRouteExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/today',
          hasOverriddenOnExit: false,
          factory: $TodayRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/calendar',
          hasOverriddenOnExit: false,
          factory: $CalendarRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/add',
          hasOverriddenOnExit: false,
          factory: $AddRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/progress',
          hasOverriddenOnExit: false,
          factory: $ProgressRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/profile',
          hasOverriddenOnExit: false,
          factory: $ProfileRoute._fromState,
        ),
      ],
    ),
  ],
);

extension $AppShellRouteExtension on AppShellRoute {
  static AppShellRoute _fromState(GoRouterState state) => const AppShellRoute();
}

mixin $TodayRoute on GoRouteData {
  static TodayRoute _fromState(GoRouterState state) => const TodayRoute();

  @override
  String get location => GoRouteData.$location('/today');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $CalendarRoute on GoRouteData {
  static CalendarRoute _fromState(GoRouterState state) => const CalendarRoute();

  @override
  String get location => GoRouteData.$location('/calendar');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $AddRoute on GoRouteData {
  static AddRoute _fromState(GoRouterState state) => const AddRoute();

  @override
  String get location => GoRouteData.$location('/add');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ProgressRoute on GoRouteData {
  static ProgressRoute _fromState(GoRouterState state) => const ProgressRoute();

  @override
  String get location => GoRouteData.$location('/progress');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ProfileRoute on GoRouteData {
  static ProfileRoute _fromState(GoRouterState state) => const ProfileRoute();

  @override
  String get location => GoRouteData.$location('/profile');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $habitRoute => GoRouteData.$route(
  path: '/habit/:habitId',
  hasOverriddenOnExit: false,
  factory: $HabitRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'edit',
      hasOverriddenOnExit: false,
      factory: $EditHabitRoute._fromState,
    ),
  ],
);

mixin $HabitRoute on GoRouteData {
  static HabitRoute _fromState(GoRouterState state) =>
      HabitRoute(habitId: state.pathParameters['habitId']!);

  HabitRoute get _self => this as HabitRoute;

  @override
  String get location =>
      GoRouteData.$location('/habit/${Uri.encodeComponent(_self.habitId)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $EditHabitRoute on GoRouteData {
  static EditHabitRoute _fromState(GoRouterState state) =>
      EditHabitRoute(habitId: state.pathParameters['habitId']!);

  EditHabitRoute get _self => this as EditHabitRoute;

  @override
  String get location => GoRouteData.$location(
    '/habit/${Uri.encodeComponent(_self.habitId)}/edit',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $habitsRoute => GoRouteData.$route(
  path: '/habits',
  hasOverriddenOnExit: false,
  factory: $HabitsRoute._fromState,
);

mixin $HabitsRoute on GoRouteData {
  static HabitsRoute _fromState(GoRouterState state) => const HabitsRoute();

  @override
  String get location => GoRouteData.$location('/habits');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $completeHabitRoute => GoRouteData.$route(
  path: '/complete/:habitId',
  hasOverriddenOnExit: false,
  factory: $CompleteHabitRoute._fromState,
);

mixin $CompleteHabitRoute on GoRouteData {
  static CompleteHabitRoute _fromState(GoRouterState state) =>
      CompleteHabitRoute(habitId: state.pathParameters['habitId']!);

  CompleteHabitRoute get _self => this as CompleteHabitRoute;

  @override
  String get location =>
      GoRouteData.$location('/complete/${Uri.encodeComponent(_self.habitId)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $questRoute => GoRouteData.$route(
  path: '/quest',
  hasOverriddenOnExit: false,
  factory: $QuestRoute._fromState,
);

mixin $QuestRoute on GoRouteData {
  static QuestRoute _fromState(GoRouterState state) => const QuestRoute();

  @override
  String get location => GoRouteData.$location('/quest');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $errorRoute => GoRouteData.$route(
  path: '/error',
  hasOverriddenOnExit: false,
  factory: $ErrorRoute._fromState,
);

mixin $ErrorRoute on GoRouteData {
  static ErrorRoute _fromState(GoRouterState state) => const ErrorRoute();

  @override
  String get location => GoRouteData.$location('/error');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $componentGalleryRoute => GoRouteData.$route(
  path: '/components',
  hasOverriddenOnExit: false,
  factory: $ComponentGalleryRoute._fromState,
);

mixin $ComponentGalleryRoute on GoRouteData {
  static ComponentGalleryRoute _fromState(GoRouterState state) =>
      const ComponentGalleryRoute();

  @override
  String get location => GoRouteData.$location('/components');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $backupRoute => GoRouteData.$route(
  path: '/backup',
  hasOverriddenOnExit: false,
  factory: $BackupRoute._fromState,
);

mixin $BackupRoute on GoRouteData {
  static BackupRoute _fromState(GoRouterState state) => const BackupRoute();

  @override
  String get location => GoRouteData.$location('/backup');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

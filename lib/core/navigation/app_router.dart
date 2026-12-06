import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/providers/auth_state_provider.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';
import 'package:sport_xp/core/widgets/app_error_view.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/main_shell_scaffold.dart';
import 'package:sport_xp/features/activities/presentation/screens/activities_screen.dart';
import 'package:sport_xp/features/activities/presentation/screens/activity_detail_screen.dart';
import 'package:sport_xp/features/activities/presentation/screens/activity_form_screen.dart';
import 'package:sport_xp/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:sport_xp/features/auth/presentation/screens/login_screen.dart';
import 'package:sport_xp/features/auth/presentation/screens/register_screen.dart';
import 'package:sport_xp/features/auth/presentation/screens/splash_screen.dart';
import 'package:sport_xp/features/auth/presentation/screens/welcome_screen.dart';
import 'package:sport_xp/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:sport_xp/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:sport_xp/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:sport_xp/features/profile/presentation/screens/profile_screen.dart';
import 'package:sport_xp/features/progression/presentation/screens/progression_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Provider exposant le routeur central [GoRouter] de SportXP avec protection
/// des routes privées et redirection vers l'onboarding si incomplet.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref
    ..listen(authStateProvider, (_, _) => refreshNotifier.refresh())
    ..listen<bool?>(
      userProfileProvider.select(
        (asyncProfile) => asyncProfile.asData?.value?.onboardingCompleted,
      ),
      (previous, next) {
        if (previous != next) {
          refreshNotifier.refresh();
        }
      },
    )
    ..onDispose(refreshNotifier.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splashPath,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authStatus = ref.read(authStateProvider);
      final profile = ref.read(userProfileProvider).asData?.value;
      final location = state.matchedLocation;

      final isSplash = location == AppRoutes.splashPath;
      final isPublicAuthRoute = location == AppRoutes.welcomePath ||
          location == AppRoutes.loginPath ||
          location == AppRoutes.registerPath ||
          location == AppRoutes.forgotPasswordPath;
      final isOnboarding = location == AppRoutes.onboardingPath;

      if (authStatus == AuthSessionStatus.initializing) {
        return isSplash ? null : AppRoutes.splashPath;
      }

      if (authStatus == AuthSessionStatus.unauthenticated) {
        return isPublicAuthRoute ? null : AppRoutes.welcomePath;
      }

      final needsOnboarding = profile != null && !profile.onboardingCompleted;
      if (needsOnboarding) {
        return isOnboarding ? null : AppRoutes.onboardingPath;
      }

      if (isSplash || isPublicAuthRoute || isOnboarding) {
        return AppRoutes.dashboardPath;
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splashPath,
        name: AppRoutes.splashName,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcomePath,
        name: AppRoutes.welcomeName,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.loginPath,
        name: AppRoutes.loginName,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.registerPath,
        name: AppRoutes.registerName,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPasswordPath,
        name: AppRoutes.forgotPasswordName,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingPath,
        name: AppRoutes.onboardingName,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScaffold(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.dashboardPath,
                name: AppRoutes.dashboardName,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.activitiesPath,
                name: AppRoutes.activitiesName,
                builder: (context, state) => const ActivitiesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.progressionPath,
                name: AppRoutes.progressionName,
                builder: (context, state) => const ProgressionScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profilePath,
                name: AppRoutes.profileName,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.editProfilePath,
        name: AppRoutes.editProfileName,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.addActivityPath,
        name: AppRoutes.addActivityName,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final rawEffort = state.uri.queryParameters['effort'];
          PerceivedEffort? initialEffort;
          if (rawEffort != null) {
            for (final value in PerceivedEffort.values) {
              if (value.name == rawEffort) {
                initialEffort = value;
                break;
              }
            }
          }
          return ActivityFormScreen(
            initialSportId: state.uri.queryParameters['sportId'],
            initialSessionType: state.uri.queryParameters['sessionType'],
            initialEffort: initialEffort,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.activityDetailPath,
        name: AppRoutes.activityDetailName,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => ActivityDetailScreen(
          activityId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.editActivityPath,
        name: AppRoutes.editActivityName,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => ActivityFormScreen(
          activityId: state.pathParameters['id'],
        ),
      ),
    ],
    errorBuilder: (context, state) => AppScaffold(
      title: 'Page introuvable',
      body: AppErrorView(
        failure: NotFoundFailure(
          message: 'La route "${state.uri}" n’existe pas.',
        ),
        retryLabel: 'Retour à l’accueil',
        onRetry: () => context.goNamed(AppRoutes.dashboardName),
      ),
    ),
  );
});

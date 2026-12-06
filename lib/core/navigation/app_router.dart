import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/providers/auth_state_provider.dart';
import 'package:sport_xp/core/widgets/app_error_view.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/main_shell_scaffold.dart';
import 'package:sport_xp/features/activities/presentation/screens/activities_screen.dart';
import 'package:sport_xp/features/auth/presentation/screens/welcome_screen.dart';
import 'package:sport_xp/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:sport_xp/features/profile/presentation/screens/profile_screen.dart';
import 'package:sport_xp/features/progression/presentation/screens/progression_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Active ou désactive la redirection automatique vers `/welcome`
/// lorsque l'utilisateur n'est pas authentifié (activée en phase Auth).
const bool _enableAuthRouteGuard = false;

/// Provider exposant le routeur central [GoRouter] de SportXP.
final appRouterProvider = Provider<GoRouter>((ref) {
  final authStatus = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.dashboardPath,
    redirect: (context, state) {
      if (!_enableAuthRouteGuard) {
        return null;
      }

      final onWelcome = state.matchedLocation == AppRoutes.welcomePath;
      if (authStatus == AuthSessionStatus.unauthenticated && !onWelcome) {
        return AppRoutes.welcomePath;
      }
      if (authStatus == AuthSessionStatus.authenticated && onWelcome) {
        return AppRoutes.dashboardPath;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.welcomePath,
        name: AppRoutes.welcomeName,
        builder: (context, state) => const WelcomeScreen(),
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

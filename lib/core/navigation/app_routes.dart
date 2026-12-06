/// Chemins et noms centralisés des routes de l'application SportXP.
abstract final class AppRoutes {
  // Routes publiques / authentification
  static const String splashPath = '/splash';
  static const String splashName = 'splash';

  static const String welcomePath = '/welcome';
  static const String welcomeName = 'welcome';

  static const String loginPath = '/login';
  static const String loginName = 'login';

  static const String registerPath = '/register';
  static const String registerName = 'register';

  static const String forgotPasswordPath = '/forgot-password';
  static const String forgotPasswordName = 'forgot-password';

  // Onboarding
  static const String onboardingPath = '/onboarding';
  static const String onboardingName = 'onboarding';

  // Branches principales (Shell)
  static const String dashboardPath = '/';
  static const String dashboardName = 'dashboard';

  static const String activitiesPath = '/activities';
  static const String activitiesName = 'activities';

  static const String addActivityPath = '/activities/add';
  static const String addActivityName = 'add_activity';

  static const String activityDetailPath = '/activities/:id';
  static const String activityDetailName = 'activity_detail';

  static const String editActivityPath = '/activities/:id/edit';
  static const String editActivityName = 'edit_activity';

  static const String progressionPath = '/progression';
  static const String progressionName = 'progression';

  static const String profilePath = '/profile';
  static const String profileName = 'profile';

  static const String editProfileSubPath = 'edit';
  static const String editProfilePath = '/profile/edit';
  static const String editProfileName = 'edit_profile';
}

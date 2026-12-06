/// Constantes centralisées des points d'accès REST du backend SportXP.
abstract final class ApiEndpoints {
  // Authentification
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';

  // Utilisateur & préférences
  static const String currentUser = '/users/me';
  static const String userPreferences = '/users/me/preferences';

  // Catalogue multi-sport
  static const String sportsCatalog = '/sports';

  // Séances sportives
  static const String activities = '/activities';
  static String activityById(String id) => '/activities/$id';

  // Progression XP & régularité
  static const String progressionSummary = '/progression/summary';
  static const String xpTransactions = '/progression/transactions';
  static const String consistencyStatus = '/progression/consistency';
}

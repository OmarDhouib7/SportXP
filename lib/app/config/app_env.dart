/// Environnements d'exécution supportés par SportXP.
enum AppEnvironment {
  development,
  staging,
  production,
}

/// Configuration d'environnement injectée au démarrage de l'application.
///
/// Peut être surchargée via `--dart-define=SPORTXP_ENV=production` et
/// `--dart-define=SPORTXP_API_URL=https://api.sportxp.app/v1`.
class AppEnv {
  const AppEnv({
    required this.environment,
    required this.apiBaseUrl,
    required this.enableNetworkLogs,
    required this.connectTimeout,
    required this.receiveTimeout,
    this.useRemoteApi = false,
  });

  /// Construit la configuration à partir des variables `--dart-define`.
  factory AppEnv.fromDartDefine() {
    const rawEnv = String.fromEnvironment(
      'SPORTXP_ENV',
      defaultValue: 'development',
    );
    const rawApiUrl = String.fromEnvironment('SPORTXP_API_URL');
    const rawUseRemote = bool.fromEnvironment('SPORTXP_USE_REMOTE_API');

    final environment = switch (rawEnv.toLowerCase()) {
      'prod' || 'production' => AppEnvironment.production,
      'staging' || 'stage' => AppEnvironment.staging,
      _ => AppEnvironment.development,
    };

    final defaultBaseUrl = switch (environment) {
      AppEnvironment.development => 'https://dev-api.sportxp.local/v1',
      AppEnvironment.staging => 'https://staging-api.sportxp.app/v1',
      AppEnvironment.production => 'https://api.sportxp.app/v1',
    };

    return AppEnv(
      environment: environment,
      apiBaseUrl: rawApiUrl.isNotEmpty ? rawApiUrl : defaultBaseUrl,
      enableNetworkLogs: environment != AppEnvironment.production,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      useRemoteApi: rawUseRemote || rawApiUrl.isNotEmpty,
    );
  }

  /// Environnement courant.
  final AppEnvironment environment;

  /// URL de base de l'API REST backend.
  final String apiBaseUrl;

  /// Active les journaux HTTP détaillés en dehors de la production.
  final bool enableNetworkLogs;

  /// Délai maximal d'établissement de connexion.
  final Duration connectTimeout;

  /// Délai maximal d'attente de réponse.
  final Duration receiveTimeout;

  /// Utilise l'API REST distante si `true`, sinon les services locaux persistés.
  final bool useRemoteApi;

  /// Indique si l'application tourne en mode développement.
  bool get isDevelopment => environment == AppEnvironment.development;
}

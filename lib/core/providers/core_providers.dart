import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/app/config/app_env.dart';
import 'package:sport_xp/core/logging/app_logger.dart';
import 'package:sport_xp/core/network/api_client.dart';
import 'package:sport_xp/core/network/api_endpoints.dart';
import 'package:sport_xp/core/network/interceptors/auth_interceptor.dart';
import 'package:sport_xp/core/network/interceptors/logging_interceptor.dart';
import 'package:sport_xp/core/sports/sport_registry.dart';
import 'package:sport_xp/core/storage/activity_storage.dart';
import 'package:sport_xp/core/storage/key_value_storage.dart';
import 'package:sport_xp/core/storage/token_storage.dart';
import 'package:sport_xp/core/storage/user_storage.dart';
import 'package:sport_xp/core/xp/achievements.dart';
import 'package:sport_xp/core/xp/streak_calculator.dart';
import 'package:sport_xp/core/xp/xp_engine.dart';
import 'package:sport_xp/core/xp/xp_rules_config.dart';

/// Configuration d'environnement active.
final appEnvProvider = Provider<AppEnv>((ref) {
  return AppEnv.fromDartDefine();
});

/// Journaliseur applicatif centralisé.
final appLoggerProvider = Provider<AppLogger>((ref) {
  final env = ref.watch(appEnvProvider);
  return AppLogger(
    minLevel: env.isDevelopment ? LogLevel.debug : LogLevel.info,
  );
});

/// Stockage clé-valeur local (surchargé au démarrage dans `ProviderScope`).
final keyValueStorageProvider = Provider<KeyValueStorage>((ref) {
  return InMemoryKeyValueStorage();
});

/// Stockage des jetons d'authentification.
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return KeyValueTokenStorage(ref.watch(keyValueStorageProvider));
});

/// Stockage du profil et de la session utilisateur locale.
final userStorageProvider = Provider<UserStorage>((ref) {
  return KeyValueUserStorage(ref.watch(keyValueStorageProvider));
});

/// Stockage local des séances sportives par utilisateur.
final activityStorageProvider = Provider<ActivityStorage>((ref) {
  return KeyValueActivityStorage(ref.watch(keyValueStorageProvider));
});

/// Registre extensible des disciplines sportives.
final sportRegistryProvider = Provider<SportRegistry>((ref) {
  return SportRegistry();
});

/// Configuration paramétrable des règles du moteur XP.
final xpRulesConfigProvider = Provider<XpRulesConfig>((ref) {
  return const XpRulesConfig();
});

/// Moteur de calcul XP centralisé et indépendant de l'interface.
final xpEngineProvider = Provider<XpEngine>((ref) {
  return XpEngine(rules: ref.watch(xpRulesConfigProvider));
});

/// Évaluateur automatique des badges et récompenses SportXP.
final achievementEngineProvider = Provider<AchievementEngine>((ref) {
  return AchievementEngine(xpEngine: ref.watch(xpEngineProvider));
});

/// Calculateur des séries et du calendrier d'activité SportXP.
final streakCalculatorProvider = Provider<StreakCalculator>((ref) {
  return StreakCalculator(xpEngine: ref.watch(xpEngineProvider));
});

/// Instance Dio configurée avec intercepteurs d'authentification et de logs.
final dioProvider = Provider<Dio>((ref) {
  final env = ref.watch(appEnvProvider);
  final logger = ref.watch(appLoggerProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: env.apiBaseUrl,
      connectTimeout: env.connectTimeout,
      receiveTimeout: env.receiveTimeout,
      headers: const <String, dynamic>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.addAll(<Interceptor>[
    AuthInterceptor(
      tokenStorage,
      onRefreshToken: (refreshToken) async {
        final refreshDio = Dio(BaseOptions(baseUrl: env.apiBaseUrl));
        final response = await refreshDio.post<Map<String, dynamic>>(
          ApiEndpoints.refreshToken,
          data: <String, dynamic>{'refreshToken': refreshToken},
        );
        return response.data?['accessToken'] as String?;
      },
    ),
    LoggingInterceptor(
      logger,
      enabled: env.enableNetworkLogs,
    ),
  ]);

  return dio;
});

/// Client API abstrait utilisé par tous les services distants.
final apiClientProvider = Provider<ApiClient>((ref) {
  return DioApiClient(ref.watch(dioProvider));
});

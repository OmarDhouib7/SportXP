import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_xp/app/app.dart';
import 'package:sport_xp/app/config/app_env.dart';
import 'package:sport_xp/core/logging/app_logger.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/storage/key_value_storage.dart';

/// Initialise l'ensemble des dépendances techniques de bas niveau avant
/// le montage de l'arbre de widgets (`ProviderScope`).
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final env = AppEnv.fromDartDefine();
  final logger = AppLogger(
    minLevel: env.isDevelopment ? LogLevel.debug : LogLevel.info,
  );

  // Capture globale des erreurs Flutter et asynchrones non interceptées.
  FlutterError.onError = (details) {
    logger.error(
      'Erreur Flutter non gérée',
      scope: 'FlutterError',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error(
      'Erreur plateforme asynchrone non gérée',
      scope: 'PlatformDispatcher',
      error: error,
      stackTrace: stackTrace,
    );
    return true;
  };

  final preferences = await SharedPreferences.getInstance();
  final storage = SharedPreferencesStorage(preferences);

  logger.info(
    'SportXP initialisé (${env.environment.name})',
    scope: 'Bootstrap',
  );

  runApp(
    ProviderScope(
      overrides: [
        appEnvProvider.overrideWithValue(env),
        appLoggerProvider.overrideWithValue(logger),
        keyValueStorageProvider.overrideWithValue(storage),
      ],
      child: const SportXpApp(),
    ),
  );
}

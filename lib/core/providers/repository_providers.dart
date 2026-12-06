import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/repositories/activity_repository.dart';
import 'package:sport_xp/core/repositories/auth_repository.dart';
import 'package:sport_xp/core/repositories/progression_repository.dart';
import 'package:sport_xp/core/repositories/sport_repository.dart';
import 'package:sport_xp/core/repositories/user_repository.dart';
import 'package:sport_xp/core/services/activity_service.dart';
import 'package:sport_xp/core/services/auth_service.dart';
import 'package:sport_xp/core/services/local_activity_service.dart';
import 'package:sport_xp/core/services/local_auth_service.dart';
import 'package:sport_xp/core/services/local_progression_service.dart';
import 'package:sport_xp/core/services/local_user_service.dart';
import 'package:sport_xp/core/services/progression_service.dart';
import 'package:sport_xp/core/services/sport_catalog_service.dart';
import 'package:sport_xp/core/services/user_service.dart';

// Services

final localAuthServiceProvider = Provider<LocalAuthService>((ref) {
  return LocalAuthService(
    ref.watch(keyValueStorageProvider),
    ref.watch(userStorageProvider),
  );
});

final authServiceProvider = Provider<AuthService>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useRemoteApi) {
    return RemoteAuthService(ref.watch(apiClientProvider));
  }
  return ref.watch(localAuthServiceProvider);
});

final userServiceProvider = Provider<UserService>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useRemoteApi) {
    return RemoteUserService(ref.watch(apiClientProvider));
  }
  return LocalUserService(
    ref.watch(userStorageProvider),
    localAuthService: ref.watch(localAuthServiceProvider),
  );
});

final activityServiceProvider = Provider<ActivityService>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useRemoteApi) {
    return RemoteActivityService(ref.watch(apiClientProvider));
  }
  return LocalActivityService(
    ref.watch(activityStorageProvider),
    ref.watch(userStorageProvider),
    ref.watch(sportRegistryProvider),
    ref.watch(xpEngineProvider),
  );
});

final progressionServiceProvider = Provider<ProgressionService>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useRemoteApi) {
    return RemoteProgressionService(ref.watch(apiClientProvider));
  }
  return LocalProgressionService(
    ref.watch(activityStorageProvider),
    ref.watch(userStorageProvider),
    ref.watch(xpEngineProvider),
  );
});

final sportCatalogServiceProvider = Provider<SportCatalogService>((ref) {
  return RemoteSportCatalogService(ref.watch(apiClientProvider));
});

// Repositories

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authServiceProvider),
    ref.watch(tokenStorageProvider),
    ref.watch(userStorageProvider),
  );
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(
    ref.watch(userServiceProvider),
    ref.watch(userStorageProvider),
  );
});

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepositoryImpl(ref.watch(activityServiceProvider));
});

final progressionRepositoryProvider = Provider<ProgressionRepository>((ref) {
  return ProgressionRepositoryImpl(ref.watch(progressionServiceProvider));
});

final sportRepositoryProvider = Provider<SportRepository>((ref) {
  return SportRepositoryImpl(
    ref.watch(sportRegistryProvider),
    ref.watch(sportCatalogServiceProvider),
  );
});

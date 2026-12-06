import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/repositories/activity_repository.dart';
import 'package:sport_xp/core/repositories/auth_repository.dart';
import 'package:sport_xp/core/repositories/progression_repository.dart';
import 'package:sport_xp/core/repositories/sport_repository.dart';
import 'package:sport_xp/core/repositories/user_repository.dart';
import 'package:sport_xp/core/services/activity_service.dart';
import 'package:sport_xp/core/services/auth_service.dart';
import 'package:sport_xp/core/services/progression_service.dart';
import 'package:sport_xp/core/services/sport_catalog_service.dart';
import 'package:sport_xp/core/services/user_service.dart';

// Services

final authServiceProvider = Provider<AuthService>((ref) {
  return RemoteAuthService(ref.watch(apiClientProvider));
});

final userServiceProvider = Provider<UserService>((ref) {
  return RemoteUserService(ref.watch(apiClientProvider));
});

final activityServiceProvider = Provider<ActivityService>((ref) {
  return RemoteActivityService(ref.watch(apiClientProvider));
});

final progressionServiceProvider = Provider<ProgressionService>((ref) {
  return RemoteProgressionService(ref.watch(apiClientProvider));
});

final sportCatalogServiceProvider = Provider<SportCatalogService>((ref) {
  return RemoteSportCatalogService(ref.watch(apiClientProvider));
});

// Repositories

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authServiceProvider),
    ref.watch(tokenStorageProvider),
  );
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(ref.watch(userServiceProvider));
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

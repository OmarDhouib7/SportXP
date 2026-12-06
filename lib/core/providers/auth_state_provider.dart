import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/auth_session.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/repository_providers.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';

/// États possibles de la session utilisateur pour le routage global.
enum AuthSessionStatus {
  initializing,
  authenticated,
  unauthenticated,
}

/// Contrôleur réactif de l'état de session utilisé par le routeur pour
/// gérer le splash screen, la persistance de session et la protection des routes.
class AuthStateNotifier extends Notifier<AuthSessionStatus> {
  @override
  AuthSessionStatus build() {
    unawaited(_restoreSession());
    return AuthSessionStatus.initializing;
  }

  Future<void> _restoreSession() async {
    final logger = ref.read(appLoggerProvider);
    final authRepo = ref.read(authRepositoryProvider);
    final userRepo = ref.read(userRepositoryProvider);
    final profileNotifier = ref.read(userProfileProvider.notifier);

    final tokens = await authRepo.getStoredTokens();
    if (tokens == null || tokens.isExpired()) {
      profileNotifier.clear();
      state = AuthSessionStatus.unauthenticated;
      return;
    }

    final profileResult = await userRepo.getCurrentUser();
    switch (profileResult) {
      case Success<UserProfile>(:final data):
        profileNotifier.setProfile(data);
        state = AuthSessionStatus.authenticated;
      case FailureResult<UserProfile>(:final failure):
        if (failure is UnauthorizedFailure) {
          await authRepo.signOut();
          profileNotifier.clear();
          state = AuthSessionStatus.unauthenticated;
          return;
        }

        final cached = await userRepo.getCachedUser();
        if (cached != null) {
          logger.warning(
            'Profil restauré depuis le cache local après échec réseau',
            scope: 'AuthState',
            error: failure,
          );
          profileNotifier.setProfile(cached);
          state = AuthSessionStatus.authenticated;
        } else {
          logger.warning(
            'Impossible de restaurer la session utilisateur',
            scope: 'AuthState',
            error: failure,
          );
          state = AuthSessionStatus.unauthenticated;
        }
    }
  }

  /// Connecte l'utilisateur, persiste sa session et charge son profil.
  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
  }) async {
    final result = await ref.read(authRepositoryProvider).signIn(
          email: email,
          password: password,
        );

    if (result case Success<AuthSession>()) {
      await ref
          .read(userProfileProvider.notifier)
          .loadProfile(showLoading: false);
      state = AuthSessionStatus.authenticated;
    }
    return result;
  }

  /// Crée un nouveau compte, persiste la session et initialise le profil.
  Future<Result<AuthSession>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final result = await ref.read(authRepositoryProvider).register(
          firstName: firstName,
          lastName: lastName,
          email: email,
          password: password,
        );

    if (result case Success<AuthSession>()) {
      await ref
          .read(userProfileProvider.notifier)
          .loadProfile(showLoading: false);
      state = AuthSessionStatus.authenticated;
    }
    return result;
  }

  /// Déclenche une demande de réinitialisation de mot de passe.
  Future<Result<void>> requestPasswordReset({required String email}) {
    return ref
        .read(authRepositoryProvider)
        .requestPasswordReset(email: email);
  }

  /// Force une nouvelle vérification de session (ex: retry depuis Splash).
  Future<void> retryRestoreSession() async {
    state = AuthSessionStatus.initializing;
    await _restoreSession();
  }

  /// Marque la session comme authentifiée (ex: après connexion réussie).
  void markAuthenticated() {
    state = AuthSessionStatus.authenticated;
  }

  /// Révoque la session courante et nettoie le stockage local.
  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    ref.read(userProfileProvider.notifier).clear();
    state = AuthSessionStatus.unauthenticated;
  }
}

final authStateProvider =
    NotifierProvider<AuthStateNotifier, AuthSessionStatus>(
  AuthStateNotifier.new,
);

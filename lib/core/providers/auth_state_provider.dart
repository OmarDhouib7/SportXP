import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/providers/repository_providers.dart';

/// États possibles de la session utilisateur pour le routage global.
enum AuthSessionStatus {
  initializing,
  authenticated,
  unauthenticated,
}

/// Contrôleur réactif de l'état de session utilisé par le routeur pour
/// protéger les routes privées dès l'intégration de l'authentification.
class AuthStateNotifier extends Notifier<AuthSessionStatus> {
  @override
  AuthSessionStatus build() {
    unawaited(_checkStoredSession());
    return AuthSessionStatus.initializing;
  }

  Future<void> _checkStoredSession() async {
    final tokens = await ref.read(authRepositoryProvider).getStoredTokens();
    if (tokens != null && !tokens.isExpired()) {
      state = AuthSessionStatus.authenticated;
    } else {
      state = AuthSessionStatus.unauthenticated;
    }
  }

  /// Marque la session comme authentifiée (ex: après connexion réussie).
  void markAuthenticated() {
    state = AuthSessionStatus.authenticated;
  }

  /// Révoque la session courante et nettoie le stockage local.
  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = AuthSessionStatus.unauthenticated;
  }
}

final authStateProvider =
    NotifierProvider<AuthStateNotifier, AuthSessionStatus>(
  AuthStateNotifier.new,
);

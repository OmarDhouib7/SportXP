import 'package:equatable/equatable.dart';

/// Hiérarchie scellée des erreurs métier et techniques de SportXP.
///
/// Permet un traitement exhaustif via `switch` dans l'UI et les repositories
/// tout en séparant les messages techniques destinés aux logs des messages
/// compréhensibles pour l'utilisateur.
sealed class AppFailure extends Equatable {
  const AppFailure({
    required this.message,
    this.code,
    this.cause,
    this.stackTrace,
  });

  /// Message lisible, adapté à un affichage utilisateur ou fallback.
  final String message;

  /// Code d'erreur optionnel (ex: code HTTP ou code métier backend).
  final String? code;

  /// Exception d'origine conservée pour le diagnostic technique.
  final Object? cause;

  /// Stack trace d'origine conservée pour la journalisation.
  final StackTrace? stackTrace;

  @override
  List<Object?> get props => <Object?>[message, code];
}

/// Erreur liée à la connectivité réseau (hors ligne, timeout, DNS).
final class NetworkFailure extends AppFailure {
  const NetworkFailure({
    super.message =
        'Connexion impossible. Vérifiez votre accès internet et réessayez.',
    super.code = 'NETWORK_ERROR',
    super.cause,
    super.stackTrace,
    this.isTimeout = false,
  });

  /// Indique si l'erreur provient spécifiquement d'un délai dépassé.
  final bool isTimeout;

  @override
  List<Object?> get props => <Object?>[message, code, isTimeout];
}

/// Erreur renvoyée par le serveur backend (5xx ou erreur API structurée).
final class ServerFailure extends AppFailure {
  const ServerFailure({
    super.message = 'Le serveur est momentanément indisponible.',
    super.code = 'SERVER_ERROR',
    super.cause,
    super.stackTrace,
    this.statusCode,
  });

  /// Code HTTP retourné par l'API (ex: 500, 502, 503).
  final int? statusCode;

  @override
  List<Object?> get props => <Object?>[message, code, statusCode];
}

/// Erreur d'authentification ou d'autorisation (401 / 403).
final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({
    super.message = 'Votre session a expiré. Veuillez vous reconnecter.',
    super.code = 'UNAUTHORIZED',
    super.cause,
    super.stackTrace,
  });
}

/// Ressource introuvable côté serveur ou localement (404).
final class NotFoundFailure extends AppFailure {
  const NotFoundFailure({
    super.message = 'La ressource demandée est introuvable.',
    super.code = 'NOT_FOUND',
    super.cause,
    super.stackTrace,
  });
}

/// Erreur de validation des données (champs invalides, 400 / 422).
final class ValidationFailure extends AppFailure {
  const ValidationFailure({
    super.message = 'Certaines informations saisies sont invalides.',
    super.code = 'VALIDATION_ERROR',
    super.cause,
    super.stackTrace,
    this.fieldErrors = const <String, String>{},
  });

  /// Erreurs détaillées indexées par nom de champ.
  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => <Object?>[message, code, fieldErrors];
}

/// Erreur de lecture ou d'écriture dans le stockage local / cache.
final class CacheFailure extends AppFailure {
  const CacheFailure({
    super.message = 'Impossible d’accéder aux données locales.',
    super.code = 'CACHE_ERROR',
    super.cause,
    super.stackTrace,
  });
}

/// Erreur inattendue non catégorisée.
final class UnknownFailure extends AppFailure {
  const UnknownFailure({
    super.message = 'Une erreur inattendue est survenue.',
    super.code = 'UNKNOWN_ERROR',
    super.cause,
    super.stackTrace,
  });
}

import 'package:sport_xp/core/error/app_failure.dart';

/// Type de retour fonctionnel représentant soit un succès [Success],
/// soit un échec typé [FailureResult].
///
/// Évite la propagation d'exceptions non contrôlées entre la couche
/// données (services/repositories) et la couche présentation.
sealed class Result<T> {
  const Result();

  /// Crée un résultat en succès.
  const factory Result.success(T data) = Success<T>;

  /// Crée un résultat en échec.
  const factory Result.failure(AppFailure failure) = FailureResult<T>;

  /// Indique si le résultat est un succès.
  bool get isSuccess => this is Success<T>;

  /// Indique si le résultat est un échec.
  bool get isFailure => this is FailureResult<T>;

  /// Retourne la valeur si succès, sinon `null`.
  T? get dataOrNull => switch (this) {
        Success<T>(:final data) => data,
        FailureResult<T>() => null,
      };

  /// Retourne l'échec si échec, sinon `null`.
  AppFailure? get failureOrNull => switch (this) {
        Success<T>() => null,
        FailureResult<T>(:final failure) => failure,
      };

  /// Applique une fonction selon l'état du résultat.
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(AppFailure failure) onFailure,
  }) {
    return switch (this) {
      Success<T>(:final data) => onSuccess(data),
      FailureResult<T>(:final failure) => onFailure(failure),
    };
  }

  /// Transforme la valeur encapsulée en cas de succès.
  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success<T>(:final data) => Result<R>.success(transform(data)),
      FailureResult<T>(:final failure) => Result<R>.failure(failure),
    };
  }

  /// Chaîne une opération asynchrone retournant un [Result].
  Future<Result<R>> flatMapAsync<R>(
    Future<Result<R>> Function(T data) transform,
  ) {
    return switch (this) {
      Success<T>(:final data) => transform(data),
      FailureResult<T>(:final failure) =>
        Future<Result<R>>.value(Result<R>.failure(failure)),
    };
  }
}

/// Variante représentant un résultat valide contenant [data].
final class Success<T> extends Result<T> {
  const Success(this.data);

  /// Donnée produite par l'opération.
  final T data;
}

/// Variante représentant un échec contenant [failure].
final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  /// Détail typé de l'erreur survenue.
  final AppFailure failure;
}

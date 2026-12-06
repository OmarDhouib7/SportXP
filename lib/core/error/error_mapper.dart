import 'dart:async';

import 'package:dio/dio.dart';
import 'package:sport_xp/core/error/app_failure.dart';

/// Convertit toute exception technique (`DioException`, `FormatException`, etc.)
/// en une instance typée de [AppFailure].
abstract final class ErrorMapper {
  /// Transforme une erreur brute en [AppFailure] exploitable par l'application.
  static AppFailure map(Object error, [StackTrace? stackTrace]) {
    if (error is AppFailure) {
      return error;
    }

    if (error is DioException) {
      return _mapDioException(error, stackTrace ?? error.stackTrace);
    }

    if (error is TimeoutException) {
      return NetworkFailure(
        message: 'La requête a pris trop de temps. Veuillez réessayer.',
        isTimeout: true,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (error is FormatException) {
      return ServerFailure(
        message: 'Réponse serveur invalide ou illisible.',
        code: 'INVALID_FORMAT',
        cause: error,
        stackTrace: stackTrace,
      );
    }

    return UnknownFailure(
      cause: error,
      stackTrace: stackTrace,
    );
  }

  static AppFailure _mapDioException(
    DioException error,
    StackTrace? stackTrace,
  ) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return NetworkFailure(
          message: 'Délai de connexion dépassé. Vérifiez votre réseau.',
          isTimeout: true,
          cause: error,
          stackTrace: stackTrace,
        );
      case DioExceptionType.connectionError:
        return NetworkFailure(
          cause: error,
          stackTrace: stackTrace,
        );
      case DioExceptionType.cancel:
        return NetworkFailure(
          message: 'La requête a été annulée.',
          code: 'REQUEST_CANCELLED',
          cause: error,
          stackTrace: stackTrace,
        );
      case DioExceptionType.badCertificate:
        return NetworkFailure(
          message: 'Connexion sécurisée impossible avec le serveur.',
          code: 'BAD_CERTIFICATE',
          cause: error,
          stackTrace: stackTrace,
        );
      case DioExceptionType.badResponse:
        return _mapHttpResponse(error.response, error, stackTrace);
      case DioExceptionType.unknown:
        return NetworkFailure(
          cause: error,
          stackTrace: stackTrace,
        );
    }
  }

  static AppFailure _mapHttpResponse(
    Response<dynamic>? response,
    DioException error,
    StackTrace? stackTrace,
  ) {
    final statusCode = response?.statusCode;
    final payload = response?.data;
    final serverMessage = _extractMessage(payload);

    if (statusCode == 401 || statusCode == 403) {
      return UnauthorizedFailure(
        message: serverMessage ??
            'Votre session a expiré. Veuillez vous reconnecter.',
        code: 'HTTP_$statusCode',
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (statusCode == 404) {
      return NotFoundFailure(
        message: serverMessage ?? 'La ressource demandée est introuvable.',
        code: 'HTTP_404',
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (statusCode == 400 || statusCode == 422) {
      return ValidationFailure(
        message:
            serverMessage ?? 'Certaines informations saisies sont invalides.',
        code: 'HTTP_$statusCode',
        fieldErrors: _extractFieldErrors(payload),
        cause: error,
        stackTrace: stackTrace,
      );
    }

    return ServerFailure(
      message: serverMessage ?? 'Erreur serveur (${statusCode ?? 'inconnue'}).',
      code: statusCode != null ? 'HTTP_$statusCode' : 'SERVER_ERROR',
      statusCode: statusCode,
      cause: error,
      stackTrace: stackTrace,
    );
  }

  static String? _extractMessage(dynamic payload) {
    if (payload is Map<String, dynamic>) {
      final msg = payload['message'] ?? payload['error'];
      if (msg is String && msg.trim().isNotEmpty) {
        return msg.trim();
      }
    }
    return null;
  }

  static Map<String, String> _extractFieldErrors(dynamic payload) {
    if (payload is Map<String, dynamic>) {
      final errors = payload['errors'];
      if (errors is Map<String, dynamic>) {
        return errors.map(
          (key, value) => MapEntry(
            key,
            value is List && value.isNotEmpty
                ? value.first.toString()
                : value.toString(),
          ),
        );
      }
    }
    return const <String, String>{};
  }
}

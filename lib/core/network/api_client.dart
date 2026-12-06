import 'package:dio/dio.dart';
import 'package:sport_xp/core/error/error_mapper.dart';
import 'package:sport_xp/core/error/result.dart';

/// Fonction de désérialisation générique appliquée au corps JSON d'une réponse.
typedef JsonDecoder<T> = T Function(dynamic data);

/// Contrat d'accès HTTP découplé du client sous-jacent.
///
/// Toutes les méthodes retournent un [Result<T>] afin de garantir une
/// gestion homogène des erreurs réseau et serveur.
abstract interface class ApiClient {
  Future<Result<T>> get<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  });

  Future<Result<T>> post<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  });

  Future<Result<T>> put<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  });

  Future<Result<T>> patch<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  });

  Future<Result<T>> delete<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  });
}

/// Implémentation de [ApiClient] reposant sur [Dio].
class DioApiClient implements ApiClient {
  DioApiClient(this._dio);

  final Dio _dio;

  @override
  Future<Result<T>> get<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) {
    return _request(
      method: 'GET',
      path: path,
      decoder: decoder,
      queryParameters: queryParameters,
      requiresAuth: requiresAuth,
    );
  }

  @override
  Future<Result<T>> post<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) {
    return _request(
      method: 'POST',
      path: path,
      decoder: decoder,
      data: data,
      queryParameters: queryParameters,
      requiresAuth: requiresAuth,
    );
  }

  @override
  Future<Result<T>> put<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) {
    return _request(
      method: 'PUT',
      path: path,
      decoder: decoder,
      data: data,
      queryParameters: queryParameters,
      requiresAuth: requiresAuth,
    );
  }

  @override
  Future<Result<T>> patch<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) {
    return _request(
      method: 'PATCH',
      path: path,
      decoder: decoder,
      data: data,
      queryParameters: queryParameters,
      requiresAuth: requiresAuth,
    );
  }

  @override
  Future<Result<T>> delete<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) {
    return _request(
      method: 'DELETE',
      path: path,
      decoder: decoder,
      data: data,
      queryParameters: queryParameters,
      requiresAuth: requiresAuth,
    );
  }

  Future<Result<T>> _request<T>({
    required String method,
    required String path,
    required JsonDecoder<T> decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          method: method,
          extra: <String, dynamic>{'requiresAuth': requiresAuth},
        ),
      );
      return Result<T>.success(decoder(response.data));
    } catch (error, stackTrace) {
      return Result<T>.failure(ErrorMapper.map(error, stackTrace));
    }
  }
}

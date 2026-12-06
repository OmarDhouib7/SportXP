import 'dart:async';

import 'package:dio/dio.dart';
import 'package:sport_xp/core/storage/token_storage.dart';

/// Callback optionnel chargé de rafraîchir le jeton sur réponse `401`.
typedef TokenRefreshHandler = Future<String?> Function(String refreshToken);

/// Intercepteur HTTP injectant automatiquement le jeton Bearer courant
/// et déclenchant un rafraîchissement transparent en cas d'expiration.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(
    this._tokenStorage, {
    this.onRefreshToken,
    this.onSessionExpired,
  });

  final TokenStorage _tokenStorage;
  final TokenRefreshHandler? onRefreshToken;
  final FutureOr<void> Function()? onSessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final requiresAuth = options.extra['requiresAuth'] as bool? ?? true;
    if (!requiresAuth) {
      handler.next(options);
      return;
    }

    final tokens = await _tokenStorage.readTokens();
    if (tokens != null && tokens.accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401 ||
        err.requestOptions.extra['retriedAuth'] == true) {
      handler.next(err);
      return;
    }

    final refreshHandler = onRefreshToken;
    final tokens = await _tokenStorage.readTokens();
    if (refreshHandler == null ||
        tokens == null ||
        tokens.refreshToken.isEmpty) {
      await _tokenStorage.clearTokens();
      await onSessionExpired?.call();
      handler.next(err);
      return;
    }

    try {
      final newAccessToken = await refreshHandler(tokens.refreshToken);
      if (newAccessToken == null || newAccessToken.isEmpty) {
        await _tokenStorage.clearTokens();
        await onSessionExpired?.call();
        handler.next(err);
        return;
      }

      await _tokenStorage.saveTokens(
        tokens.copyWith(accessToken: newAccessToken),
      );

      final retryOptions = err.requestOptions;
      retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      retryOptions.extra['retriedAuth'] = true;

      final dio = Dio(BaseOptions(baseUrl: retryOptions.baseUrl));
      final response = await dio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } catch (_) {
      await _tokenStorage.clearTokens();
      await onSessionExpired?.call();
      handler.next(err);
    }
  }
}

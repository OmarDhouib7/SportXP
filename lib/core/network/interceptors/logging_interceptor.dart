import 'package:dio/dio.dart';
import 'package:sport_xp/core/logging/app_logger.dart';

/// Intercepteur journalisant les échanges HTTP via [AppLogger]
/// sans exposer les en-têtes sensibles (`Authorization`).
class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(
    this._logger, {
    this.enabled = true,
  });

  final AppLogger _logger;
  final bool enabled;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (enabled) {
      _logger.debug(
        '--> ${options.method} ${options.uri}',
        scope: 'HTTP',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (enabled) {
      _logger.debug(
        '<-- ${response.statusCode} ${response.requestOptions.uri}',
        scope: 'HTTP',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (enabled) {
      _logger.warning(
        '<-- ERR ${err.response?.statusCode ?? err.type.name} '
        '${err.requestOptions.uri}',
        scope: 'HTTP',
        error: err.message,
      );
    }
    handler.next(err);
  }
}

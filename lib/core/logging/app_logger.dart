import 'dart:developer' as developer;

/// Niveaux de journalisation supportés par [AppLogger].
enum LogLevel {
  debug,
  info,
  warning,
  error,
}

/// Service de journalisation structurée sans dépendance à `print`.
class AppLogger {
  const AppLogger({
    this.minLevel = LogLevel.debug,
    this.tag = 'SportXP',
  });

  /// Niveau minimum affiché.
  final LogLevel minLevel;

  /// Préfixe logique des journaux.
  final String tag;

  /// Enregistre un message de débogage.
  void debug(String message, {String? scope}) {
    _log(LogLevel.debug, message, scope: scope);
  }

  /// Enregistre une information métier ou technique.
  void info(String message, {String? scope}) {
    _log(LogLevel.info, message, scope: scope);
  }

  /// Enregistre un avertissement non bloquant.
  void warning(String message, {String? scope, Object? error}) {
    _log(LogLevel.warning, message, scope: scope, error: error);
  }

  /// Enregistre une erreur critique avec contexte et stack trace.
  void error(
    String message, {
    String? scope,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      LogLevel.error,
      message,
      scope: scope,
      error: error,
      stackTrace: stackTrace,
    );
  }

  void _log(
    LogLevel level,
    String message, {
    String? scope,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (level.index < minLevel.index) {
      return;
    }

    final loggerName = scope != null ? '$tag/$scope' : tag;
    developer.log(
      '[${level.name.toUpperCase()}] $message',
      name: loggerName,
      error: error,
      stackTrace: stackTrace,
      level: _toDeveloperLevel(level),
    );
  }

  int _toDeveloperLevel(LogLevel level) {
    return switch (level) {
      LogLevel.debug => 500,
      LogLevel.info => 800,
      LogLevel.warning => 900,
      LogLevel.error => 1000,
    };
  }
}

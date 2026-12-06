import 'package:equatable/equatable.dart';

/// Jetons OAuth/JWT utilisés pour authentifier les requêtes API.
class AuthTokens extends Equatable {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    return AuthTokens(
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  /// Indique si le jeton d'accès a expiré (avec une marge de sécurité).
  bool isExpired({Duration safetyMargin = const Duration(seconds: 30)}) {
    return DateTime.now().toUtc().isAfter(expiresAt.toUtc().subtract(safetyMargin));
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresAt': expiresAt.toUtc().toIso8601String(),
    };
  }

  AuthTokens copyWith({
    String? accessToken,
    String? refreshToken,
    DateTime? expiresAt,
  }) {
    return AuthTokens(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[accessToken, refreshToken, expiresAt];
}

/// Session utilisateur authentifiée.
class AuthSession extends Equatable {
  const AuthSession({
    required this.userId,
    required this.tokens,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      userId: json['userId'] as String? ?? '',
      tokens: AuthTokens.fromJson(
        json['tokens'] as Map<String, dynamic>? ?? const <String, dynamic>{},
      ),
    );
  }

  final String userId;
  final AuthTokens tokens;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'userId': userId,
      'tokens': tokens.toJson(),
    };
  }

  @override
  List<Object?> get props => <Object?>[userId, tokens];
}

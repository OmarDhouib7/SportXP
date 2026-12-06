import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/auth_session.dart';
import 'package:sport_xp/core/network/api_client.dart';
import 'package:sport_xp/core/network/api_endpoints.dart';
import 'package:sport_xp/core/network/json_helpers.dart';

/// Contrat du service distant d'authentification.
abstract interface class AuthService {
  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
  });

  Future<Result<AuthSession>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  Future<Result<void>> requestPasswordReset({
    required String email,
  });

  Future<Result<AuthTokens>> refreshTokens(String refreshToken);

  Future<Result<void>> signOut();
}

/// Implémentation REST de [AuthService].
class RemoteAuthService implements AuthService {
  RemoteAuthService(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
  }) {
    return _apiClient.post<AuthSession>(
      ApiEndpoints.login,
      requiresAuth: false,
      data: <String, dynamic>{
        'email': email,
        'password': password,
      },
      decoder: (data) => AuthSession.fromJson(JsonHelpers.asMap(data)),
    );
  }

  @override
  Future<Result<AuthSession>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) {
    final displayName = '$firstName $lastName'.trim();
    return _apiClient.post<AuthSession>(
      ApiEndpoints.register,
      requiresAuth: false,
      data: <String, dynamic>{
        'firstName': firstName,
        'lastName': lastName,
        'displayName': displayName,
        'email': email,
        'password': password,
      },
      decoder: (data) => AuthSession.fromJson(JsonHelpers.asMap(data)),
    );
  }

  @override
  Future<Result<void>> requestPasswordReset({
    required String email,
  }) {
    return _apiClient.post<void>(
      ApiEndpoints.forgotPassword,
      requiresAuth: false,
      data: <String, dynamic>{'email': email},
      decoder: (_) {},
    );
  }

  @override
  Future<Result<AuthTokens>> refreshTokens(String refreshToken) {
    return _apiClient.post<AuthTokens>(
      ApiEndpoints.refreshToken,
      requiresAuth: false,
      data: <String, dynamic>{'refreshToken': refreshToken},
      decoder: (data) => AuthTokens.fromJson(JsonHelpers.asMap(data)),
    );
  }

  @override
  Future<Result<void>> signOut() {
    return _apiClient.post<void>(
      ApiEndpoints.logout,
      decoder: (_) {},
    );
  }
}

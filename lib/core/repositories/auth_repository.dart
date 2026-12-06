import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/auth_session.dart';
import 'package:sport_xp/core/services/auth_service.dart';
import 'package:sport_xp/core/storage/token_storage.dart';

/// Contrat du repository d'authentification.
abstract interface class AuthRepository {
  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
  });

  Future<Result<AuthSession>> register({
    required String displayName,
    required String email,
    required String password,
  });

  Future<Result<void>> signOut();

  Future<AuthTokens?> getStoredTokens();
}

/// Implémentation de [AuthRepository] synchronisant l'API et [TokenStorage].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._authService,
    this._tokenStorage,
  );

  final AuthService _authService;
  final TokenStorage _tokenStorage;

  @override
  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
  }) async {
    final result = await _authService.signIn(email: email, password: password);
    if (result case Success<AuthSession>(:final data)) {
      await _tokenStorage.saveTokens(data.tokens);
    }
    return result;
  }

  @override
  Future<Result<AuthSession>> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final result = await _authService.register(
      displayName: displayName,
      email: email,
      password: password,
    );
    if (result case Success<AuthSession>(:final data)) {
      await _tokenStorage.saveTokens(data.tokens);
    }
    return result;
  }

  @override
  Future<Result<void>> signOut() async {
    final result = await _authService.signOut();
    await _tokenStorage.clearTokens();
    return result;
  }

  @override
  Future<AuthTokens?> getStoredTokens() => _tokenStorage.readTokens();
}

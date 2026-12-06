import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/auth_session.dart';
import 'package:sport_xp/core/services/auth_service.dart';
import 'package:sport_xp/core/storage/token_storage.dart';
import 'package:sport_xp/core/storage/user_storage.dart';

/// Contrat du repository d'authentification.
abstract interface class AuthRepository {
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

  Future<Result<void>> signOut();

  Future<AuthTokens?> getStoredTokens();
}

/// Implémentation de [AuthRepository] synchronisant l'API, [TokenStorage]
/// et [UserStorage].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._authService,
    this._tokenStorage,
    this._userStorage,
  );

  final AuthService _authService;
  final TokenStorage _tokenStorage;
  final UserStorage _userStorage;

  @override
  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
  }) async {
    final result = await _authService.signIn(email: email, password: password);
    if (result case Success<AuthSession>(:final data)) {
      await _tokenStorage.saveTokens(data.tokens);
      await _userStorage.saveActiveUserId(data.userId);
    }
    return result;
  }

  @override
  Future<Result<AuthSession>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final result = await _authService.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
    if (result case Success<AuthSession>(:final data)) {
      await _tokenStorage.saveTokens(data.tokens);
      await _userStorage.saveActiveUserId(data.userId);
    }
    return result;
  }

  @override
  Future<Result<void>> requestPasswordReset({
    required String email,
  }) {
    return _authService.requestPasswordReset(email: email);
  }

  @override
  Future<Result<void>> signOut() async {
    final result = await _authService.signOut();
    await _tokenStorage.clearTokens();
    await _userStorage.clearActiveUserId();
    await _userStorage.clearActiveProfile();
    return result;
  }

  @override
  Future<AuthTokens?> getStoredTokens() => _tokenStorage.readTokens();
}

import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/services/user_service.dart';

/// Contrat du repository profil utilisateur.
abstract interface class UserRepository {
  Future<Result<UserProfile>> getCurrentUser();
  Future<Result<UserProfile>> updateProfile({
    String? displayName,
    List<String>? preferredSportIds,
  });
  Future<Result<UserPreferences>> updatePreferences(
    UserPreferences preferences,
  );
}

/// Implémentation de [UserRepository].
class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(this._userService);

  final UserService _userService;

  @override
  Future<Result<UserProfile>> getCurrentUser() =>
      _userService.fetchCurrentUser();

  @override
  Future<Result<UserProfile>> updateProfile({
    String? displayName,
    List<String>? preferredSportIds,
  }) {
    return _userService.updateProfile(
      displayName: displayName,
      preferredSportIds: preferredSportIds,
    );
  }

  @override
  Future<Result<UserPreferences>> updatePreferences(
    UserPreferences preferences,
  ) {
    return _userService.updatePreferences(preferences);
  }
}

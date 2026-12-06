import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/services/user_service.dart';
import 'package:sport_xp/core/storage/user_storage.dart';

/// Contrat du repository profil utilisateur.
abstract interface class UserRepository {
  Future<Result<UserProfile>> getCurrentUser();

  Future<UserProfile?> getCachedUser();

  Future<Result<UserProfile>> updateProfile({
    String? firstName,
    String? lastName,
    String? displayName,
    String? email,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    List<String>? preferredSportIds,
    List<String>? customSports,
    List<SportGoalType>? goals,
    String? personalGoalNote,
    bool clearPersonalGoalNote = false,
    SportLevel? sportLevel,
    bool? onboardingCompleted,
    UserPreferences? preferences,
  });

  Future<Result<UserPreferences>> updatePreferences(
    UserPreferences preferences,
  );
}

/// Implémentation de [UserRepository] assurant le cache local via [UserStorage].
class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(
    this._userService,
    this._userStorage,
  );

  final UserService _userService;
  final UserStorage _userStorage;

  @override
  Future<Result<UserProfile>> getCurrentUser() async {
    final result = await _userService.fetchCurrentUser();
    if (result case Success<UserProfile>(:final data)) {
      await _userStorage.saveActiveProfile(data);
      return result;
    }

    if (result case FailureResult<UserProfile>(:final failure)) {
      if (failure is NetworkFailure) {
        final cached = await _userStorage.readActiveProfile();
        if (cached != null) {
          return Result<UserProfile>.success(cached);
        }
      }
    }
    return result;
  }

  @override
  Future<UserProfile?> getCachedUser() => _userStorage.readActiveProfile();

  @override
  Future<Result<UserProfile>> updateProfile({
    String? firstName,
    String? lastName,
    String? displayName,
    String? email,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    List<String>? preferredSportIds,
    List<String>? customSports,
    List<SportGoalType>? goals,
    String? personalGoalNote,
    bool clearPersonalGoalNote = false,
    SportLevel? sportLevel,
    bool? onboardingCompleted,
    UserPreferences? preferences,
  }) async {
    final result = await _userService.updateProfile(
      firstName: firstName,
      lastName: lastName,
      displayName: displayName,
      email: email,
      avatarUrl: avatarUrl,
      clearAvatarUrl: clearAvatarUrl,
      preferredSportIds: preferredSportIds,
      customSports: customSports,
      goals: goals,
      personalGoalNote: personalGoalNote,
      clearPersonalGoalNote: clearPersonalGoalNote,
      sportLevel: sportLevel,
      onboardingCompleted: onboardingCompleted,
      preferences: preferences,
    );
    if (result case Success<UserProfile>(:final data)) {
      await _userStorage.saveActiveProfile(data);
    }
    return result;
  }

  @override
  Future<Result<UserPreferences>> updatePreferences(
    UserPreferences preferences,
  ) async {
    final result = await _userService.updatePreferences(preferences);
    if (result case Success<UserPreferences>(:final data)) {
      final cached = await _userStorage.readActiveProfile();
      if (cached != null) {
        await _userStorage.saveActiveProfile(cached.copyWith(preferences: data));
      }
    }
    return result;
  }
}

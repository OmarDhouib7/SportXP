import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/network/api_client.dart';
import 'package:sport_xp/core/network/api_endpoints.dart';
import 'package:sport_xp/core/network/json_helpers.dart';

/// Contrat du service distant gérant le profil et les préférences utilisateur.
abstract interface class UserService {
  Future<Result<UserProfile>> fetchCurrentUser();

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

/// Implémentation REST de [UserService].
class RemoteUserService implements UserService {
  RemoteUserService(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<UserProfile>> fetchCurrentUser() {
    return _apiClient.get<UserProfile>(
      ApiEndpoints.currentUser,
      decoder: (data) => UserProfile.fromJson(JsonHelpers.asMap(data)),
    );
  }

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
  }) {
    final payload = <String, dynamic>{
      'firstName': ?firstName,
      'lastName': ?lastName,
      'displayName': ?displayName,
      'email': ?email,
      if (clearAvatarUrl) 'avatarUrl': null else 'avatarUrl': ?avatarUrl,
      'preferredSportIds': ?preferredSportIds,
      'customSports': ?customSports,
      if (goals != null) 'goals': goals.map((g) => g.name).toList(),
      if (clearPersonalGoalNote)
        'personalGoalNote': null
      else
        'personalGoalNote': ?personalGoalNote,
      if (sportLevel != null) 'sportLevel': sportLevel.name,
      'onboardingCompleted': ?onboardingCompleted,
      if (preferences != null) 'preferences': preferences.toJson(),
    };

    return _apiClient.patch<UserProfile>(
      ApiEndpoints.currentUser,
      data: payload,
      decoder: (data) => UserProfile.fromJson(JsonHelpers.asMap(data)),
    );
  }

  @override
  Future<Result<UserPreferences>> updatePreferences(
    UserPreferences preferences,
  ) {
    return _apiClient.put<UserPreferences>(
      ApiEndpoints.userPreferences,
      data: preferences.toJson(),
      decoder: (data) => UserPreferences.fromJson(JsonHelpers.asMap(data)),
    );
  }
}

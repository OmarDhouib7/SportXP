import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/network/api_client.dart';
import 'package:sport_xp/core/network/api_endpoints.dart';
import 'package:sport_xp/core/network/json_helpers.dart';

/// Contrat du service distant gérant le profil et les préférences utilisateur.
abstract interface class UserService {
  Future<Result<UserProfile>> fetchCurrentUser();
  Future<Result<UserProfile>> updateProfile({
    String? displayName,
    List<String>? preferredSportIds,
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
    String? displayName,
    List<String>? preferredSportIds,
  }) {
    return _apiClient.patch<UserProfile>(
      ApiEndpoints.currentUser,
      data: <String, dynamic>{
        'displayName': ?displayName,
        'preferredSportIds': ?preferredSportIds,
      },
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

import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/services/local_auth_service.dart';
import 'package:sport_xp/core/services/user_service.dart';
import 'package:sport_xp/core/storage/user_storage.dart';

/// Implémentation locale et persistante de [UserService] s'appuyant sur [UserStorage].
class LocalUserService implements UserService {
  LocalUserService(
    this._userStorage, {
    this._localAuthService,
    this.simulatedDelay = const Duration(milliseconds: 180),
  });

  final UserStorage _userStorage;
  final LocalAuthService? _localAuthService;
  final Duration simulatedDelay;

  @override
  Future<Result<UserProfile>> fetchCurrentUser() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    try {
      final profile = await _userStorage.readActiveProfile();
      if (profile == null) {
        return const Result<UserProfile>.failure(
          UnauthorizedFailure(
            message: 'Aucune session utilisateur active.',
            code: 'NO_ACTIVE_USER',
          ),
        );
      }
      return Result<UserProfile>.success(profile);
    } catch (error, stackTrace) {
      return Result<UserProfile>.failure(
        CacheFailure(
          message: 'Impossible de charger le profil utilisateur.',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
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
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    try {
      final current = await _userStorage.readActiveProfile();
      if (current == null) {
        return const Result<UserProfile>.failure(
          UnauthorizedFailure(
            message: 'Session expirée. Veuillez vous reconnecter.',
          ),
        );
      }

      final trimmedEmail = email?.trim();
      if (trimmedEmail != null &&
          trimmedEmail.isNotEmpty &&
          trimmedEmail.toLowerCase() != current.email.toLowerCase() &&
          _localAuthService != null) {
        final taken = await _localAuthService.isEmailTakenByOtherUser(
          trimmedEmail,
          current.id,
        );
        if (taken) {
          return const Result<UserProfile>.failure(
            ValidationFailure(
              message: 'Cette adresse email est déjà associée à un autre compte.',
              code: 'EMAIL_ALREADY_EXISTS',
              fieldErrors: <String, String>{
                'email': 'Adresse email déjà utilisée.',
              },
            ),
          );
        }
      }

      final updated = current.copyWith(
        firstName: firstName?.trim(),
        lastName: lastName?.trim(),
        displayName: displayName?.trim(),
        email: trimmedEmail,
        avatarUrl: avatarUrl?.trim(),
        clearAvatarUrl: clearAvatarUrl,
        preferredSportIds: preferredSportIds,
        customSports: customSports,
        goals: goals,
        personalGoalNote: personalGoalNote?.trim(),
        clearPersonalGoalNote: clearPersonalGoalNote,
        sportLevel: sportLevel,
        onboardingCompleted: onboardingCompleted,
        preferences: preferences,
        updatedAt: DateTime.now().toUtc(),
      );

      await _userStorage.saveActiveProfile(updated);
      await _localAuthService?.syncAccountProfile(
        updated,
        previousEmail: current.email,
      );

      return Result<UserProfile>.success(updated);
    } catch (error, stackTrace) {
      return Result<UserProfile>.failure(
        CacheFailure(
          message: 'Impossible d’enregistrer les modifications du profil.',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Result<UserPreferences>> updatePreferences(
    UserPreferences preferences,
  ) async {
    final result = await updateProfile(preferences: preferences);
    return result.map((profile) => profile.preferences);
  }
}

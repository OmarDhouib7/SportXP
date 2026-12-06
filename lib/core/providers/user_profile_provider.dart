import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/providers/repository_providers.dart';

/// Contrôleur réactif du profil utilisateur courant.
///
/// Expose un [AsyncValue<UserProfile?>] exploitable via [AsyncValueWidget]
/// et synchronise toutes les modifications avec [UserRepository].
class UserProfileNotifier extends Notifier<AsyncValue<UserProfile?>> {
  @override
  AsyncValue<UserProfile?> build() {
    return const AsyncData<UserProfile?>(null);
  }

  /// Charge ou rafraîchit le profil utilisateur courant depuis le repository.
  Future<Result<UserProfile>> loadProfile({bool showLoading = true}) async {
    if (showLoading && !state.hasValue) {
      state = const AsyncLoading<UserProfile?>();
    }

    final result = await ref.read(userRepositoryProvider).getCurrentUser();
    switch (result) {
      case Success<UserProfile>(:final data):
        state = AsyncData<UserProfile?>(data);
      case FailureResult<UserProfile>(:final failure):
        state = AsyncError<UserProfile?>(
          failure,
          failure.stackTrace ?? StackTrace.current,
        );
    }
    return result;
  }

  /// Met à jour directement l'état en mémoire (ex: lors de la restauration de session).
  void setProfile(UserProfile? profile) {
    state = AsyncData<UserProfile?>(profile);
  }

  /// Met à jour les informations du profil et persiste les changements.
  Future<Result<UserProfile>> updateProfile({
    String? firstName,
    String? lastName,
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
    final result = await ref.read(userRepositoryProvider).updateProfile(
          firstName: firstName,
          lastName: lastName,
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
      state = AsyncData<UserProfile?>(data);
    }
    return result;
  }

  /// Finalise l'onboarding en enregistrant les sports, objectifs et niveau initial.
  Future<Result<UserProfile>> completeOnboarding({
    required List<String> preferredSportIds,
    required List<SportGoalType> goals,
    required SportLevel sportLevel,
    required int weeklySessionTarget,
    List<String> customSports = const <String>[],
    String? personalGoalNote,
  }) {
    final currentPrefs =
        state.asData?.value?.preferences ?? const UserPreferences();
    final updatedPrefs = currentPrefs.copyWith(
      weeklySessionTarget: weeklySessionTarget,
      minimumRestDaysPerWeek: (7 - weeklySessionTarget).clamp(1, 3),
    );

    return updateProfile(
      preferredSportIds: preferredSportIds,
      customSports: customSports,
      goals: goals,
      personalGoalNote: personalGoalNote,
      clearPersonalGoalNote:
          personalGoalNote == null || personalGoalNote.trim().isEmpty,
      sportLevel: sportLevel,
      onboardingCompleted: true,
      preferences: updatedPrefs,
    );
  }

  /// Réinitialise le profil en mémoire lors de la déconnexion.
  void clear() {
    state = const AsyncData<UserProfile?>(null);
  }
}

final userProfileProvider =
    NotifierProvider<UserProfileNotifier, AsyncValue<UserProfile?>>(
  UserProfileNotifier.new,
);

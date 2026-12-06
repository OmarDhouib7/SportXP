import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/paginated_response.dart';
import 'package:sport_xp/core/providers/auth_state_provider.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/repository_providers.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';
import 'package:sport_xp/core/xp/xp_engine.dart';
import 'package:sport_xp/features/progression/presentation/providers/progression_feedback_provider.dart';

/// Contrôleur réactif de la liste des séances sportives de l'utilisateur.
///
/// Centralise le chargement, la création, la modification, la suppression
/// et l'estimation XP via [XpEngine] sans exposer de logique métier dans l'UI.
class ActivitiesNotifier extends AsyncNotifier<List<ActivitySession>> {
  @override
  Future<List<ActivitySession>> build() async {
    final authStatus = ref.watch(authStateProvider);
    if (authStatus != AuthSessionStatus.authenticated) {
      return const <ActivitySession>[];
    }

    return _fetchAll();
  }

  Future<List<ActivitySession>> _fetchAll() async {
    final result = await ref
        .read(activityRepositoryProvider)
        .getActivities(pageSize: 500);

    return switch (result) {
      Success<PaginatedResponse<ActivitySession>>(:final data) =>
        List<ActivitySession>.unmodifiable(data.items),
      FailureResult<PaginatedResponse<ActivitySession>>(:final failure) =>
        throw failure,
    };
  }

  /// Recharge l'historique complet depuis le repository.
  Future<void> refresh() async {
    state = const AsyncLoading<List<ActivitySession>>();
    state = await AsyncValue.guard(_fetchAll);
  }

  /// Estime le détail XP d'une séance brouillon via [XpEngine].
  XpBreakdown previewXp(ActivitySession draft) {
    final registry = ref.read(sportRegistryProvider);
    final engine = ref.read(xpEngineProvider);
    final profile = ref.read(userProfileProvider).asData?.value;
    final existing = state.asData?.value ?? const <ActivitySession>[];

    return engine.calculateSessionXp(
      XpEvaluationContext(
        session: draft,
        sportDefinition: registry.resolveOrFallback(draft.sportId),
        existingSessions: existing,
        userProfile: profile,
      ),
    );
  }

  /// Crée une nouvelle séance, calcule ses XP et met à jour l'état local.
  Future<Result<ActivitySession>> addActivity(ActivitySession draft) async {
    final previous = state.asData?.value ?? const <ActivitySession>[];
    final result = await ref.read(activityRepositoryProvider).logActivity(draft);
    if (result case Success<ActivitySession>(:final data)) {
      final updated = <ActivitySession>[data, ...previous]
        ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
      final immutableUpdated = List<ActivitySession>.unmodifiable(updated);
      state = AsyncData<List<ActivitySession>>(immutableUpdated);
      ref.read(progressionFeedbackProvider.notifier).onActivityRecorded(
            previousSessions: previous,
            nextSessions: immutableUpdated,
            recordedSession: data,
          );
    }
    return result;
  }

  /// Met à jour une séance existante, recalcule ses XP et rafraîchit la liste.
  Future<Result<ActivitySession>> updateActivity(
    ActivitySession updatedDraft,
  ) async {
    final previous = state.asData?.value ?? const <ActivitySession>[];
    final result = await ref
        .read(activityRepositoryProvider)
        .updateActivity(updatedDraft);
    if (result case Success<ActivitySession>(:final data)) {
      final next = previous
          .map((item) => item.id == data.id ? data : item)
          .toList()
        ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
      final immutableNext = List<ActivitySession>.unmodifiable(next);
      state = AsyncData<List<ActivitySession>>(immutableNext);
      ref.read(progressionFeedbackProvider.notifier).onActivityRecorded(
            previousSessions: previous,
            nextSessions: immutableNext,
            recordedSession: data,
          );
    }
    return result;
  }

  /// Supprime une séance et met à jour l'état réactif.
  Future<Result<void>> deleteActivity(String id) async {
    final result = await ref.read(activityRepositoryProvider).deleteActivity(id);
    if (result case Success<void>()) {
      final current = state.asData?.value ?? const <ActivitySession>[];
      state = AsyncData<List<ActivitySession>>(
        current.where((item) => item.id != id).toList(growable: false),
      );
    }
    return result;
  }

  /// Recherche une séance en mémoire par son identifiant.
  ActivitySession? findById(String id) {
    final items = state.asData?.value;
    if (items == null) {
      return null;
    }
    for (final item in items) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }
}

final activitiesProvider =
    AsyncNotifierProvider<ActivitiesNotifier, List<ActivitySession>>(
  ActivitiesNotifier.new,
);

/// Filtre actif par identifiant de sport dans l'historique (`null` = tous).
class ActivitySportFilterNotifier extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(authStateProvider);
    return null;
  }

  void select(String? sportId) {
    state = sportId;
  }
}

final activitySportFilterProvider =
    NotifierProvider<ActivitySportFilterNotifier, String?>(
  ActivitySportFilterNotifier.new,
);

/// Liste des séances filtrée selon [activitySportFilterProvider].
final filteredActivitiesProvider =
    Provider<AsyncValue<List<ActivitySession>>>((ref) {
  final filter = ref.watch(activitySportFilterProvider);
  final asyncActivities = ref.watch(activitiesProvider);

  return asyncActivities.whenData((sessions) {
    if (filter == null || filter.isEmpty) {
      return sessions;
    }
    return sessions
        .where((session) => session.sportId == filter)
        .toList(growable: false);
  });
});

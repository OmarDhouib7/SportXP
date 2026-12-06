import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/paginated_response.dart';
import 'package:sport_xp/core/services/activity_service.dart';
import 'package:sport_xp/core/sports/sport_registry.dart';
import 'package:sport_xp/core/storage/activity_storage.dart';
import 'package:sport_xp/core/storage/user_storage.dart';
import 'package:sport_xp/core/xp/xp_engine.dart';

/// Implémentation locale et persistante de [ActivityService].
///
/// S'appuie sur [ActivityStorage] et utilise [XpEngine] pour attribuer ou
/// recalculer automatiquement les points XP lors de chaque création ou
/// modification de séance.
class LocalActivityService implements ActivityService {
  LocalActivityService(
    this._activityStorage,
    this._userStorage,
    this._sportRegistry,
    this._xpEngine, {
    this.simulatedDelay = const Duration(milliseconds: 120),
  });

  final ActivityStorage _activityStorage;
  final UserStorage _userStorage;
  final SportRegistry _sportRegistry;
  final XpEngine _xpEngine;
  final Duration simulatedDelay;

  @override
  Future<Result<PaginatedResponse<ActivitySession>>> fetchActivities({
    int page = 1,
    int pageSize = 20,
    String? sportId,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    try {
      final userId = await _requireActiveUserId();
      if (userId == null) {
        return const Result<PaginatedResponse<ActivitySession>>.failure(
          UnauthorizedFailure(
            message: 'Session expirée. Veuillez vous reconnecter.',
          ),
        );
      }

      final all = await _activityStorage.readActivities(userId);
      final filtered = sportId == null || sportId.isEmpty
          ? all
          : all.where((s) => s.sportId == sportId).toList(growable: false);

      final sorted = List<ActivitySession>.from(filtered)
        ..sort((a, b) => b.startedAt.compareTo(a.startedAt));

      final startIndex = (page - 1) * pageSize;
      final paged = startIndex >= sorted.length
          ? const <ActivitySession>[]
          : sorted.skip(startIndex).take(pageSize).toList(growable: false);

      return Result<PaginatedResponse<ActivitySession>>.success(
        PaginatedResponse<ActivitySession>(
          items: paged,
          page: page,
          pageSize: pageSize,
          totalCount: sorted.length,
          hasMore: startIndex + paged.length < sorted.length,
        ),
      );
    } catch (error, stackTrace) {
      return Result<PaginatedResponse<ActivitySession>>.failure(
        CacheFailure(
          message: 'Impossible de charger vos séances.',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Result<ActivitySession>> fetchActivityById(String id) async {
    try {
      final userId = await _requireActiveUserId();
      if (userId == null) {
        return const Result<ActivitySession>.failure(
          UnauthorizedFailure(
            message: 'Session expirée. Veuillez vous reconnecter.',
          ),
        );
      }

      final all = await _activityStorage.readActivities(userId);
      for (final session in all) {
        if (session.id == id) {
          return Result<ActivitySession>.success(session);
        }
      }
      return const Result<ActivitySession>.failure(
        NotFoundFailure(message: 'Séance introuvable.'),
      );
    } catch (error, stackTrace) {
      return Result<ActivitySession>.failure(
        CacheFailure(
          message: 'Impossible de charger cette séance.',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Result<ActivitySession>> createActivity(ActivitySession session) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    try {
      final userId = await _requireActiveUserId();
      if (userId == null) {
        return const Result<ActivitySession>.failure(
          UnauthorizedFailure(
            message: 'Session expirée. Veuillez vous reconnecter.',
          ),
        );
      }

      final profile = await _userStorage.readActiveProfile();
      final existing = await _activityStorage.readActivities(userId);
      final generatedId = session.id.isNotEmpty
          ? session.id
          : 'act_${DateTime.now().microsecondsSinceEpoch}';

      final prepared = session.copyWith(
        id: generatedId,
        userId: userId,
      );

      final sportDef = _sportRegistry.resolveOrFallback(prepared.sportId);
      final breakdown = _xpEngine.calculateSessionXp(
        XpEvaluationContext(
          session: prepared,
          sportDefinition: sportDef,
          existingSessions: existing,
          userProfile: profile,
        ),
      );

      final saved = prepared.copyWith(
        xpEarned: breakdown.totalXp,
        xpBreakdown: breakdown,
      );

      final updatedList = <ActivitySession>[saved, ...existing];
      await _activityStorage.saveActivities(userId, updatedList);
      return Result<ActivitySession>.success(saved);
    } catch (error, stackTrace) {
      return Result<ActivitySession>.failure(
        CacheFailure(
          message: 'Impossible d’enregistrer cette séance.',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Result<ActivitySession>> updateActivity(ActivitySession session) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    try {
      final userId = await _requireActiveUserId();
      if (userId == null) {
        return const Result<ActivitySession>.failure(
          UnauthorizedFailure(
            message: 'Session expirée. Veuillez vous reconnecter.',
          ),
        );
      }

      final existing = await _activityStorage.readActivities(userId);
      final index = existing.indexWhere((item) => item.id == session.id);
      if (index == -1) {
        return const Result<ActivitySession>.failure(
          NotFoundFailure(message: 'Séance à modifier introuvable.'),
        );
      }

      final profile = await _userStorage.readActiveProfile();
      final sportDef = _sportRegistry.resolveOrFallback(session.sportId);
      final breakdown = _xpEngine.calculateSessionXp(
        XpEvaluationContext(
          session: session.copyWith(userId: userId),
          sportDefinition: sportDef,
          existingSessions: existing,
          userProfile: profile,
        ),
      );

      final updatedSession = session.copyWith(
        userId: userId,
        xpEarned: breakdown.totalXp,
        xpBreakdown: breakdown,
      );

      final updatedList = List<ActivitySession>.from(existing);
      updatedList[index] = updatedSession;
      await _activityStorage.saveActivities(userId, updatedList);
      return Result<ActivitySession>.success(updatedSession);
    } catch (error, stackTrace) {
      return Result<ActivitySession>.failure(
        CacheFailure(
          message: 'Impossible de mettre à jour cette séance.',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteActivity(String id) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    try {
      final userId = await _requireActiveUserId();
      if (userId == null) {
        return const Result<void>.failure(
          UnauthorizedFailure(
            message: 'Session expirée. Veuillez vous reconnecter.',
          ),
        );
      }

      final existing = await _activityStorage.readActivities(userId);
      final updatedList =
          existing.where((item) => item.id != id).toList(growable: false);
      if (updatedList.length == existing.length) {
        return const Result<void>.failure(
          NotFoundFailure(message: 'Séance introuvable.'),
        );
      }

      await _activityStorage.saveActivities(userId, updatedList);
      return const Result<void>.success(null);
    } catch (error, stackTrace) {
      return Result<void>.failure(
        CacheFailure(
          message: 'Impossible de supprimer cette séance.',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  Future<String?> _requireActiveUserId() async {
    final activeId = await _userStorage.readActiveUserId();
    if (activeId != null && activeId.isNotEmpty) {
      return activeId;
    }
    final profile = await _userStorage.readActiveProfile();
    return profile?.id;
  }
}

import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/consistency_status.dart';
import 'package:sport_xp/core/models/paginated_response.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/models/xp_progression.dart';
import 'package:sport_xp/core/services/progression_service.dart';
import 'package:sport_xp/core/storage/activity_storage.dart';
import 'package:sport_xp/core/storage/user_storage.dart';
import 'package:sport_xp/core/xp/xp_engine.dart';

/// Implémentation locale de [ProgressionService] calculée à la volée
/// via [XpEngine] à partir des séances persistées.
class LocalProgressionService implements ProgressionService {
  LocalProgressionService(
    this._activityStorage,
    this._userStorage,
    this._xpEngine,
  );

  final ActivityStorage _activityStorage;
  final UserStorage _userStorage;
  final XpEngine _xpEngine;

  @override
  Future<Result<UserProgression>> fetchProgressionSummary() async {
    try {
      final userId = await _requireActiveUserId();
      if (userId == null) {
        return const Result<UserProgression>.failure(
          UnauthorizedFailure(
            message: 'Session expirée. Veuillez vous reconnecter.',
          ),
        );
      }

      final sessions = await _activityStorage.readActivities(userId);
      return Result<UserProgression>.success(
        _xpEngine.buildUserProgression(sessions: sessions),
      );
    } catch (error, stackTrace) {
      return Result<UserProgression>.failure(
        CacheFailure(
          message: 'Impossible de calculer votre progression XP.',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Result<PaginatedResponse<XpTransaction>>> fetchXpHistory({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final userId = await _requireActiveUserId();
      if (userId == null) {
        return const Result<PaginatedResponse<XpTransaction>>.failure(
          UnauthorizedFailure(
            message: 'Session expirée. Veuillez vous reconnecter.',
          ),
        );
      }

      final sessions = await _activityStorage.readActivities(userId);
      final transactions = _xpEngine.buildTransactions(sessions);

      final startIndex = (page - 1) * pageSize;
      final paged = startIndex >= transactions.length
          ? const <XpTransaction>[]
          : transactions
              .skip(startIndex)
              .take(pageSize)
              .toList(growable: false);

      return Result<PaginatedResponse<XpTransaction>>.success(
        PaginatedResponse<XpTransaction>(
          items: paged,
          page: page,
          pageSize: pageSize,
          totalCount: transactions.length,
          hasMore: startIndex + paged.length < transactions.length,
        ),
      );
    } catch (error, stackTrace) {
      return Result<PaginatedResponse<XpTransaction>>.failure(
        CacheFailure(
          message: 'Impossible de charger l’historique XP.',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Result<ConsistencyStatus>> fetchConsistencyStatus() async {
    try {
      final userId = await _requireActiveUserId();
      if (userId == null) {
        return const Result<ConsistencyStatus>.failure(
          UnauthorizedFailure(
            message: 'Session expirée. Veuillez vous reconnecter.',
          ),
        );
      }

      final sessions = await _activityStorage.readActivities(userId);
      final profile = await _userStorage.readActiveProfile();
      return Result<ConsistencyStatus>.success(
        _xpEngine.evaluateConsistency(
          sessions: sessions,
          preferences: profile?.preferences ?? const UserPreferences(),
        ),
      );
    } catch (error, stackTrace) {
      return Result<ConsistencyStatus>.failure(
        CacheFailure(
          message: 'Impossible de calculer votre régularité.',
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

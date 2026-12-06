import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/paginated_response.dart';
import 'package:sport_xp/core/services/activity_service.dart';

/// Contrat du repository des séances sportives.
abstract interface class ActivityRepository {
  Future<Result<PaginatedResponse<ActivitySession>>> getActivities({
    int page = 1,
    int pageSize = 20,
    String? sportId,
  });

  Future<Result<ActivitySession>> getActivityById(String id);

  Future<Result<ActivitySession>> logActivity(ActivitySession session);

  Future<Result<ActivitySession>> updateActivity(ActivitySession session);

  Future<Result<void>> deleteActivity(String id);
}

/// Implémentation de [ActivityRepository].
class ActivityRepositoryImpl implements ActivityRepository {
  ActivityRepositoryImpl(this._activityService);

  final ActivityService _activityService;

  @override
  Future<Result<PaginatedResponse<ActivitySession>>> getActivities({
    int page = 1,
    int pageSize = 20,
    String? sportId,
  }) {
    return _activityService.fetchActivities(
      page: page,
      pageSize: pageSize,
      sportId: sportId,
    );
  }

  @override
  Future<Result<ActivitySession>> getActivityById(String id) {
    return _activityService.fetchActivityById(id);
  }

  @override
  Future<Result<ActivitySession>> logActivity(ActivitySession session) {
    return _activityService.createActivity(session);
  }

  @override
  Future<Result<ActivitySession>> updateActivity(ActivitySession session) {
    return _activityService.updateActivity(session);
  }

  @override
  Future<Result<void>> deleteActivity(String id) {
    return _activityService.deleteActivity(id);
  }
}

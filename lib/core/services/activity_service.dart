import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/paginated_response.dart';
import 'package:sport_xp/core/network/api_client.dart';
import 'package:sport_xp/core/network/api_endpoints.dart';
import 'package:sport_xp/core/network/json_helpers.dart';

/// Contrat du service distant ou local pour les séances sportives multi-sport.
abstract interface class ActivityService {
  Future<Result<PaginatedResponse<ActivitySession>>> fetchActivities({
    int page = 1,
    int pageSize = 20,
    String? sportId,
  });

  Future<Result<ActivitySession>> fetchActivityById(String id);

  Future<Result<ActivitySession>> createActivity(ActivitySession session);

  Future<Result<ActivitySession>> updateActivity(ActivitySession session);

  Future<Result<void>> deleteActivity(String id);
}

/// Implémentation REST de [ActivityService].
class RemoteActivityService implements ActivityService {
  RemoteActivityService(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<PaginatedResponse<ActivitySession>>> fetchActivities({
    int page = 1,
    int pageSize = 20,
    String? sportId,
  }) {
    return _apiClient.get<PaginatedResponse<ActivitySession>>(
      ApiEndpoints.activities,
      queryParameters: <String, dynamic>{
        'page': page,
        'pageSize': pageSize,
        'sportId': ?sportId,
      },
      decoder: (data) => PaginatedResponse<ActivitySession>.fromJson(
        JsonHelpers.asMap(data),
        ActivitySession.fromJson,
      ),
    );
  }

  @override
  Future<Result<ActivitySession>> fetchActivityById(String id) {
    return _apiClient.get<ActivitySession>(
      ApiEndpoints.activityById(id),
      decoder: (data) => ActivitySession.fromJson(JsonHelpers.asMap(data)),
    );
  }

  @override
  Future<Result<ActivitySession>> createActivity(ActivitySession session) {
    return _apiClient.post<ActivitySession>(
      ApiEndpoints.activities,
      data: session.toJson(),
      decoder: (data) => ActivitySession.fromJson(JsonHelpers.asMap(data)),
    );
  }

  @override
  Future<Result<ActivitySession>> updateActivity(ActivitySession session) {
    return _apiClient.put<ActivitySession>(
      ApiEndpoints.activityById(session.id),
      data: session.toJson(),
      decoder: (data) => ActivitySession.fromJson(JsonHelpers.asMap(data)),
    );
  }

  @override
  Future<Result<void>> deleteActivity(String id) {
    return _apiClient.delete<void>(
      ApiEndpoints.activityById(id),
      decoder: (_) {},
    );
  }
}

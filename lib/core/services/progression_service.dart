import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/consistency_status.dart';
import 'package:sport_xp/core/models/paginated_response.dart';
import 'package:sport_xp/core/models/xp_progression.dart';
import 'package:sport_xp/core/network/api_client.dart';
import 'package:sport_xp/core/network/api_endpoints.dart';
import 'package:sport_xp/core/network/json_helpers.dart';

/// Contrat du service distant dédié à la progression XP et à la régularité.
abstract interface class ProgressionService {
  Future<Result<UserProgression>> fetchProgressionSummary();

  Future<Result<PaginatedResponse<XpTransaction>>> fetchXpHistory({
    int page = 1,
    int pageSize = 20,
  });

  Future<Result<ConsistencyStatus>> fetchConsistencyStatus();
}

/// Implémentation REST de [ProgressionService].
class RemoteProgressionService implements ProgressionService {
  RemoteProgressionService(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<UserProgression>> fetchProgressionSummary() {
    return _apiClient.get<UserProgression>(
      ApiEndpoints.progressionSummary,
      decoder: (data) => UserProgression.fromJson(JsonHelpers.asMap(data)),
    );
  }

  @override
  Future<Result<PaginatedResponse<XpTransaction>>> fetchXpHistory({
    int page = 1,
    int pageSize = 20,
  }) {
    return _apiClient.get<PaginatedResponse<XpTransaction>>(
      ApiEndpoints.xpTransactions,
      queryParameters: <String, dynamic>{
        'page': page,
        'pageSize': pageSize,
      },
      decoder: (data) => PaginatedResponse<XpTransaction>.fromJson(
        JsonHelpers.asMap(data),
        XpTransaction.fromJson,
      ),
    );
  }

  @override
  Future<Result<ConsistencyStatus>> fetchConsistencyStatus() {
    return _apiClient.get<ConsistencyStatus>(
      ApiEndpoints.consistencyStatus,
      decoder: (data) => ConsistencyStatus.fromJson(JsonHelpers.asMap(data)),
    );
  }
}

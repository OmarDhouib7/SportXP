import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/consistency_status.dart';
import 'package:sport_xp/core/models/paginated_response.dart';
import 'package:sport_xp/core/models/xp_progression.dart';
import 'package:sport_xp/core/services/progression_service.dart';

/// Contrat du repository de progression XP et de régularité.
abstract interface class ProgressionRepository {
  Future<Result<UserProgression>> getProgressionSummary();

  Future<Result<PaginatedResponse<XpTransaction>>> getXpHistory({
    int page = 1,
    int pageSize = 20,
  });

  Future<Result<ConsistencyStatus>> getConsistencyStatus();
}

/// Implémentation de [ProgressionRepository].
class ProgressionRepositoryImpl implements ProgressionRepository {
  ProgressionRepositoryImpl(this._progressionService);

  final ProgressionService _progressionService;

  @override
  Future<Result<UserProgression>> getProgressionSummary() {
    return _progressionService.fetchProgressionSummary();
  }

  @override
  Future<Result<PaginatedResponse<XpTransaction>>> getXpHistory({
    int page = 1,
    int pageSize = 20,
  }) {
    return _progressionService.fetchXpHistory(
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<Result<ConsistencyStatus>> getConsistencyStatus() {
    return _progressionService.fetchConsistencyStatus();
  }
}

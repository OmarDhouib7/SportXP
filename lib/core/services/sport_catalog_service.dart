import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/network/api_client.dart';
import 'package:sport_xp/core/network/api_endpoints.dart';
import 'package:sport_xp/core/network/json_helpers.dart';
import 'package:sport_xp/core/sports/sport_definition.dart';

/// Contrat du service distant fournissant le catalogue dynamique des sports.
///
/// Permet au backend d'ajouter ou d'ajuster des disciplines sans mise à jour
/// structurelle du client mobile.
abstract interface class SportCatalogService {
  Future<Result<List<SportDefinition>>> fetchRemoteSports();
}

/// Implémentation REST de [SportCatalogService].
class RemoteSportCatalogService implements SportCatalogService {
  RemoteSportCatalogService(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<List<SportDefinition>>> fetchRemoteSports() {
    return _apiClient.get<List<SportDefinition>>(
      ApiEndpoints.sportsCatalog,
      requiresAuth: false,
      decoder: (data) => JsonHelpers.asMapList(data)
          .map(SportDefinition.fromJson)
          .toList(growable: false),
    );
  }
}

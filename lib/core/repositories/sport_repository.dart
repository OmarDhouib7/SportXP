import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/services/sport_catalog_service.dart';
import 'package:sport_xp/core/sports/sport_definition.dart';
import 'package:sport_xp/core/sports/sport_registry.dart';

/// Contrat du repository exposant le catalogue multi-sport.
abstract interface class SportRepository {
  List<SportDefinition> getRegisteredSports();
  SportDefinition resolveSport(String sportId);
  Future<Result<List<SportDefinition>>> syncRemoteSports();
}

/// Implémentation de [SportRepository] combinant le registre local [SportRegistry]
/// et la synchronisation distante optionnelle via [SportCatalogService].
class SportRepositoryImpl implements SportRepository {
  SportRepositoryImpl(
    this._registry,
    this._catalogService,
  );

  final SportRegistry _registry;
  final SportCatalogService _catalogService;

  @override
  List<SportDefinition> getRegisteredSports() => _registry.activeSports;

  @override
  SportDefinition resolveSport(String sportId) =>
      _registry.resolveOrFallback(sportId);

  @override
  Future<Result<List<SportDefinition>>> syncRemoteSports() async {
    final result = await _catalogService.fetchRemoteSports();
    return result.map((remoteSports) {
      _registry.registerAll(remoteSports);
      return _registry.activeSports;
    });
  }
}

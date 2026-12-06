import 'package:flutter/material.dart';
import 'package:sport_xp/core/sports/built_in_sports.dart';
import 'package:sport_xp/core/sports/sport_definition.dart';
import 'package:sport_xp/core/theme/app_colors.dart';

/// Registre central des disciplines sportives supportées par SportXP.
///
/// Conçu selon un pattern plugin/registre :
/// - Les sports intégrés sont chargés au démarrage.
/// - De nouveaux sports peuvent être ajoutés via [register] ou synchronisés
///   depuis le backend via [registerAll] sans impacter les écrans existants.
class SportRegistry {
  SportRegistry({List<SportDefinition>? initialSports}) {
    registerAll(initialSports ?? BuiltInSports.all);
  }

  final Map<String, SportDefinition> _sports = <String, SportDefinition>{};

  /// Liste immuable des sports actifs triés par nom.
  List<SportDefinition> get activeSports {
    final active = _sports.values.where((sport) => sport.isActive).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return List<SportDefinition>.unmodifiable(active);
  }

  /// Liste complète des sports enregistrés (actifs et inactifs).
  List<SportDefinition> get allSports =>
      List<SportDefinition>.unmodifiable(_sports.values);

  /// Enregistre ou met à jour une définition de sport.
  void register(SportDefinition definition) {
    if (definition.id.trim().isEmpty) {
      throw ArgumentError.value(
        definition.id,
        'definition.id',
        'L’identifiant du sport ne peut pas être vide.',
      );
    }
    _sports[definition.id] = definition;
  }

  /// Enregistre un lot de sports (ex: catalogue reçu depuis le backend).
  void registerAll(Iterable<SportDefinition> definitions) {
    for (final definition in definitions) {
      register(definition);
    }
  }

  /// Recherche un sport par son identifiant. Retourne `null` si inconnu.
  SportDefinition? findById(String sportId) => _sports[sportId];

  /// Retourne le sport demandé ou un descripteur générique de repli
  /// afin de ne jamais casser l'UI si un identifiant distant est nouveau.
  SportDefinition resolveOrFallback(String sportId) {
    return _sports[sportId] ??
        SportDefinition(
          id: sportId,
          name: sportId,
          category: SportCategory.outdoor,
          icon: Icons.sports_rounded,
          accentColor: AppColors.primary,
          metrics: const <SportMetricDefinition>[],
          xpConfig: const SportXpConfig(
            baseXpPerMinute: 2.0,
            dailyHealthyCapXp: 180,
          ),
        );
  }

  /// Filtre les sports par catégorie.
  List<SportDefinition> byCategory(SportCategory category) {
    return activeSports
        .where((sport) => sport.category == category)
        .toList(growable: false);
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Grandes familles sportives permettant de regrouper les disciplines dans l'UI.
enum SportCategory {
  endurance,
  strength,
  mobility,
  racket,
  team,
  outdoor,
  aquatic,
}

/// Unités supportées pour les métriques d'une discipline sportive.
enum SportMetricUnit {
  kilometers,
  meters,
  minutes,
  kilograms,
  repetitions,
  sets,
  points,
  calories,
  bpm,
}

/// Description déclarative d'une métrique mesurable pour un sport donné.
///
/// Exemple : `distance_km` en kilomètres pour la course à pied ou le cyclisme,
/// ou `sets` / `repetitions` pour la musculation.
class SportMetricDefinition extends Equatable {
  const SportMetricDefinition({
    required this.id,
    required this.label,
    required this.unit,
    this.isPrimary = false,
    this.allowsDecimal = true,
    this.minValue = 0,
    this.maxValue,
  });

  factory SportMetricDefinition.fromJson(Map<String, dynamic> json) {
    final rawUnit = json['unit'] as String? ?? 'points';
    return SportMetricDefinition(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      unit: SportMetricUnit.values.firstWhere(
        (u) => u.name == rawUnit,
        orElse: () => SportMetricUnit.points,
      ),
      isPrimary: json['isPrimary'] as bool? ?? false,
      allowsDecimal: json['allowsDecimal'] as bool? ?? true,
      minValue: (json['minValue'] as num?)?.toDouble() ?? 0,
      maxValue: (json['maxValue'] as num?)?.toDouble(),
    );
  }

  final String id;
  final String label;
  final SportMetricUnit unit;
  final bool isPrimary;
  final bool allowsDecimal;
  final double minValue;
  final double? maxValue;

  /// Symbole court affiché dans les champs et cartes.
  String get unitSymbol => switch (unit) {
        SportMetricUnit.kilometers => 'km',
        SportMetricUnit.meters => 'm',
        SportMetricUnit.minutes => 'min',
        SportMetricUnit.kilograms => 'kg',
        SportMetricUnit.repetitions => 'reps',
        SportMetricUnit.sets => 'séries',
        SportMetricUnit.points => 'pts',
        SportMetricUnit.calories => 'kcal',
        SportMetricUnit.bpm => 'bpm',
      };

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'label': label,
      'unit': unit.name,
      'isPrimary': isPrimary,
      'allowsDecimal': allowsDecimal,
      'minValue': minValue,
      'maxValue': maxValue,
    };
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        label,
        unit,
        isPrimary,
        allowsDecimal,
        minValue,
        maxValue,
      ];
}

/// Contrat de configuration XP propre à chaque discipline.
///
/// Permet d'équilibrer les gains XP entre sports sans sur-valoriser
/// le volume excessif (plafond journalier sain).
class SportXpConfig extends Equatable {
  const SportXpConfig({
    required this.baseXpPerMinute,
    required this.dailyHealthyCapXp,
    this.consistencyMultiplier = 1.15,
    this.isRecoveryFriendly = false,
  });

  factory SportXpConfig.fromJson(Map<String, dynamic> json) {
    return SportXpConfig(
      baseXpPerMinute: (json['baseXpPerMinute'] as num?)?.toDouble() ?? 2.0,
      dailyHealthyCapXp:
          (json['dailyHealthyCapXp'] as num?)?.toInt() ?? 180,
      consistencyMultiplier:
          (json['consistencyMultiplier'] as num?)?.toDouble() ?? 1.15,
      isRecoveryFriendly: json['isRecoveryFriendly'] as bool? ?? false,
    );
  }

  final double baseXpPerMinute;
  final int dailyHealthyCapXp;
  final double consistencyMultiplier;

  /// Indique si le sport contribue naturellement à la récupération active (ex: Yoga).
  final bool isRecoveryFriendly;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'baseXpPerMinute': baseXpPerMinute,
      'dailyHealthyCapXp': dailyHealthyCapXp,
      'consistencyMultiplier': consistencyMultiplier,
      'isRecoveryFriendly': isRecoveryFriendly,
    };
  }

  @override
  List<Object?> get props => <Object?>[
        baseXpPerMinute,
        dailyHealthyCapXp,
        consistencyMultiplier,
        isRecoveryFriendly,
      ];
}

/// Descripteur complet et auto-porteur d'un sport dans SportXP.
///
/// Pour ajouter un nouveau sport, il suffit de déclarer un [SportDefinition]
/// (localement ou depuis le backend) et de l'enregistrer dans `SportRegistry`
/// sans modifier l'architecture UI ou les modèles de séance.
class SportDefinition extends Equatable {
  const SportDefinition({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.accentColor,
    required this.metrics,
    required this.xpConfig,
    this.sessionTypeOptions = const <String>[],
    this.supportsStructuredExercises = false,
    this.allowsCustomSportName = false,
    this.isActive = true,
  });

  factory SportDefinition.fromJson(Map<String, dynamic> json) {
    final rawCategory = json['category'] as String? ?? 'endurance';
    final rawMetrics = json['metrics'] as List<dynamic>? ?? const [];
    final rawSessionTypes =
        json['sessionTypeOptions'] as List<dynamic>? ?? const [];

    return SportDefinition(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: SportCategory.values.firstWhere(
        (c) => c.name == rawCategory,
        orElse: () => SportCategory.endurance,
      ),
      icon: _iconFromKey(json['iconKey'] as String?),
      accentColor: Color((json['accentColorValue'] as num?)?.toInt() ?? 0xFF2563EB),
      metrics: rawMetrics
          .whereType<Map<String, dynamic>>()
          .map(SportMetricDefinition.fromJson)
          .toList(),
      xpConfig: json['xpConfig'] is Map<String, dynamic>
          ? SportXpConfig.fromJson(json['xpConfig'] as Map<String, dynamic>)
          : const SportXpConfig(baseXpPerMinute: 2.0, dailyHealthyCapXp: 180),
      sessionTypeOptions:
          rawSessionTypes.map((e) => e.toString()).toList(growable: false),
      supportsStructuredExercises:
          json['supportsStructuredExercises'] as bool? ?? false,
      allowsCustomSportName: json['allowsCustomSportName'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  final String id;
  final String name;
  final SportCategory category;
  final IconData icon;
  final Color accentColor;
  final List<SportMetricDefinition> metrics;
  final SportXpConfig xpConfig;

  /// Types de séance prédéfinis (ex: Vinyasa, Hatha, Mobilité pour le Yoga).
  final List<String> sessionTypeOptions;

  /// Active la saisie structurée par exercices (nom, séries, répétitions, charge).
  final bool supportsStructuredExercises;

  /// Autorise la saisie d'un nom de sport personnalisé (ex: activités "Autres").
  final bool allowsCustomSportName;

  final bool isActive;

  /// Retourne la métrique principale du sport, ou la première disponible.
  SportMetricDefinition? get primaryMetric {
    for (final metric in metrics) {
      if (metric.isPrimary) {
        return metric;
      }
    }
    return metrics.isNotEmpty ? metrics.first : null;
  }

  static IconData _iconFromKey(String? key) {
    return switch (key) {
      'directions_run' => Icons.directions_run_rounded,
      'directions_bike' => Icons.directions_bike_rounded,
      'fitness_center' => Icons.fitness_center_rounded,
      'pool' => Icons.pool_rounded,
      'self_improvement' => Icons.self_improvement_rounded,
      'sports_tennis' => Icons.sports_tennis_rounded,
      'hiking' => Icons.hiking_rounded,
      _ => Icons.sports_rounded,
    };
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        category,
        accentColor,
        metrics,
        xpConfig,
        sessionTypeOptions,
        supportsStructuredExercises,
        allowsCustomSportName,
        isActive,
      ];
}

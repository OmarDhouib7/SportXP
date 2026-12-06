import 'package:flutter/material.dart';
import 'package:sport_xp/core/sports/sport_definition.dart';
import 'package:sport_xp/core/theme/app_colors.dart';

/// Catalogue initial de sports intégrés servant de socle hors-ligne
/// et de référence pour l'enregistrement dynamique dans [SportRegistry].
abstract final class BuiltInSports {
  static const SportDefinition running = SportDefinition(
    id: 'running',
    name: 'Course à pied',
    category: SportCategory.endurance,
    icon: Icons.directions_run_rounded,
    accentColor: AppColors.sportRunning,
    metrics: <SportMetricDefinition>[
      SportMetricDefinition(
        id: 'distance_km',
        label: 'Distance',
        unit: SportMetricUnit.kilometers,
        isPrimary: true,
      ),
    ],
    xpConfig: SportXpConfig(
      baseXpPerMinute: 2.1,
      dailyHealthyCapXp: 200,
    ),
  );

  static const SportDefinition cycling = SportDefinition(
    id: 'cycling',
    name: 'Vélo',
    category: SportCategory.endurance,
    icon: Icons.directions_bike_rounded,
    accentColor: AppColors.sportCycling,
    metrics: <SportMetricDefinition>[
      SportMetricDefinition(
        id: 'distance_km',
        label: 'Distance',
        unit: SportMetricUnit.kilometers,
        isPrimary: true,
      ),
    ],
    xpConfig: SportXpConfig(
      baseXpPerMinute: 1.85,
      dailyHealthyCapXp: 200,
    ),
  );

  static const SportDefinition strength = SportDefinition(
    id: 'strength',
    name: 'Musculation',
    category: SportCategory.strength,
    icon: Icons.fitness_center_rounded,
    accentColor: AppColors.sportStrength,
    supportsStructuredExercises: true,
    metrics: <SportMetricDefinition>[
      SportMetricDefinition(
        id: 'sets',
        label: 'Séries totales',
        unit: SportMetricUnit.sets,
        isPrimary: true,
        allowsDecimal: false,
      ),
      SportMetricDefinition(
        id: 'repetitions',
        label: 'Répétitions totales',
        unit: SportMetricUnit.repetitions,
        allowsDecimal: false,
      ),
      SportMetricDefinition(
        id: 'volume_kg',
        label: 'Volume total',
        unit: SportMetricUnit.kilograms,
      ),
    ],
    xpConfig: SportXpConfig(
      baseXpPerMinute: 2.0,
      dailyHealthyCapXp: 190,
    ),
  );

  static const SportDefinition swimming = SportDefinition(
    id: 'swimming',
    name: 'Natation',
    category: SportCategory.aquatic,
    icon: Icons.pool_rounded,
    accentColor: AppColors.sportSwimming,
    metrics: <SportMetricDefinition>[
      SportMetricDefinition(
        id: 'distance_m',
        label: 'Distance',
        unit: SportMetricUnit.meters,
        isPrimary: true,
        allowsDecimal: false,
      ),
    ],
    xpConfig: SportXpConfig(
      baseXpPerMinute: 2.2,
      dailyHealthyCapXp: 190,
    ),
  );

  static const SportDefinition mobility = SportDefinition(
    id: 'mobility',
    name: 'Yoga & Mobilité',
    category: SportCategory.mobility,
    icon: Icons.self_improvement_rounded,
    accentColor: AppColors.sportMobility,
    sessionTypeOptions: <String>[
      'Mobilité articulaire',
      'Stretching',
      'Récupération active',
      'Repos actif',
      'Vinyasa',
      'Hatha',
      'Yin & Étirements',
    ],
    metrics: <SportMetricDefinition>[],
    xpConfig: SportXpConfig(
      baseXpPerMinute: 1.8,
      dailyHealthyCapXp: 160,
      consistencyMultiplier: 1.25,
      isRecoveryFriendly: true,
    ),
  );

  static const SportDefinition other = SportDefinition(
    id: 'other',
    name: 'Autre activité',
    category: SportCategory.outdoor,
    icon: Icons.sports_rounded,
    accentColor: AppColors.streakAmber,
    allowsCustomSportName: true,
    metrics: <SportMetricDefinition>[
      SportMetricDefinition(
        id: 'distance_km',
        label: 'Distance (optionnelle)',
        unit: SportMetricUnit.kilometers,
      ),
    ],
    xpConfig: SportXpConfig(
      baseXpPerMinute: 1.9,
      dailyHealthyCapXp: 180,
    ),
  );

  static const List<SportDefinition> all = <SportDefinition>[
    running,
    cycling,
    strength,
    swimming,
    mobility,
    other,
  ];
}

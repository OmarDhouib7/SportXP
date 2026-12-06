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
      SportMetricDefinition(
        id: 'elevation_m',
        label: 'Dénivelé',
        unit: SportMetricUnit.meters,
      ),
    ],
    xpConfig: SportXpConfig(
      baseXpPerMinute: 2.2,
      dailyHealthyCapXp: 200,
    ),
  );

  static const SportDefinition cycling = SportDefinition(
    id: 'cycling',
    name: 'Cyclisme',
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
      SportMetricDefinition(
        id: 'elevation_m',
        label: 'Dénivelé',
        unit: SportMetricUnit.meters,
      ),
    ],
    xpConfig: SportXpConfig(
      baseXpPerMinute: 1.8,
      dailyHealthyCapXp: 200,
    ),
  );

  static const SportDefinition strength = SportDefinition(
    id: 'strength',
    name: 'Musculation',
    category: SportCategory.strength,
    icon: Icons.fitness_center_rounded,
    accentColor: AppColors.sportStrength,
    metrics: <SportMetricDefinition>[
      SportMetricDefinition(
        id: 'volume_kg',
        label: 'Volume total',
        unit: SportMetricUnit.kilograms,
        isPrimary: true,
      ),
      SportMetricDefinition(
        id: 'sets',
        label: 'Séries',
        unit: SportMetricUnit.sets,
      ),
    ],
    xpConfig: SportXpConfig(
      baseXpPerMinute: 2.0,
      dailyHealthyCapXp: 180,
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
      ),
    ],
    xpConfig: SportXpConfig(
      baseXpPerMinute: 2.3,
      dailyHealthyCapXp: 190,
    ),
  );

  static const SportDefinition mobility = SportDefinition(
    id: 'mobility',
    name: 'Mobilité & Yoga',
    category: SportCategory.mobility,
    icon: Icons.self_improvement_rounded,
    accentColor: AppColors.sportMobility,
    metrics: <SportMetricDefinition>[
      SportMetricDefinition(
        id: 'focus_minutes',
        label: 'Durée active',
        unit: SportMetricUnit.minutes,
        isPrimary: true,
      ),
    ],
    xpConfig: SportXpConfig(
      baseXpPerMinute: 1.7,
      dailyHealthyCapXp: 140,
      consistencyMultiplier: 1.25,
    ),
  );

  static const SportDefinition other = SportDefinition(
    id: 'other',
    name: 'Autres sports',
    category: SportCategory.outdoor,
    icon: Icons.sports_rounded,
    accentColor: AppColors.streakAmber,
    metrics: <SportMetricDefinition>[
      SportMetricDefinition(
        id: 'duration_minutes',
        label: 'Durée active',
        unit: SportMetricUnit.minutes,
        isPrimary: true,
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

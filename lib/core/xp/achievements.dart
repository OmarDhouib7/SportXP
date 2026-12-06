import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/sports/sport_registry.dart';
import 'package:sport_xp/core/xp/xp_engine.dart';

/// Catégories de récompenses SportXP alignées sur une gamification bienveillante.
enum AchievementCategory {
  milestone,
  consistency,
  goal,
  diversity,
  recovery,
}

/// Définition statique d'un badge déblocable dans SportXP.
class AchievementDefinition extends Equatable {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    required this.targetCount,
  });

  final String id;
  final String title;
  final String description;
  final AchievementCategory category;
  final IconData icon;
  final int targetCount;

  @override
  List<Object?> get props => <Object?>[
        id,
        title,
        description,
        category,
        targetCount,
      ];
}

/// État courant d'un badge pour un utilisateur donné (débloqué ou en cours).
class AchievementProgress extends Equatable {
  const AchievementProgress({
    required this.definition,
    required this.isUnlocked,
    required this.currentCount,
    this.unlockedAt,
  });

  final AchievementDefinition definition;
  final bool isUnlocked;
  final int currentCount;
  final DateTime? unlockedAt;

  double get progressRatio {
    if (definition.targetCount <= 0) {
      return isUnlocked ? 1.0 : 0.0;
    }
    return (currentCount / definition.targetCount).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => <Object?>[
        definition,
        isUnlocked,
        currentCount,
        unlockedAt,
      ];
}

/// Évaluateur pur Dart des badges SportXP à partir de l'historique d'activités.
///
/// Détermine automatiquement les badges débloqués et leur date d'obtention
/// sans dupliquer les règles de calcul XP.
class AchievementEngine {
  const AchievementEngine({
    this.xpEngine = const XpEngine(),
  });

  final XpEngine xpEngine;

  static const String firstWorkoutId = 'first_workout';
  static const String fiveActiveDaysId = 'five_active_days';
  static const String tenSessionsId = 'ten_sessions';
  static const String weeklyGoalId = 'weekly_goal';
  static const String sportDiversityId = 'sport_diversity';
  static const String activeRecoveryId = 'active_recovery';

  static List<AchievementDefinition> catalogFor(int weeklySessionTarget) {
    final safeTarget = math.max(1, weeklySessionTarget);
    return <AchievementDefinition>[
      const AchievementDefinition(
        id: firstWorkoutId,
        title: 'Premier entraînement',
        description: 'Enregistrer votre première séance sportive.',
        category: AchievementCategory.milestone,
        icon: Icons.play_circle_outline_rounded,
        targetCount: 1,
      ),
      const AchievementDefinition(
        id: fiveActiveDaysId,
        title: '5 jours actifs',
        description: 'Pratiquer une activité sur 5 jours distincts.',
        category: AchievementCategory.consistency,
        icon: Icons.calendar_month_rounded,
        targetCount: 5,
      ),
      const AchievementDefinition(
        id: tenSessionsId,
        title: '10 séances',
        description: 'Cumuler 10 séances enregistrées dans SportXP.',
        category: AchievementCategory.milestone,
        icon: Icons.emoji_events_outlined,
        targetCount: 10,
      ),
      AchievementDefinition(
        id: weeklyGoalId,
        title: 'Objectif atteint',
        description:
            'Atteindre votre objectif hebdomadaire ($safeTarget séance${safeTarget > 1 ? 's' : ''}).',
        category: AchievementCategory.goal,
        icon: Icons.flag_rounded,
        targetCount: safeTarget,
      ),
      const AchievementDefinition(
        id: sportDiversityId,
        title: 'Diversité sportive',
        description: 'Explorer au moins 3 disciplines sportives différentes.',
        category: AchievementCategory.diversity,
        icon: Icons.auto_awesome_rounded,
        targetCount: 3,
      ),
      const AchievementDefinition(
        id: activeRecoveryId,
        title: 'Récupération active',
        description:
            'Prendre soin de votre corps avec une séance mobilité, stretching ou récupération.',
        category: AchievementCategory.recovery,
        icon: Icons.self_improvement_rounded,
        targetCount: 1,
      ),
    ];
  }

  /// Évalue l'état de tous les badges du catalogue à partir des [sessions].
  List<AchievementProgress> evaluate({
    required List<ActivitySession> sessions,
    required SportRegistry registry,
    UserPreferences preferences = const UserPreferences(),
  }) {
    final weeklyTarget = math.max(1, preferences.weeklySessionTarget);
    final definitions = catalogFor(weeklyTarget);

    final sorted = List<ActivitySession>.from(sessions)
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));

    final distinctDays = <DateTime>{};
    final distinctSports = <String>{};
    final daysPerIsoWeek = <DateTime, Set<DateTime>>{};
    var recoveryCount = 0;
    var bestWeekDaysCount = 0;

    DateTime? firstWorkoutAt;
    DateTime? fiveDaysAt;
    DateTime? tenSessionsAt;
    DateTime? weeklyGoalAt;
    DateTime? diversityAt;
    DateTime? recoveryAt;

    for (var i = 0; i < sorted.length; i++) {
      final session = sorted[i];
      final local = session.startedAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      final weekStart =
          day.subtract(Duration(days: day.weekday - DateTime.monday));

      firstWorkoutAt ??= session.startedAt;

      distinctDays.add(day);
      if (distinctDays.length >= 5) {
        fiveDaysAt ??= session.startedAt;
      }

      if (i + 1 >= 10) {
        tenSessionsAt ??= session.startedAt;
      }

      final weekSet =
          daysPerIsoWeek.putIfAbsent(weekStart, () => <DateTime>{})..add(day);
      if (weekSet.length > bestWeekDaysCount) {
        bestWeekDaysCount = weekSet.length;
      }
      if (weekSet.length >= weeklyTarget) {
        weeklyGoalAt ??= session.startedAt;
      }

      distinctSports.add(session.effectiveSportKey);
      if (distinctSports.length >= 3) {
        diversityAt ??= session.startedAt;
      }

      final sportDef = registry.resolveOrFallback(session.sportId);
      if (xpEngine.isRecoverySession(session, sportDef)) {
        recoveryCount += 1;
        recoveryAt ??= session.startedAt;
      }
    }

    return definitions.map((def) {
      return switch (def.id) {
        firstWorkoutId => AchievementProgress(
            definition: def,
            isUnlocked: sorted.isNotEmpty,
            currentCount: math.min(sorted.length, def.targetCount),
            unlockedAt: firstWorkoutAt,
          ),
        fiveActiveDaysId => AchievementProgress(
            definition: def,
            isUnlocked: distinctDays.length >= 5,
            currentCount: math.min(distinctDays.length, def.targetCount),
            unlockedAt: fiveDaysAt,
          ),
        tenSessionsId => AchievementProgress(
            definition: def,
            isUnlocked: sorted.length >= 10,
            currentCount: math.min(sorted.length, def.targetCount),
            unlockedAt: tenSessionsAt,
          ),
        weeklyGoalId => AchievementProgress(
            definition: def,
            isUnlocked: bestWeekDaysCount >= weeklyTarget,
            currentCount: math.min(bestWeekDaysCount, def.targetCount),
            unlockedAt: weeklyGoalAt,
          ),
        sportDiversityId => AchievementProgress(
            definition: def,
            isUnlocked: distinctSports.length >= 3,
            currentCount: math.min(distinctSports.length, def.targetCount),
            unlockedAt: diversityAt,
          ),
        activeRecoveryId => AchievementProgress(
            definition: def,
            isUnlocked: recoveryCount >= 1,
            currentCount: math.min(recoveryCount, def.targetCount),
            unlockedAt: recoveryAt,
          ),
        _ => AchievementProgress(
            definition: def,
            isUnlocked: false,
            currentCount: 0,
          ),
      };
    }).toList(growable: false);
  }
}

import 'dart:math' as math;

import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/consistency_status.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/models/xp_progression.dart';
import 'package:sport_xp/core/sports/sport_definition.dart';
import 'package:sport_xp/core/sports/sport_registry.dart';
import 'package:sport_xp/core/xp/xp_progress_stats.dart';
import 'package:sport_xp/core/xp/xp_rules_config.dart';

/// Contexte d'évaluation fourni au moteur XP pour calculer les gains d'une séance.
class XpEvaluationContext {
  const XpEvaluationContext({
    required this.session,
    required this.sportDefinition,
    this.existingSessions = const <ActivitySession>[],
    this.userProfile,
  });

  final ActivitySession session;
  final SportDefinition sportDefinition;
  final List<ActivitySession> existingSessions;
  final UserProfile? userProfile;
}

/// Moteur centralisé et pur Dart de calcul des XP, niveaux et statistiques.
///
/// Totalement indépendant de l'interface Flutter : peut être exécuté dans
/// des services locaux, des tests unitaires ou côté serveur/batch.
class XpEngine {
  const XpEngine({
    this.rules = const XpRulesConfig(),
  });

  final XpRulesConfig rules;

  static const List<String> _levelTitles = <String>[
    'Débutant',
    'Régulier',
    'Engagé',
    'Polyvalent',
    'Endurant',
    'Équilibré',
    'Maître SportXP',
  ];

  /// Calcule les points XP et leur explication détaillée pour une séance.
  XpBreakdown calculateSessionXp(XpEvaluationContext context) {
    final session = context.session;
    final sport = context.sportDefinition;
    final minutes = session.duration.inMinutes;

    if (minutes < rules.minValidDurationMinutes) {
      return XpBreakdown(
        participationXp: 0,
        effortDurationXp: 0,
        consistencyBonusXp: 0,
        diversityBonusXp: 0,
        personalProgressBonusXp: 0,
        totalXp: 0,
        reasons: <String>[
          'Séance inférieure au seuil minimal de '
              '${rules.minValidDurationMinutes} min.',
        ],
      );
    }

    // Exclure la séance courante si l'on recalcule lors d'une modification.
    final priorSessions = context.existingSessions
        .where((s) => s.id != session.id)
        .toList(growable: false);

    final reasons = <String>[];

    // 1. Participation
    final participationXp = rules.baseParticipationXp;
    reasons.add('Participation : +$participationXp XP');

    // 2. Effort & durée avec rendements décroissants au-delà du seuil sain
    final effectiveMinutes = _computeEffectiveMinutes(minutes);
    final calibration = context.userProfile?.sportLevel.xpCalibrationFactor ?? 1.0;
    final effortMultiplier = rules.multiplierFor(session.effort);
    final rawEffortDurationXp = effectiveMinutes *
        sport.xpConfig.baseXpPerMinute *
        effortMultiplier *
        calibration;
    final effortDurationXp = rawEffortDurationXp.round().clamp(0, 500);
    reasons.add(
      'Effort (${session.effort.label}) & durée : +$effortDurationXp XP',
    );

    // 3. Régularité sur la fenêtre glissante de 7 jours
    final consistencyBonusXp = _computeConsistencyBonus(
      session: session,
      priorSessions: priorSessions,
      weeklyTarget: context.userProfile?.preferences.weeklySessionTarget ?? 3,
      sportConfig: sport.xpConfig,
    );
    if (consistencyBonusXp > 0) {
      reasons.add('Régularité hebdomadaire : +$consistencyBonusXp XP');
    }

    // 4. Diversité multi-sport sur les 7 derniers jours
    final diversityBonusXp = _computeDiversityBonus(
      session: session,
      priorSessions: priorSessions,
    );
    if (diversityBonusXp > 0) {
      reasons.add('Diversité multi-sport : +$diversityBonusXp XP');
    }

    // 5. Progrès personnel relatif à l'historique de l'utilisateur dans ce sport
    final personalProgressBonusXp = _computePersonalProgressBonus(
      session: session,
      sport: sport,
      priorSessions: priorSessions,
    );
    if (personalProgressBonusXp > 0) {
      reasons.add('Progression personnelle : +$personalProgressBonusXp XP');
    }

    final rawTotal = participationXp +
        effortDurationXp +
        consistencyBonusXp +
        diversityBonusXp +
        personalProgressBonusXp;

    // 6. Plafond journalier sain (anti-surmenage)
    final sessionDay = _dateOnly(session.startedAt);
    final alreadyEarnedToday = priorSessions
        .where((s) => _dateOnly(s.startedAt) == sessionDay)
        .fold<int>(0, (sum, s) => sum + s.xpEarned);

    final dailyCap = math.max(
      rules.defaultDailyHealthyCapXp,
      sport.xpConfig.dailyHealthyCapXp,
    );
    final remainingDailyBudget = math.max(0, dailyCap - alreadyEarnedToday);
    final cappedTotal = math.min(rawTotal, remainingDailyBudget);
    final capApplied = cappedTotal < rawTotal;

    if (capApplied) {
      reasons.add(
        'Plafond journalier sain ($dailyCap XP/jour) appliqué pour '
        'préserver votre récupération.',
      );
    }

    return XpBreakdown(
      participationXp: participationXp,
      effortDurationXp: effortDurationXp,
      consistencyBonusXp: consistencyBonusXp,
      diversityBonusXp: diversityBonusXp,
      personalProgressBonusXp: personalProgressBonusXp,
      totalXp: cappedTotal,
      capApplied: capApplied,
      reasons: List<String>.unmodifiable(reasons),
    );
  }

  /// Construit la vue de progression globale [UserProgression] depuis l'historique.
  UserProgression buildUserProgression({
    required List<ActivitySession> sessions,
  }) {
    var totalXp = 0;
    final xpBySport = <String, int>{};

    for (final session in sessions) {
      totalXp += session.xpEarned;
      xpBySport.update(
        session.sportId,
        (existing) => existing + session.xpEarned,
        ifAbsent: () => session.xpEarned,
      );
    }

    return UserProgression(
      totalXp: totalXp,
      levelInfo: resolveLevel(totalXp),
      xpBySport: Map<String, int>.unmodifiable(xpBySport),
    );
  }

  /// Calcule le niveau et le titre correspondant à un total [totalXp].
  LevelInfo resolveLevel(int totalXp) {
    final safeXp = math.max(0, totalXp);
    var level = 1;
    var currentMin = 0;
    var span = 120;

    while (safeXp >= currentMin + span) {
      currentMin += span;
      level += 1;
      span = 120 + (level - 1) * 40;
    }

    final titleIndex = math.min(level - 1, _levelTitles.length - 1);
    return LevelInfo(
      level: level,
      title: _levelTitles[titleIndex],
      currentLevelMinXp: currentMin,
      nextLevelMinXp: currentMin + span,
    );
  }

  /// Génère l'historique des transactions XP associées aux séances.
  List<XpTransaction> buildTransactions(List<ActivitySession> sessions) {
    final sorted = List<ActivitySession>.from(sessions)
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));

    return sorted.map((session) {
      final breakdown = session.xpBreakdown;
      final summary = breakdown != null && breakdown.reasons.isNotEmpty
          ? breakdown.reasons.first
          : 'Séance sportive complétée';

      return XpTransaction(
        id: 'xp_${session.id}',
        amount: session.xpEarned,
        source: _resolvePrimaryXpSource(breakdown),
        sportId: session.sportId,
        sessionId: session.id,
        description: session.customSportName != null
            ? '${session.customSportName} · $summary'
            : summary,
        createdAt: session.startedAt,
      );
    }).toList(growable: false);
  }

  /// Évalue l'équilibre hebdomadaire entre régularité et récupération.
  ConsistencyStatus evaluateConsistency({
    required List<ActivitySession> sessions,
    UserPreferences preferences = const UserPreferences(),
    DateTime? now,
  }) {
    final reference = _dateOnly(now ?? DateTime.now());
    final weekStart = _startOfIsoWeek(reference);
    final weekEnd = weekStart.add(const Duration(days: 7));

    final currentWeekSessions = sessions.where((s) {
      final day = _dateOnly(s.startedAt);
      return !day.isBefore(weekStart) && day.isBefore(weekEnd);
    }).toList(growable: false);

    final activeDaysSet = currentWeekSessions
        .map((s) => _dateOnly(s.startedAt))
        .toSet();
    final activeDaysThisWeek = activeDaysSet.length;

    final elapsedDaysInWeek = reference.difference(weekStart).inDays + 1;
    final restDaysThisWeek = math.max(0, elapsedDaysInWeek - activeDaysThisWeek);

    final maxHealthyActiveDays =
        math.max(1, 7 - preferences.minimumRestDaysPerWeek);

    final RecoveryBalanceState balanceState;
    if (activeDaysThisWeek > maxHealthyActiveDays) {
      balanceState = RecoveryBalanceState.restRecommended;
    } else if (activeDaysThisWeek >= preferences.weeklySessionTarget) {
      balanceState = RecoveryBalanceState.balanced;
    } else {
      balanceState = RecoveryBalanceState.buildingHabit;
    }

    final healthyStreakWeeks = _countHealthyStreakWeeks(
      sessions: sessions,
      weeklyGoal: preferences.weeklySessionTarget,
      maxHealthyActiveDays: maxHealthyActiveDays,
      currentWeekStart: weekStart,
    );

    return ConsistencyStatus(
      activeDaysThisWeek: activeDaysThisWeek,
      weeklyGoalDays: preferences.weeklySessionTarget,
      restDaysThisWeek: restDaysThisWeek,
      healthyStreakWeeks: healthyStreakWeeks,
      balanceState: balanceState,
    );
  }

  /// Agrège toutes les statistiques personnelles et la série temporelle (7 jours).
  PersonalProgressStats computePersonalStats({
    required List<ActivitySession> sessions,
    required SportRegistry registry,
    DateTime? now,
  }) {
    final reference = _dateOnly(now ?? DateTime.now());
    final weekStart = _startOfIsoWeek(reference);
    final previousWeekStart = weekStart.subtract(const Duration(days: 7));

    var totalXp = 0;
    var totalSeconds = 0;
    var currentWeekXp = 0;
    var previousWeekXp = 0;

    final activeDaysThisWeek = <DateTime>{};
    final distinctSports = <String>{};
    final bySportMap = <String, _MutableSportAggregate>{};

    for (final session in sessions) {
      totalXp += session.xpEarned;
      totalSeconds += session.duration.inSeconds;
      final sessionDay = _dateOnly(session.startedAt);

      if (!sessionDay.isBefore(weekStart) &&
          sessionDay.isBefore(weekStart.add(const Duration(days: 7)))) {
        activeDaysThisWeek.add(sessionDay);
        currentWeekXp += session.xpEarned;
      } else if (!sessionDay.isBefore(previousWeekStart) &&
          sessionDay.isBefore(weekStart)) {
        previousWeekXp += session.xpEarned;
      }

      final sportKey = session.effectiveSportKey;
      distinctSports.add(sportKey);

      final sportDef = registry.resolveOrFallback(session.sportId);
      final displayName = session.customSportName ?? sportDef.name;

      final aggregate = bySportMap.putIfAbsent(
        sportKey,
        () => _MutableSportAggregate(
          sportKey: sportKey,
          sportId: session.sportId,
          displayName: displayName,
        ),
      )
        ..totalXp += session.xpEarned
        ..sessionCount += 1
        ..totalSeconds += session.duration.inSeconds;
      // Keep reference used cleanly.
      assert(aggregate.sessionCount > 0);
    }

    // Timeline des 7 derniers jours (incluant aujourd'hui)
    final timeline = List<DailyXpPoint>.generate(7, (index) {
      final day = reference.subtract(Duration(days: 6 - index));
      var dayXp = 0;
      var dayCount = 0;
      for (final session in sessions) {
        if (_dateOnly(session.startedAt) == day) {
          dayXp += session.xpEarned;
          dayCount += 1;
        }
      }
      return DailyXpPoint(
        date: day,
        xp: dayXp,
        sessionsCount: dayCount,
      );
    });

    final sportSummaries = bySportMap.values
        .map(
          (agg) => SportXpSummary(
            sportKey: agg.sportKey,
            sportId: agg.sportId,
            displayName: agg.displayName,
            totalXp: agg.totalXp,
            sessionCount: agg.sessionCount,
            totalDuration: Duration(seconds: agg.totalSeconds),
            shareRatio: totalXp > 0 ? (agg.totalXp / totalXp).clamp(0.0, 1.0) : 0,
          ),
        )
        .toList()
      ..sort((a, b) => b.totalXp.compareTo(a.totalXp));

    final avgSeconds =
        sessions.isNotEmpty ? (totalSeconds / sessions.length).round() : 0;

    return PersonalProgressStats(
      totalSessions: sessions.length,
      totalDuration: Duration(seconds: totalSeconds),
      totalXp: totalXp,
      activeDaysThisWeek: activeDaysThisWeek.length,
      distinctSportsCount: distinctSports.length,
      averageSessionDuration: Duration(seconds: avgSeconds),
      currentWeekXp: currentWeekXp,
      previousWeekXp: previousWeekXp,
      xpTimeline: List<DailyXpPoint>.unmodifiable(timeline),
      sportSummaries: List<SportXpSummary>.unmodifiable(sportSummaries),
    );
  }

  double _computeEffectiveMinutes(int minutes) {
    final bounded = math.min(minutes, rules.hardCapMinutes);
    if (bounded <= rules.softCapMinutes) {
      return bounded.toDouble();
    }
    final extra = bounded - rules.softCapMinutes;
    return rules.softCapMinutes + extra * rules.overSoftCapFactor;
  }

  int _computeConsistencyBonus({
    required ActivitySession session,
    required List<ActivitySession> priorSessions,
    required int weeklyTarget,
    required SportXpConfig sportConfig,
  }) {
    final sessionDay = _dateOnly(session.startedAt);
    final windowStart = sessionDay.subtract(const Duration(days: 6));

    final recentActiveDays = priorSessions
        .map((s) => _dateOnly(s.startedAt))
        .where((day) => !day.isBefore(windowStart) && !day.isAfter(sessionDay))
        .toSet();

    final hadPriorActivityInWindow = recentActiveDays.isNotEmpty;
    if (!hadPriorActivityInWindow) {
      return 0;
    }

    final isNewActiveDay = !recentActiveDays.contains(sessionDay);
    final activeDaysWithCurrent = <DateTime>{...recentActiveDays, sessionDay};

    var bonus = math.min(
      activeDaysWithCurrent.length * rules.consistencyBonusPerActiveDay,
      rules.maxConsistencyBonusXp,
    );

    if (isNewActiveDay && activeDaysWithCurrent.length == weeklyTarget) {
      bonus += rules.weeklyGoalBonusXp;
    }

    if (sportConfig.isRecoveryFriendly ||
        session.effort == PerceivedEffort.recovery) {
      bonus = (bonus * sportConfig.consistencyMultiplier).round();
    }

    return bonus;
  }

  /// Indique si une séance relève de la récupération active, mobilité ou stretching.
  bool isRecoverySession(ActivitySession session, SportDefinition sport) {
    if (sport.xpConfig.isRecoveryFriendly ||
        session.effort == PerceivedEffort.recovery) {
      return true;
    }
    final type = session.sessionType?.toLowerCase() ?? '';
    return type.contains('récup') ||
        type.contains('repos') ||
        type.contains('mobilit') ||
        type.contains('stretch') ||
        type.contains('étirement');
  }

  int _computeDiversityBonus({
    required ActivitySession session,
    required List<ActivitySession> priorSessions,
  }) {
    final sessionDay = _dateOnly(session.startedAt);
    final windowStart = sessionDay.subtract(const Duration(days: 6));

    final recentSessions = priorSessions.where((s) {
      final day = _dateOnly(s.startedAt);
      return !day.isBefore(windowStart) && !day.isAfter(sessionDay);
    }).toList(growable: false);

    if (recentSessions.isEmpty) {
      return 0;
    }

    final priorSports =
        recentSessions.map((s) => s.effectiveSportKey).toSet();
    final combinedSports = <String>{
      ...priorSports,
      session.effectiveSportKey,
    };

    // Récompense la diversification lorsqu'une discipline différente est ajoutée.
    final isAddingVariety = !priorSports.contains(session.effectiveSportKey) ||
        recentSportsChangedFromLast(session, recentSessions);

    if (!isAddingVariety || combinedSports.length < 2) {
      return 0;
    }

    if (combinedSports.length >= 3) {
      return rules.diversityThreePlusSportsBonusXp;
    }
    return rules.diversityTwoSportsBonusXp;
  }

  bool recentSportsChangedFromLast(
    ActivitySession current,
    List<ActivitySession> recentSessions,
  ) {
    final sorted = List<ActivitySession>.from(recentSessions)
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return sorted.first.effectiveSportKey != current.effectiveSportKey;
  }

  int _computePersonalProgressBonus({
    required ActivitySession session,
    required SportDefinition sport,
    required List<ActivitySession> priorSessions,
  }) {
    final sameSportHistory = priorSessions
        .where(
          (s) =>
              s.effectiveSportKey == session.effectiveSportKey &&
              s.startedAt.isBefore(session.startedAt),
        )
        .toList(growable: false);

    if (sameSportHistory.length < rules.minBaselineSessionsForProgress) {
      return 0;
    }

    final avgDurationMinutes = sameSportHistory
            .map((s) => s.duration.inMinutes)
            .fold<int>(0, (sum, m) => sum + m) /
        sameSportHistory.length;

    final beatDurationBaseline = avgDurationMinutes > 0 &&
        session.duration.inMinutes >=
            avgDurationMinutes * rules.personalProgressThresholdRatio;

    var beatMetricBaseline = false;
    final primaryMetric = sport.primaryMetric;
    if (primaryMetric != null) {
      final currentVal = session.metrics[primaryMetric.id];
      if (currentVal != null && currentVal > 0) {
        final priorVals = sameSportHistory
            .map((s) => s.metrics[primaryMetric.id])
            .whereType<double>()
            .where((v) => v > 0)
            .toList(growable: false);
        if (priorVals.length >= rules.minBaselineSessionsForProgress) {
          final avgMetric =
              priorVals.fold<double>(0, (sum, v) => sum + v) / priorVals.length;
          if (currentVal >= avgMetric * rules.personalProgressThresholdRatio) {
            beatMetricBaseline = true;
          }
        }
      }
    }

    return (beatDurationBaseline || beatMetricBaseline)
        ? rules.personalProgressBonusXp
        : 0;
  }

  XpSource _resolvePrimaryXpSource(XpBreakdown? breakdown) {
    if (breakdown == null) {
      return XpSource.session;
    }
    if (breakdown.personalProgressBonusXp > 0) {
      return XpSource.personalBest;
    }
    if (breakdown.consistencyBonusXp >= breakdown.effortDurationXp) {
      return XpSource.consistencyBonus;
    }
    return XpSource.session;
  }

  int _countHealthyStreakWeeks({
    required List<ActivitySession> sessions,
    required int weeklyGoal,
    required int maxHealthyActiveDays,
    required DateTime currentWeekStart,
  }) {
    var streak = 0;
    for (var offset = 0; offset < 52; offset++) {
      final weekStart = currentWeekStart.subtract(Duration(days: offset * 7));
      final weekEnd = weekStart.add(const Duration(days: 7));
      final daysInWeek = sessions
          .map((s) => _dateOnly(s.startedAt))
          .where((day) => !day.isBefore(weekStart) && day.isBefore(weekEnd))
          .toSet()
          .length;

      final isHealthyGoalMet =
          daysInWeek >= weeklyGoal && daysInWeek <= maxHealthyActiveDays;
      if (isHealthyGoalMet) {
        streak += 1;
      } else if (offset == 0) {
        // La semaine en cours n'est pas encore terminée : ne pas casser la série.
        continue;
      } else {
        break;
      }
    }
    return streak;
  }

  DateTime _dateOnly(DateTime dateTime) {
    final local = dateTime.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  DateTime _startOfIsoWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - DateTime.monday));
  }
}

class _MutableSportAggregate {
  _MutableSportAggregate({
    required this.sportKey,
    required this.sportId,
    required this.displayName,
  });

  final String sportKey;
  final String sportId;
  final String displayName;
  int totalXp = 0;
  int sessionCount = 0;
  int totalSeconds = 0;
}

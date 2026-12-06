import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/sports/sport_registry.dart';
import 'package:sport_xp/core/xp/xp_engine.dart';

/// Résumé quotidien des activités pour le calendrier et le calcul de streaks.
class DayActivitySummary extends Equatable {
  const DayActivitySummary({
    required this.date,
    required this.sessionsCount,
    required this.totalXp,
    required this.totalDuration,
    required this.hasRecoverySession,
    required this.hasStandardSession,
    required this.sportIds,
  });

  final DateTime date;
  final int sessionsCount;
  final int totalXp;
  final Duration totalDuration;
  final bool hasRecoverySession;
  final bool hasStandardSession;
  final Set<String> sportIds;

  @override
  List<Object?> get props => <Object?>[
        date,
        sessionsCount,
        totalXp,
        totalDuration,
        hasRecoverySession,
        hasStandardSession,
        sportIds,
      ];
}

/// État bienveillant de régularité et de séries d'activité.
class StreakStatus extends Equatable {
  const StreakStatus({
    required this.currentDayStreak,
    required this.bestDayStreak,
    required this.healthyWeekStreak,
    required this.totalActiveDays,
    required this.recoverySessionsCount,
    required this.isActiveToday,
    required this.encouragementMessage,
    required this.daysByDate,
  });

  final int currentDayStreak;
  final int bestDayStreak;
  final int healthyWeekStreak;
  final int totalActiveDays;
  final int recoverySessionsCount;
  final bool isActiveToday;
  final String encouragementMessage;
  final Map<DateTime, DayActivitySummary> daysByDate;

  @override
  List<Object?> get props => <Object?>[
        currentDayStreak,
        bestDayStreak,
        healthyWeekStreak,
        totalActiveDays,
        recoverySessionsCount,
        isActiveToday,
        encouragementMessage,
        daysByDate,
      ];
}

/// Calculateur des séries et de l'historique calendaire d'activité.
///
/// Conçu selon la philosophie SportXP : valorise la constance sur la durée
/// sans culpabiliser l'utilisateur les jours de repos.
class StreakCalculator {
  const StreakCalculator({
    this.xpEngine = const XpEngine(),
  });

  final XpEngine xpEngine;

  StreakStatus evaluate({
    required List<ActivitySession> sessions,
    required SportRegistry registry,
    UserPreferences preferences = const UserPreferences(),
    DateTime? now,
  }) {
    final reference = _dateOnly(now ?? DateTime.now());
    final yesterday = reference.subtract(const Duration(days: 1));

    final dayBuckets = <DateTime, _MutableDayBucket>{};
    var recoverySessionsCount = 0;

    for (final session in sessions) {
      final day = _dateOnly(session.startedAt);
      final sport = registry.resolveOrFallback(session.sportId);
      final isRecovery = xpEngine.isRecoverySession(session, sport);
      if (isRecovery) {
        recoverySessionsCount += 1;
      }

      final bucket = dayBuckets.putIfAbsent(day, () => _MutableDayBucket(day))
        ..sessionsCount += 1
        ..totalXp += session.xpEarned
        ..totalSeconds += session.duration.inSeconds
        ..sportIds.add(session.sportId);

      if (isRecovery) {
        bucket.hasRecoverySession = true;
      } else {
        bucket.hasStandardSession = true;
      }
    }

    final daysByDate = <DateTime, DayActivitySummary>{
      for (final entry in dayBuckets.entries)
        entry.key: DayActivitySummary(
          date: entry.key,
          sessionsCount: entry.value.sessionsCount,
          totalXp: entry.value.totalXp,
          totalDuration: Duration(seconds: entry.value.totalSeconds),
          hasRecoverySession: entry.value.hasRecoverySession,
          hasStandardSession: entry.value.hasStandardSession,
          sportIds: Set<String>.unmodifiable(entry.value.sportIds),
        ),
    };

    final sortedDays = daysByDate.keys.toList()..sort();
    final isActiveToday = daysByDate.containsKey(reference);

    // Série en cours : commence aujourd'hui ou hier (un jour de repos aujourd'hui
    // ne rompt pas immédiatement l'élan).
    var currentStreak = 0;
    DateTime? cursor;
    if (isActiveToday) {
      cursor = reference;
    } else if (daysByDate.containsKey(yesterday)) {
      cursor = yesterday;
    }

    while (cursor != null && daysByDate.containsKey(cursor)) {
      currentStreak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    // Meilleure série historique
    var bestStreak = 0;
    var running = 0;
    DateTime? previousDay;
    for (final day in sortedDays) {
      if (previousDay != null && day.difference(previousDay).inDays == 1) {
        running += 1;
      } else {
        running = 1;
      }
      bestStreak = math.max(bestStreak, running);
      previousDay = day;
    }

    final consistency = xpEngine.evaluateConsistency(
      sessions: sessions,
      preferences: preferences,
      now: reference,
    );

    final message = _buildEncouragement(
      currentStreak: currentStreak,
      totalActiveDays: sortedDays.length,
      isActiveToday: isActiveToday,
      balanceState: consistency.balanceState.name,
    );

    return StreakStatus(
      currentDayStreak: currentStreak,
      bestDayStreak: bestStreak,
      healthyWeekStreak: consistency.healthyStreakWeeks,
      totalActiveDays: sortedDays.length,
      recoverySessionsCount: recoverySessionsCount,
      isActiveToday: isActiveToday,
      encouragementMessage: message,
      daysByDate: Map<DateTime, DayActivitySummary>.unmodifiable(daysByDate),
    );
  }

  String _buildEncouragement({
    required int currentStreak,
    required int totalActiveDays,
    required bool isActiveToday,
    required String balanceState,
  }) {
    if (balanceState == 'restRecommended') {
      return 'Belle régularité ! Accordez-vous un jour de repos ou de mobilité douce.';
    }
    if (totalActiveDays == 0) {
      return 'Chaque séance compte : commencez à votre rythme, sans pression.';
    }
    if (currentStreak >= 5) {
      return 'Superbe régularité ($currentStreak jours) ! Pensez aussi à récupérer.';
    }
    if (isActiveToday) {
      return 'Séance du jour validée. Vous avancez à un rythme sain !';
    }
    if (currentStreak > 0) {
      return 'Votre série reste active ($currentStreak j). À votre rythme aujourd’hui.';
    }
    return 'Un jour de repos fait partie du progrès. Prêt quand vous l’êtes !';
  }

  DateTime _dateOnly(DateTime dateTime) {
    final local = dateTime.toLocal();
    return DateTime(local.year, local.month, local.day);
  }
}

class _MutableDayBucket {
  _MutableDayBucket(this.date);

  final DateTime date;
  int sessionsCount = 0;
  int totalXp = 0;
  int totalSeconds = 0;
  bool hasRecoverySession = false;
  bool hasStandardSession = false;
  final Set<String> sportIds = <String>{};
}

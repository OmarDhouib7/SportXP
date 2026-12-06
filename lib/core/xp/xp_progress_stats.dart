import 'package:equatable/equatable.dart';

/// Point de données journalier pour suivre l'évolution des XP dans le temps.
class DailyXpPoint extends Equatable {
  const DailyXpPoint({
    required this.date,
    required this.xp,
    required this.sessionsCount,
  });

  final DateTime date;
  final int xp;
  final int sessionsCount;

  @override
  List<Object?> get props => <Object?>[date, xp, sessionsCount];
}

/// Agrégat de progression XP et volume pour un sport donné.
class SportXpSummary extends Equatable {
  const SportXpSummary({
    required this.sportKey,
    required this.sportId,
    required this.displayName,
    required this.totalXp,
    required this.sessionCount,
    required this.totalDuration,
    required this.shareRatio,
  });

  final String sportKey;
  final String sportId;
  final String displayName;
  final int totalXp;
  final int sessionCount;
  final Duration totalDuration;

  /// Part de l'XP de cette discipline par rapport à l'XP total `[0.0, 1.0]`.
  final double shareRatio;

  @override
  List<Object?> get props => <Object?>[
        sportKey,
        sportId,
        displayName,
        totalXp,
        sessionCount,
        totalDuration,
        shareRatio,
      ];
}

/// Statistiques personnelles agrégées calculées par le moteur XP.
class PersonalProgressStats extends Equatable {
  const PersonalProgressStats({
    required this.totalSessions,
    required this.totalDuration,
    required this.totalXp,
    required this.activeDaysThisWeek,
    required this.distinctSportsCount,
    required this.averageSessionDuration,
    required this.currentWeekXp,
    required this.previousWeekXp,
    required this.xpTimeline,
    required this.sportSummaries,
  });

  final int totalSessions;
  final Duration totalDuration;
  final int totalXp;
  final int activeDaysThisWeek;
  final int distinctSportsCount;
  final Duration averageSessionDuration;
  final int currentWeekXp;
  final int previousWeekXp;
  final List<DailyXpPoint> xpTimeline;
  final List<SportXpSummary> sportSummaries;

  int get weeklyXpDelta => currentWeekXp - previousWeekXp;

  SportXpSummary? get topSport =>
      sportSummaries.isNotEmpty ? sportSummaries.first : null;

  @override
  List<Object?> get props => <Object?>[
        totalSessions,
        totalDuration,
        totalXp,
        activeDaysThisWeek,
        distinctSportsCount,
        averageSessionDuration,
        currentWeekXp,
        previousWeekXp,
        xpTimeline,
        sportSummaries,
      ];
}

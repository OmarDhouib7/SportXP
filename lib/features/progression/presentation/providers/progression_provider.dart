import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/consistency_status.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/models/xp_progression.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';
import 'package:sport_xp/core/xp/achievements.dart';
import 'package:sport_xp/core/xp/streak_calculator.dart';
import 'package:sport_xp/core/xp/xp_progress_stats.dart';
import 'package:sport_xp/features/activities/presentation/providers/activities_provider.dart';

/// Progression globale (XP total, niveau courant, XP par sport) dérivée
/// de manière réactive via [XpEngine].
final userProgressionProvider = Provider<AsyncValue<UserProgression>>((ref) {
  final engine = ref.watch(xpEngineProvider);
  final asyncActivities = ref.watch(activitiesProvider);
  return asyncActivities.whenData(
    (sessions) => engine.buildUserProgression(sessions: sessions),
  );
});

/// État hebdomadaire de régularité et de récupération saine.
final consistencyStatusProvider =
    Provider<AsyncValue<ConsistencyStatus>>((ref) {
  final engine = ref.watch(xpEngineProvider);
  final asyncActivities = ref.watch(activitiesProvider);
  final profile = ref.watch(userProfileProvider).asData?.value;

  return asyncActivities.whenData(
    (sessions) => engine.evaluateConsistency(
      sessions: sessions,
      preferences: profile?.preferences ?? const UserPreferences(),
    ),
  );
});

/// Statistiques personnelles et série temporelle sur 7 jours.
final personalProgressStatsProvider =
    Provider<AsyncValue<PersonalProgressStats>>((ref) {
  final engine = ref.watch(xpEngineProvider);
  final registry = ref.watch(sportRegistryProvider);
  final asyncActivities = ref.watch(activitiesProvider);

  return asyncActivities.whenData(
    (sessions) => engine.computePersonalStats(
      sessions: sessions,
      registry: registry,
    ),
  );
});

/// Historique des transactions XP dérivé des séances enregistrées.
final xpTransactionsProvider =
    Provider<AsyncValue<List<XpTransaction>>>((ref) {
  final engine = ref.watch(xpEngineProvider);
  final asyncActivities = ref.watch(activitiesProvider);
  return asyncActivities.whenData(engine.buildTransactions);
});

/// Raccourci réactif vers les dernières séances pour le tableau de bord.
final recentActivitiesProvider =
    Provider<AsyncValue<List<ActivitySession>>>((ref) {
  final asyncActivities = ref.watch(activitiesProvider);
  return asyncActivities.whenData(
    (sessions) => sessions.take(3).toList(growable: false),
  );
});

/// État des badges/succès débloqués et en cours pour l'utilisateur courant.
final achievementsProvider =
    Provider<AsyncValue<List<AchievementProgress>>>((ref) {
  final engine = ref.watch(achievementEngineProvider);
  final registry = ref.watch(sportRegistryProvider);
  final asyncActivities = ref.watch(activitiesProvider);
  final profile = ref.watch(userProfileProvider).asData?.value;

  return asyncActivities.whenData(
    (sessions) => engine.evaluate(
      sessions: sessions,
      registry: registry,
      preferences: profile?.preferences ?? const UserPreferences(),
    ),
  );
});

/// État des séries d'activité et carte calendaire bienveillante.
final streakStatusProvider = Provider<AsyncValue<StreakStatus>>((ref) {
  final calculator = ref.watch(streakCalculatorProvider);
  final registry = ref.watch(sportRegistryProvider);
  final asyncActivities = ref.watch(activitiesProvider);
  final profile = ref.watch(userProfileProvider).asData?.value;

  return asyncActivities.whenData(
    (sessions) => calculator.evaluate(
      sessions: sessions,
      registry: registry,
      preferences: profile?.preferences ?? const UserPreferences(),
    ),
  );
});

/// Synthèse hebdomadaire pour le tableau de bord principal.
class WeeklyStatsSummary extends Equatable {
  const WeeklyStatsSummary({
    required this.sessionsThisWeek,
    required this.totalDurationThisWeek,
    required this.xpThisWeek,
    required this.recoverySessionsThisWeek,
    required this.activeDaysThisWeek,
  });

  final int sessionsThisWeek;
  final Duration totalDurationThisWeek;
  final int xpThisWeek;
  final int recoverySessionsThisWeek;
  final int activeDaysThisWeek;

  @override
  List<Object?> get props => <Object?>[
        sessionsThisWeek,
        totalDurationThisWeek,
        xpThisWeek,
        recoverySessionsThisWeek,
        activeDaysThisWeek,
      ];
}

final weeklyStatsSummaryProvider =
    Provider<AsyncValue<WeeklyStatsSummary>>((ref) {
  final asyncActivities = ref.watch(activitiesProvider);
  final registry = ref.watch(sportRegistryProvider);
  final xpEngine = ref.watch(xpEngineProvider);

  return asyncActivities.whenData((sessions) {
    final nowLocal = DateTime.now();
    final today = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);
    final weekStart =
        today.subtract(Duration(days: today.weekday - DateTime.monday));
    final weekEnd = weekStart.add(const Duration(days: 7));

    var count = 0;
    var seconds = 0;
    var xp = 0;
    var recoveryCount = 0;
    final activeDays = <DateTime>{};

    for (final session in sessions) {
      final local = session.startedAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      if (!day.isBefore(weekStart) && day.isBefore(weekEnd)) {
        count += 1;
        seconds += session.duration.inSeconds;
        xp += session.xpEarned;
        activeDays.add(day);
        final sport = registry.resolveOrFallback(session.sportId);
        if (xpEngine.isRecoverySession(session, sport)) {
          recoveryCount += 1;
        }
      }
    }

    return WeeklyStatsSummary(
      sessionsThisWeek: count,
      totalDurationThisWeek: Duration(seconds: seconds),
      xpThisWeek: xp,
      recoverySessionsThisWeek: recoveryCount,
      activeDaysThisWeek: activeDays.length,
    );
  });
});

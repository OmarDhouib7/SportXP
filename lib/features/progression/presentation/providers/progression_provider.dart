import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/consistency_status.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/models/xp_progression.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';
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

import 'package:equatable/equatable.dart';
import 'package:sport_xp/core/models/activity_session.dart';

/// Configuration centralisée et paramétrable des règles du moteur XP.
///
/// Principes de conception SportXP :
/// - Valoriser la participation même sur des séances courtes ou douces.
/// - Appliquer des rendements décroissants au-delà de [softCapMinutes]
///   et un plafond journalier sain pour éviter d'encourager le surmenage.
/// - Récompenser la régularité, la diversité multi-sport et le progrès
///   personnel relatif à l'historique propre de l'utilisateur.
class XpRulesConfig extends Equatable {
  const XpRulesConfig({
    this.minValidDurationMinutes = 5,
    this.baseParticipationXp = 20,
    this.softCapMinutes = 60,
    this.hardCapMinutes = 120,
    this.overSoftCapFactor = 0.25,
    this.defaultDailyHealthyCapXp = 220,
    this.consistencyBonusPerActiveDay = 5,
    this.maxConsistencyBonusXp = 25,
    this.weeklyGoalBonusXp = 15,
    this.diversityTwoSportsBonusXp = 15,
    this.diversityThreePlusSportsBonusXp = 25,
    this.personalProgressBonusXp = 20,
    this.minBaselineSessionsForProgress = 2,
    this.personalProgressThresholdRatio = 1.05,
    this.effortMultipliers = defaultEffortMultipliers,
  });

  static const Map<PerceivedEffort, double> defaultEffortMultipliers =
      <PerceivedEffort, double>{
    PerceivedEffort.recovery: 1.0,
    PerceivedEffort.light: 1.05,
    PerceivedEffort.moderate: 1.15,
    PerceivedEffort.challenging: 1.25,
    PerceivedEffort.peak: 1.20,
  };

  /// Durée minimale (en minutes) pour valider le gain de participation.
  final int minValidDurationMinutes;

  /// XP garantis pour l'engagement / la participation à une séance valide.
  final int baseParticipationXp;

  /// Seuil de durée (minutes) à partir duquel le gain par minute décroît.
  final int softCapMinutes;

  /// Durée maximale prise en compte pour le calcul par minute.
  final int hardCapMinutes;

  /// Coefficient appliqué aux minutes entre [softCapMinutes] et [hardCapMinutes].
  final double overSoftCapFactor;

  /// Plafond journalier global sain protégeant contre la recherche de volume excessif.
  final int defaultDailyHealthyCapXp;

  /// Bonus par jour actif distinct sur les 7 derniers jours.
  final int consistencyBonusPerActiveDay;

  /// Plafond du bonus de régularité par séance.
  final int maxConsistencyBonusXp;

  /// Bonus additionnel lorsque la séance permet d'atteindre l'objectif hebdomadaire.
  final int weeklyGoalBonusXp;

  /// Bonus de diversité pour 2 sports distincts pratiqués sur 7 jours.
  final int diversityTwoSportsBonusXp;

  /// Bonus de diversité pour 3 sports ou plus pratiqués sur 7 jours.
  final int diversityThreePlusSportsBonusXp;

  /// Bonus lorsque l'utilisateur progresse par rapport à sa propre moyenne récente.
  final int personalProgressBonusXp;

  /// Nombre minimum de séances antérieures dans le même sport pour évaluer le progrès personnel.
  final int minBaselineSessionsForProgress;

  /// Ratio d'amélioration minimum (ex: +5 % => `1.05`) sur la durée ou la métrique principale.
  final double personalProgressThresholdRatio;

  /// Multiplicateurs modérés selon l'effort perçu.
  final Map<PerceivedEffort, double> effortMultipliers;

  double multiplierFor(PerceivedEffort effort) =>
      effortMultipliers[effort] ?? 1.0;

  @override
  List<Object?> get props => <Object?>[
        minValidDurationMinutes,
        baseParticipationXp,
        softCapMinutes,
        hardCapMinutes,
        overSoftCapFactor,
        defaultDailyHealthyCapXp,
        consistencyBonusPerActiveDay,
        maxConsistencyBonusXp,
        weeklyGoalBonusXp,
        diversityTwoSportsBonusXp,
        diversityThreePlusSportsBonusXp,
        personalProgressBonusXp,
        minBaselineSessionsForProgress,
        personalProgressThresholdRatio,
        effortMultipliers,
      ];
}

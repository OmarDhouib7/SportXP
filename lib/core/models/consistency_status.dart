import 'package:equatable/equatable.dart';

/// État d'équilibre entre entraînement et récupération.
///
/// Reflète la philosophie SportXP : valoriser la constance durable
/// et le repos plutôt que l'excès.
enum RecoveryBalanceState {
  balanced,
  buildingHabit,
  restRecommended,
}

/// Indicateur de régularité hebdomadaire et de récupération saine.
class ConsistencyStatus extends Equatable {
  const ConsistencyStatus({
    required this.activeDaysThisWeek,
    required this.weeklyGoalDays,
    required this.restDaysThisWeek,
    required this.healthyStreakWeeks,
    required this.balanceState,
  });

  factory ConsistencyStatus.fromJson(Map<String, dynamic> json) {
    final rawBalance = json['balanceState'] as String? ?? 'balanced';
    return ConsistencyStatus(
      activeDaysThisWeek: (json['activeDaysThisWeek'] as num?)?.toInt() ?? 0,
      weeklyGoalDays: (json['weeklyGoalDays'] as num?)?.toInt() ?? 3,
      restDaysThisWeek: (json['restDaysThisWeek'] as num?)?.toInt() ?? 0,
      healthyStreakWeeks: (json['healthyStreakWeeks'] as num?)?.toInt() ?? 0,
      balanceState: RecoveryBalanceState.values.firstWhere(
        (value) => value.name == rawBalance,
        orElse: () => RecoveryBalanceState.balanced,
      ),
    );
  }

  final int activeDaysThisWeek;
  final int weeklyGoalDays;
  final int restDaysThisWeek;

  /// Nombre de semaines consécutives respectant l'objectif sans surmenage.
  final int healthyStreakWeeks;

  final RecoveryBalanceState balanceState;

  double get weeklyCompletionRatio {
    if (weeklyGoalDays <= 0) {
      return 0;
    }
    return (activeDaysThisWeek / weeklyGoalDays).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'activeDaysThisWeek': activeDaysThisWeek,
      'weeklyGoalDays': weeklyGoalDays,
      'restDaysThisWeek': restDaysThisWeek,
      'healthyStreakWeeks': healthyStreakWeeks,
      'balanceState': balanceState.name,
    };
  }

  @override
  List<Object?> get props => <Object?>[
        activeDaysThisWeek,
        weeklyGoalDays,
        restDaysThisWeek,
        healthyStreakWeeks,
        balanceState,
      ];
}

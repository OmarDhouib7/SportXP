import 'package:equatable/equatable.dart';

/// Intensité perçue par l'utilisateur lors d'une séance (RPE simplifié).
enum PerceivedEffort {
  recovery,
  light,
  moderate,
  challenging,
  peak,
}

/// Modèle générique d'une séance sportive multi-sport.
///
/// Les métriques spécifiques à chaque discipline sont stockées dans [metrics]
/// sous forme clé-valeur (`metricId -> valeur`) selon la définition déclarée
/// dans `SportDefinition`, permettant d'ajouter de nouveaux sports sans
/// modifier ce modèle.
class ActivitySession extends Equatable {
  const ActivitySession({
    required this.id,
    required this.userId,
    required this.sportId,
    required this.startedAt,
    required this.duration,
    required this.effort,
    this.metrics = const <String, double>{},
    this.xpEarned = 0,
    this.notes,
  });

  factory ActivitySession.fromJson(Map<String, dynamic> json) {
    final rawMetrics = json['metrics'] as Map<String, dynamic>? ?? const {};
    final parsedMetrics = <String, double>{};
    for (final entry in rawMetrics.entries) {
      final numValue = entry.value;
      if (numValue is num) {
        parsedMetrics[entry.key] = numValue.toDouble();
      }
    }

    final rawEffort = json['effort'] as String? ?? 'moderate';

    return ActivitySession(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      sportId: json['sportId'] as String? ?? '',
      startedAt: DateTime.tryParse(json['startedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      duration: Duration(
        seconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      ),
      effort: PerceivedEffort.values.firstWhere(
        (value) => value.name == rawEffort,
        orElse: () => PerceivedEffort.moderate,
      ),
      metrics: parsedMetrics,
      xpEarned: (json['xpEarned'] as num?)?.toInt() ?? 0,
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String userId;

  /// Identifiant unique du sport (ex: `running`, `cycling`, `strength`).
  final String sportId;

  final DateTime startedAt;
  final Duration duration;
  final PerceivedEffort effort;

  /// Métriques extensibles propres au sport (ex: `distance_km`, `volume_kg`).
  final Map<String, double> metrics;

  /// Points XP attribués par le système de progression pour cette séance.
  final int xpEarned;

  final String? notes;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'sportId': sportId,
      'startedAt': startedAt.toUtc().toIso8601String(),
      'durationSeconds': duration.inSeconds,
      'effort': effort.name,
      'metrics': metrics,
      'xpEarned': xpEarned,
      'notes': notes,
    };
  }

  ActivitySession copyWith({
    String? id,
    String? userId,
    String? sportId,
    DateTime? startedAt,
    Duration? duration,
    PerceivedEffort? effort,
    Map<String, double>? metrics,
    int? xpEarned,
    String? notes,
  }) {
    return ActivitySession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sportId: sportId ?? this.sportId,
      startedAt: startedAt ?? this.startedAt,
      duration: duration ?? this.duration,
      effort: effort ?? this.effort,
      metrics: metrics ?? this.metrics,
      xpEarned: xpEarned ?? this.xpEarned,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        userId,
        sportId,
        startedAt,
        duration,
        effort,
        metrics,
        xpEarned,
        notes,
      ];
}

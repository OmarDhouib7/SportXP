import 'package:equatable/equatable.dart';

/// Intensité perçue par l'utilisateur lors d'une séance (RPE simplifié).
enum PerceivedEffort {
  recovery,
  light,
  moderate,
  challenging,
  peak,
}

extension PerceivedEffortX on PerceivedEffort {
  String get label => switch (this) {
        PerceivedEffort.recovery => 'Récupération',
        PerceivedEffort.light => 'Léger',
        PerceivedEffort.moderate => 'Modéré',
        PerceivedEffort.challenging => 'Soutenu',
        PerceivedEffort.peak => 'Intense',
      };

  String get description => switch (this) {
        PerceivedEffort.recovery => 'Séance douce, mobilité ou décrassage.',
        PerceivedEffort.light => 'Aisance respiratoire, effort facile.',
        PerceivedEffort.moderate => 'Effort régulier et maîtrisé.',
        PerceivedEffort.challenging => 'Séance exigeante mais contrôlée.',
        PerceivedEffort.peak => 'Effort maximal ou pic d’intensité.',
      };
}

/// Détail d'un exercice saisi dans une séance de musculation/renforcement.
class StrengthExerciseEntry extends Equatable {
  const StrengthExerciseEntry({
    required this.name,
    required this.sets,
    required this.repetitions,
    this.weightKg,
  });

  factory StrengthExerciseEntry.fromJson(Map<String, dynamic> json) {
    return StrengthExerciseEntry(
      name: json['name'] as String? ?? '',
      sets: (json['sets'] as num?)?.toInt() ?? 1,
      repetitions: (json['repetitions'] as num?)?.toInt() ?? 1,
      weightKg: (json['weightKg'] as num?)?.toDouble(),
    );
  }

  final String name;
  final int sets;
  final int repetitions;
  final double? weightKg;

  /// Volume total soulevé pour cet exercice (0 si poids du corps).
  double get totalVolumeKg => (weightKg ?? 0) * sets * repetitions;

  int get totalRepetitions => sets * repetitions;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'sets': sets,
      'repetitions': repetitions,
      if (weightKg != null) 'weightKg': weightKg,
    };
  }

  StrengthExerciseEntry copyWith({
    String? name,
    int? sets,
    int? repetitions,
    double? weightKg,
  }) {
    return StrengthExerciseEntry(
      name: name ?? this.name,
      sets: sets ?? this.sets,
      repetitions: repetitions ?? this.repetitions,
      weightKg: weightKg ?? this.weightKg,
    );
  }

  @override
  List<Object?> get props => <Object?>[name, sets, repetitions, weightKg];
}

/// Décomposition détaillée des points XP attribués à une séance.
///
/// Permet d'expliquer à l'utilisateur pourquoi ses efforts, sa régularité
/// et sa diversité sont récompensés sans opacité.
class XpBreakdown extends Equatable {
  const XpBreakdown({
    required this.participationXp,
    required this.effortDurationXp,
    required this.consistencyBonusXp,
    required this.diversityBonusXp,
    required this.personalProgressBonusXp,
    required this.totalXp,
    this.capApplied = false,
    this.reasons = const <String>[],
  });

  factory XpBreakdown.fromJson(Map<String, dynamic> json) {
    final rawReasons = json['reasons'] as List<dynamic>? ?? const [];
    return XpBreakdown(
      participationXp: (json['participationXp'] as num?)?.toInt() ?? 0,
      effortDurationXp: (json['effortDurationXp'] as num?)?.toInt() ?? 0,
      consistencyBonusXp: (json['consistencyBonusXp'] as num?)?.toInt() ?? 0,
      diversityBonusXp: (json['diversityBonusXp'] as num?)?.toInt() ?? 0,
      personalProgressBonusXp:
          (json['personalProgressBonusXp'] as num?)?.toInt() ?? 0,
      totalXp: (json['totalXp'] as num?)?.toInt() ?? 0,
      capApplied: json['capApplied'] as bool? ?? false,
      reasons: rawReasons.map((e) => e.toString()).toList(),
    );
  }

  final int participationXp;
  final int effortDurationXp;
  final int consistencyBonusXp;
  final int diversityBonusXp;
  final int personalProgressBonusXp;
  final int totalXp;
  final bool capApplied;
  final List<String> reasons;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'participationXp': participationXp,
      'effortDurationXp': effortDurationXp,
      'consistencyBonusXp': consistencyBonusXp,
      'diversityBonusXp': diversityBonusXp,
      'personalProgressBonusXp': personalProgressBonusXp,
      'totalXp': totalXp,
      'capApplied': capApplied,
      'reasons': reasons,
    };
  }

  @override
  List<Object?> get props => <Object?>[
        participationXp,
        effortDurationXp,
        consistencyBonusXp,
        diversityBonusXp,
        personalProgressBonusXp,
        totalXp,
        capApplied,
        reasons,
      ];
}

/// Modèle générique d'une séance sportive multi-sport.
///
/// - [metrics] stocke les valeurs numériques propres au sport (`distance_km`,
///   `distance_m`, `sets`, `repetitions`, `volume_kg`, etc.).
/// - [metadata] stocke les données structurées spécifiques (`exercises` pour la
///   musculation, `sessionType` pour le yoga, `customSportName` pour les
///   activités personnalisées), garantissant l'ajout facile de nouveaux sports.
class ActivitySession extends Equatable {
  const ActivitySession({
    required this.id,
    required this.userId,
    required this.sportId,
    required this.startedAt,
    required this.duration,
    required this.effort,
    this.metrics = const <String, double>{},
    this.metadata = const <String, dynamic>{},
    this.xpEarned = 0,
    this.xpBreakdown,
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

    final rawMetadata = json['metadata'] as Map<String, dynamic>? ?? const {};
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
      metadata: Map<String, dynamic>.from(rawMetadata),
      xpEarned: (json['xpEarned'] as num?)?.toInt() ?? 0,
      xpBreakdown: json['xpBreakdown'] is Map<String, dynamic>
          ? XpBreakdown.fromJson(json['xpBreakdown'] as Map<String, dynamic>)
          : null,
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String userId;

  /// Clés standardisées utilisées dans [metadata].
  static const String metaExercises = 'exercises';
  static const String metaSessionType = 'sessionType';
  static const String metaCustomSportName = 'customSportName';

  /// Identifiant unique du sport (ex: `running`, `cycling`, `strength`, `swimming`, `mobility`, `other`).
  final String sportId;

  final DateTime startedAt;
  final Duration duration;
  final PerceivedEffort effort;

  /// Métriques numériques extensibles propres au sport (`metricId -> valeur`).
  final Map<String, double> metrics;

  /// Données structurées spécifiques à la discipline (`exercises`, `sessionType`, `customSportName`).
  final Map<String, dynamic> metadata;

  /// Points XP attribués par le moteur XP pour cette séance.
  final int xpEarned;

  /// Détail facultatif du calcul XP produit par `XpEngine`.
  final XpBreakdown? xpBreakdown;

  final String? notes;

  /// Nom personnalisé de l'activité si renseigné (ex: Escalade, Padel).
  String? get customSportName {
    final value = metadata[metaCustomSportName];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  /// Type de séance pour le Yoga / Mobilité (ex: Vinyasa, Hatha).
  String? get sessionType {
    final value = metadata[metaSessionType];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  /// Liste typée des exercices de musculation enregistrés dans [metadata].
  List<StrengthExerciseEntry> get strengthExercises {
    final raw = metadata[metaExercises];
    if (raw is! List<dynamic>) {
      return const <StrengthExerciseEntry>[];
    }
    return raw
        .whereType<Map<String, dynamic>>()
        .map(StrengthExerciseEntry.fromJson)
        .toList(growable: false);
  }

  /// Clé logique utilisée pour l'agrégation multi-sport / diversité.
  ///
  /// Pour `other` avec un nom personnalisé, distingue chaque sport personnalisé.
  String get effectiveSportKey {
    final custom = customSportName;
    if (sportId == 'other' && custom != null) {
      return 'custom:${custom.toLowerCase()}';
    }
    return sportId;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'sportId': sportId,
      'startedAt': startedAt.toUtc().toIso8601String(),
      'durationSeconds': duration.inSeconds,
      'effort': effort.name,
      'metrics': metrics,
      if (metadata.isNotEmpty) 'metadata': metadata,
      'xpEarned': xpEarned,
      if (xpBreakdown != null) 'xpBreakdown': xpBreakdown!.toJson(),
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
    Map<String, dynamic>? metadata,
    int? xpEarned,
    XpBreakdown? xpBreakdown,
    bool clearXpBreakdown = false,
    String? notes,
    bool clearNotes = false,
  }) {
    return ActivitySession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sportId: sportId ?? this.sportId,
      startedAt: startedAt ?? this.startedAt,
      duration: duration ?? this.duration,
      effort: effort ?? this.effort,
      metrics: metrics ?? this.metrics,
      metadata: metadata ?? this.metadata,
      xpEarned: xpEarned ?? this.xpEarned,
      xpBreakdown:
          clearXpBreakdown ? null : (xpBreakdown ?? this.xpBreakdown),
      notes: clearNotes ? null : (notes ?? this.notes),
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
        metadata,
        xpEarned,
        xpBreakdown,
        notes,
      ];
}

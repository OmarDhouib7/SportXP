import 'package:equatable/equatable.dart';

/// Système d'unités préféré par l'utilisateur.
enum MeasurementSystem {
  metric,
  imperial,
}

/// Niveau sportif initial ou courant de l'athlète SportXP.
///
/// Sert de base de calibration pour le futur système de progression XP
/// (multiplicateur de départ, objectif hebdomadaire recommandé).
enum SportLevel {
  beginner,
  intermediate,
  advanced,
  expert,
}

extension SportLevelX on SportLevel {
  String get label => switch (this) {
        SportLevel.beginner => 'Débutant',
        SportLevel.intermediate => 'Intermédiaire',
        SportLevel.advanced => 'Avancé',
        SportLevel.expert => 'Athlète confirmé',
      };

  String get description => switch (this) {
        SportLevel.beginner =>
          'Je reprends ou débute une activité physique régulière.',
        SportLevel.intermediate =>
          'Je m’entraîne déjà 2 à 3 fois par semaine.',
        SportLevel.advanced =>
          'J’ai une pratique structurée et régulière (4+ séances/sem.).',
        SportLevel.expert =>
          'Je suis un athlète aguerri avec un suivi précis de mes charges.',
      };

  /// Recommandation par défaut de séances hebdomadaires pour ce niveau.
  int get recommendedWeeklySessions => switch (this) {
        SportLevel.beginner => 2,
        SportLevel.intermediate => 3,
        SportLevel.advanced => 4,
        SportLevel.expert => 5,
      };

  /// Jours de récupération minimum recommandés par semaine.
  int get recommendedRestDays => switch (this) {
        SportLevel.beginner => 3,
        SportLevel.intermediate => 2,
        SportLevel.advanced => 2,
        SportLevel.expert => 1,
      };

  /// Facteur de calibration initial prêt pour le moteur XP.
  double get xpCalibrationFactor => switch (this) {
        SportLevel.beginner => 1.0,
        SportLevel.intermediate => 1.05,
        SportLevel.advanced => 1.1,
        SportLevel.expert => 1.15,
      };
}

/// Objectifs sportifs personnels sélectionnables lors de l'onboarding
/// et modifiables depuis le profil.
enum SportGoalType {
  regularity,
  endurance,
  strength,
  wellness,
  performance,
  recovery,
}

extension SportGoalTypeX on SportGoalType {
  String get label => switch (this) {
        SportGoalType.regularity => 'Construire une régularité',
        SportGoalType.endurance => 'Développer mon endurance',
        SportGoalType.strength => 'Gagner en force',
        SportGoalType.wellness => 'Bien-être & mobilité',
        SportGoalType.performance => 'Préparer un défi sportif',
        SportGoalType.recovery => 'Équilibre & récupération',
      };

  String get subtitle => switch (this) {
        SportGoalType.regularity =>
          'Ancrer une routine durable semaine après semaine.',
        SportGoalType.endurance =>
          'Tenir plus longtemps et améliorer mon souffle.',
        SportGoalType.strength =>
          'Renforcer mes muscles et ma posture en sécurité.',
        SportGoalType.wellness =>
          'Réduire le stress et entretenir ma souplesse.',
        SportGoalType.performance =>
          'Progresser vers une course, un record ou un cap.',
        SportGoalType.recovery =>
          'Alterner effort juste et jours de repos actifs.',
      };
}

/// Paramètres de profil préparés pour l'initialisation du futur moteur XP.
class XpProfileCalibration extends Equatable {
  const XpProfileCalibration({
    required this.sportLevel,
    required this.weeklySessionTarget,
    required this.minimumRestDaysPerWeek,
    required this.trackedSportCount,
    required this.calibrationFactor,
  });

  final SportLevel sportLevel;
  final int weeklySessionTarget;
  final int minimumRestDaysPerWeek;
  final int trackedSportCount;
  final double calibrationFactor;

  @override
  List<Object?> get props => <Object?>[
        sportLevel,
        weeklySessionTarget,
        minimumRestDaysPerWeek,
        trackedSportCount,
        calibrationFactor,
      ];
}

/// Préférences personnelles de l'utilisateur dans SportXP.
class UserPreferences extends Equatable {
  const UserPreferences({
    this.measurementSystem = MeasurementSystem.metric,
    this.weeklySessionTarget = 3,
    this.minimumRestDaysPerWeek = 2,
    this.remindersEnabled = true,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    final rawSystem = json['measurementSystem'] as String? ?? 'metric';
    return UserPreferences(
      measurementSystem: MeasurementSystem.values.firstWhere(
        (value) => value.name == rawSystem,
        orElse: () => MeasurementSystem.metric,
      ),
      weeklySessionTarget: (json['weeklySessionTarget'] as num?)?.toInt() ?? 3,
      minimumRestDaysPerWeek:
          (json['minimumRestDaysPerWeek'] as num?)?.toInt() ?? 2,
      remindersEnabled: json['remindersEnabled'] as bool? ?? true,
    );
  }

  final MeasurementSystem measurementSystem;

  /// Objectif hebdomadaire réaliste de séances (encourage la régularité).
  final int weeklySessionTarget;

  /// Jours de récupération recommandés par semaine (prévention du surmenage).
  final int minimumRestDaysPerWeek;

  final bool remindersEnabled;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'measurementSystem': measurementSystem.name,
      'weeklySessionTarget': weeklySessionTarget,
      'minimumRestDaysPerWeek': minimumRestDaysPerWeek,
      'remindersEnabled': remindersEnabled,
    };
  }

  UserPreferences copyWith({
    MeasurementSystem? measurementSystem,
    int? weeklySessionTarget,
    int? minimumRestDaysPerWeek,
    bool? remindersEnabled,
  }) {
    return UserPreferences(
      measurementSystem: measurementSystem ?? this.measurementSystem,
      weeklySessionTarget: weeklySessionTarget ?? this.weeklySessionTarget,
      minimumRestDaysPerWeek:
          minimumRestDaysPerWeek ?? this.minimumRestDaysPerWeek,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        measurementSystem,
        weeklySessionTarget,
        minimumRestDaysPerWeek,
        remindersEnabled,
      ];
}

/// Profil complet de l'athlète SportXP.
class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    required this.createdAt,
    this.firstName = '',
    this.lastName = '',
    this.avatarUrl,
    this.preferredSportIds = const <String>[],
    this.customSports = const <String>[],
    this.goals = const <SportGoalType>[],
    this.personalGoalNote,
    this.sportLevel = SportLevel.beginner,
    this.onboardingCompleted = false,
    this.preferences = const UserPreferences(),
    this.updatedAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawSports = json['preferredSportIds'] as List<dynamic>? ?? const [];
    final rawCustomSports = json['customSports'] as List<dynamic>? ?? const [];
    final rawGoals = json['goals'] as List<dynamic>? ?? const [];
    final rawLevel = json['sportLevel'] as String? ?? 'beginner';

    return UserProfile(
      id: json['id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      preferredSportIds: rawSports.map((e) => e.toString()).toList(),
      customSports: rawCustomSports.map((e) => e.toString()).toList(),
      goals: rawGoals
          .map(
            (e) => SportGoalType.values.where((g) => g.name == e.toString()),
          )
          .expand((matches) => matches)
          .toList(),
      personalGoalNote: json['personalGoalNote'] as String?,
      sportLevel: SportLevel.values.firstWhere(
        (value) => value.name == rawLevel,
        orElse: () => SportLevel.beginner,
      ),
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      preferences: json['preferences'] is Map<String, dynamic>
          ? UserPreferences.fromJson(
              json['preferences'] as Map<String, dynamic>,
            )
          : const UserPreferences(),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: json['updatedAt'] is String
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  final String id;
  final String firstName;
  final String lastName;
  final String displayName;
  final String email;
  final String? avatarUrl;

  /// Identifiants des sports suivis par l'utilisateur (référencés via `SportRegistry`).
  final List<String> preferredSportIds;

  /// Disciplines complémentaires saisies manuellement (option "Autres").
  final List<String> customSports;

  /// Objectifs sportifs personnels sélectionnés.
  final List<SportGoalType> goals;

  /// Note libre d'objectif personnel (ex: "Courir un 10 km sans m'arrêter").
  final String? personalGoalNote;

  /// Niveau sportif initial ou actuel.
  final SportLevel sportLevel;

  /// Indique si l'utilisateur a terminé le flux d'onboarding.
  final bool onboardingCompleted;

  final UserPreferences preferences;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Nom complet formaté à partir de [firstName] et [lastName], ou [displayName].
  String get fullName {
    final combined = '$firstName $lastName'.trim();
    return combined.isNotEmpty ? combined : displayName;
  }

  /// Initiales utilisées comme repli visuel pour la photo de profil.
  String get initials {
    final f = firstName.trim();
    final l = lastName.trim();
    if (f.isNotEmpty && l.isNotEmpty) {
      return '${f[0]}${l[0]}'.toUpperCase();
    }
    final parts = fullName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (parts.isNotEmpty) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'SX';
  }

  /// Contrat prêt pour l'initialisation du futur système XP.
  XpProfileCalibration get xpCalibration => XpProfileCalibration(
        sportLevel: sportLevel,
        weeklySessionTarget: preferences.weeklySessionTarget,
        minimumRestDaysPerWeek: preferences.minimumRestDaysPerWeek,
        trackedSportCount: preferredSportIds.length + customSports.length,
        calibrationFactor: sportLevel.xpCalibrationFactor,
      );

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'displayName': displayName,
      'email': email,
      'avatarUrl': avatarUrl,
      'preferredSportIds': preferredSportIds,
      'customSports': customSports,
      'goals': goals.map((g) => g.name).toList(),
      'personalGoalNote': personalGoalNote,
      'sportLevel': sportLevel.name,
      'onboardingCompleted': onboardingCompleted,
      'preferences': preferences.toJson(),
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt?.toUtc().toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? displayName,
    String? email,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    List<String>? preferredSportIds,
    List<String>? customSports,
    List<SportGoalType>? goals,
    String? personalGoalNote,
    bool clearPersonalGoalNote = false,
    SportLevel? sportLevel,
    bool? onboardingCompleted,
    UserPreferences? preferences,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final nextFirstName = firstName ?? this.firstName;
    final nextLastName = lastName ?? this.lastName;
    final nextCombined = '$nextFirstName $nextLastName'.trim();

    return UserProfile(
      id: id ?? this.id,
      firstName: nextFirstName,
      lastName: nextLastName,
      displayName: displayName ??
          (nextCombined.isNotEmpty ? nextCombined : this.displayName),
      email: email ?? this.email,
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      preferredSportIds: preferredSportIds ?? this.preferredSportIds,
      customSports: customSports ?? this.customSports,
      goals: goals ?? this.goals,
      personalGoalNote: clearPersonalGoalNote
          ? null
          : (personalGoalNote ?? this.personalGoalNote),
      sportLevel: sportLevel ?? this.sportLevel,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      preferences: preferences ?? this.preferences,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        firstName,
        lastName,
        displayName,
        email,
        avatarUrl,
        preferredSportIds,
        customSports,
        goals,
        personalGoalNote,
        sportLevel,
        onboardingCompleted,
        preferences,
        createdAt,
        updatedAt,
      ];
}

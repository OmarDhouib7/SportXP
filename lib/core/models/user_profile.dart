import 'package:equatable/equatable.dart';

/// Système d'unités préféré par l'utilisateur.
enum MeasurementSystem {
  metric,
  imperial,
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
    this.avatarUrl,
    this.preferredSportIds = const <String>[],
    this.preferences = const UserPreferences(),
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawSports = json['preferredSportIds'] as List<dynamic>? ?? const [];
    return UserProfile(
      id: json['id'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      preferredSportIds: rawSports.map((e) => e.toString()).toList(),
      preferences: json['preferences'] is Map<String, dynamic>
          ? UserPreferences.fromJson(
              json['preferences'] as Map<String, dynamic>,
            )
          : const UserPreferences(),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  final String id;
  final String displayName;
  final String email;
  final String? avatarUrl;

  /// Identifiants des sports suivis par l'utilisateur (référencés via `SportRegistry`).
  final List<String> preferredSportIds;

  final UserPreferences preferences;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'displayName': displayName,
      'email': email,
      'avatarUrl': avatarUrl,
      'preferredSportIds': preferredSportIds,
      'preferences': preferences.toJson(),
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? email,
    String? avatarUrl,
    List<String>? preferredSportIds,
    UserPreferences? preferences,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      preferredSportIds: preferredSportIds ?? this.preferredSportIds,
      preferences: preferences ?? this.preferences,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        displayName,
        email,
        avatarUrl,
        preferredSportIds,
        preferences,
        createdAt,
      ];
}

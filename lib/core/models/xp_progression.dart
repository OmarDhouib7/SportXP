import 'package:equatable/equatable.dart';

/// Origine d'attribution des points XP.
enum XpSource {
  session,
  consistencyBonus,
  personalBest,
  recoveryBalance,
}

/// Transaction unitaire d'expérience (XP) créditée à l'utilisateur.
class XpTransaction extends Equatable {
  const XpTransaction({
    required this.id,
    required this.amount,
    required this.source,
    required this.createdAt,
    this.sportId,
    this.sessionId,
    this.description,
  });

  factory XpTransaction.fromJson(Map<String, dynamic> json) {
    final rawSource = json['source'] as String? ?? 'session';
    return XpTransaction(
      id: json['id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      source: XpSource.values.firstWhere(
        (value) => value.name == rawSource,
        orElse: () => XpSource.session,
      ),
      sportId: json['sportId'] as String?,
      sessionId: json['sessionId'] as String?,
      description: json['description'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  final String id;
  final int amount;
  final XpSource source;
  final String? sportId;
  final String? sessionId;
  final String? description;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'amount': amount,
      'source': source.name,
      'sportId': sportId,
      'sessionId': sessionId,
      'description': description,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        amount,
        source,
        sportId,
        sessionId,
        description,
        createdAt,
      ];
}

/// Informations sur le palier/niveau courant de l'utilisateur.
class LevelInfo extends Equatable {
  const LevelInfo({
    required this.level,
    required this.title,
    required this.currentLevelMinXp,
    required this.nextLevelMinXp,
  });

  factory LevelInfo.fromJson(Map<String, dynamic> json) {
    return LevelInfo(
      level: (json['level'] as num?)?.toInt() ?? 1,
      title: json['title'] as String? ?? 'Débutant',
      currentLevelMinXp: (json['currentLevelMinXp'] as num?)?.toInt() ?? 0,
      nextLevelMinXp: (json['nextLevelMinXp'] as num?)?.toInt() ?? 100,
    );
  }

  final int level;
  final String title;
  final int currentLevelMinXp;
  final int nextLevelMinXp;

  /// Calcule le ratio de progression `[0.0, 1.0]` dans le niveau courant.
  double progressRatio(int totalXp) {
    final span = nextLevelMinXp - currentLevelMinXp;
    if (span <= 0) {
      return 1.0;
    }
    return ((totalXp - currentLevelMinXp) / span).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'level': level,
      'title': title,
      'currentLevelMinXp': currentLevelMinXp,
      'nextLevelMinXp': nextLevelMinXp,
    };
  }

  @override
  List<Object?> get props => <Object?>[
        level,
        title,
        currentLevelMinXp,
        nextLevelMinXp,
      ];
}

/// Vue globale de la progression XP d'un utilisateur (globale et par sport).
class UserProgression extends Equatable {
  const UserProgression({
    required this.totalXp,
    required this.levelInfo,
    this.xpBySport = const <String, int>{},
  });

  factory UserProgression.fromJson(Map<String, dynamic> json) {
    final rawBySport = json['xpBySport'] as Map<String, dynamic>? ?? const {};
    final parsedBySport = <String, int>{};
    for (final entry in rawBySport.entries) {
      if (entry.value is num) {
        parsedBySport[entry.key] = (entry.value as num).toInt();
      }
    }

    return UserProgression(
      totalXp: (json['totalXp'] as num?)?.toInt() ?? 0,
      levelInfo: json['levelInfo'] is Map<String, dynamic>
          ? LevelInfo.fromJson(json['levelInfo'] as Map<String, dynamic>)
          : const LevelInfo(
              level: 1,
              title: 'Débutant',
              currentLevelMinXp: 0,
              nextLevelMinXp: 100,
            ),
      xpBySport: parsedBySport,
    );
  }

  final int totalXp;
  final LevelInfo levelInfo;

  /// Répartition de l'XP accumulée par identifiant de sport.
  final Map<String, int> xpBySport;

  double get levelProgress => levelInfo.progressRatio(totalXp);

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'totalXp': totalXp,
      'levelInfo': levelInfo.toJson(),
      'xpBySport': xpBySport,
    };
  }

  @override
  List<Object?> get props => <Object?>[totalXp, levelInfo, xpBySport];
}

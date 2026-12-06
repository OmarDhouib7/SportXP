import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/models/xp_progression.dart';
import 'package:sport_xp/core/providers/auth_state_provider.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';
import 'package:sport_xp/core/xp/achievements.dart';

/// Notification de progression in-app (passage de niveau, badge, récupération).
class ProgressionNotificationItem extends Equatable {
  const ProgressionNotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.createdAt,
    this.isLevelUp = false,
    this.isBadge = false,
    this.isRecovery = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final DateTime createdAt;
  final bool isLevelUp;
  final bool isBadge;
  final bool isRecovery;

  @override
  List<Object?> get props => <Object?>[
        id,
        title,
        subtitle,
        createdAt,
        isLevelUp,
        isBadge,
        isRecovery,
      ];
}

/// Événement déclenché lorsqu'une séance entraîne un passage de niveau
/// ou un déblocage de badge.
class ProgressionCelebrationEvent extends Equatable {
  const ProgressionCelebrationEvent({
    required this.xpEarned,
    required this.previousLevel,
    required this.newLevel,
    required this.newlyUnlockedBadges,
    required this.isRecoverySession,
    this.capApplied = false,
  });

  final int xpEarned;
  final LevelInfo previousLevel;
  final LevelInfo newLevel;
  final List<AchievementDefinition> newlyUnlockedBadges;
  final bool isRecoverySession;
  final bool capApplied;

  bool get didLevelUp => newLevel.level > previousLevel.level;

  bool get hasHighlights => didLevelUp || newlyUnlockedBadges.isNotEmpty;

  @override
  List<Object?> get props => <Object?>[
        xpEarned,
        previousLevel,
        newLevel,
        newlyUnlockedBadges,
        isRecoverySession,
        capApplied,
      ];
}

/// État réactif des célébrations et notifications de progression.
class ProgressionFeedbackState extends Equatable {
  const ProgressionFeedbackState({
    this.pendingLevelUp,
    this.latestBanner,
    this.notifications = const <ProgressionNotificationItem>[],
  });

  final ProgressionCelebrationEvent? pendingLevelUp;
  final ProgressionNotificationItem? latestBanner;
  final List<ProgressionNotificationItem> notifications;

  ProgressionFeedbackState copyWith({
    ProgressionCelebrationEvent? pendingLevelUp,
    bool clearPendingLevelUp = false,
    ProgressionNotificationItem? latestBanner,
    bool clearLatestBanner = false,
    List<ProgressionNotificationItem>? notifications,
  }) {
    return ProgressionFeedbackState(
      pendingLevelUp:
          clearPendingLevelUp ? null : (pendingLevelUp ?? this.pendingLevelUp),
      latestBanner:
          clearLatestBanner ? null : (latestBanner ?? this.latestBanner),
      notifications: notifications ?? this.notifications,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        pendingLevelUp,
        latestBanner,
        notifications,
      ];
}

/// Détecte automatiquement les passages de niveau, badges débloqués et
/// jalons de récupération lors de l'enregistrement d'une séance.
class ProgressionFeedbackNotifier extends Notifier<ProgressionFeedbackState> {
  @override
  ProgressionFeedbackState build() {
    // Réinitialise les notifications lors du changement de session utilisateur.
    ref.watch(authStateProvider);
    return const ProgressionFeedbackState();
  }

  void onActivityRecorded({
    required List<ActivitySession> previousSessions,
    required List<ActivitySession> nextSessions,
    required ActivitySession recordedSession,
  }) {
    final xpEngine = ref.read(xpEngineProvider);
    final achievementEngine = ref.read(achievementEngineProvider);
    final registry = ref.read(sportRegistryProvider);
    final preferences =
        ref.read(userProfileProvider).asData?.value?.preferences ??
            const UserPreferences();

    final prevProgression = xpEngine.buildUserProgression(
      sessions: previousSessions,
    );
    final nextProgression = xpEngine.buildUserProgression(
      sessions: nextSessions,
    );

    final prevAchievements = achievementEngine.evaluate(
      sessions: previousSessions,
      registry: registry,
      preferences: preferences,
    );
    final nextAchievements = achievementEngine.evaluate(
      sessions: nextSessions,
      registry: registry,
      preferences: preferences,
    );

    final prevUnlockedIds = prevAchievements
        .where((a) => a.isUnlocked)
        .map((a) => a.definition.id)
        .toSet();

    final newlyUnlocked = nextAchievements
        .where(
          (a) => a.isUnlocked && !prevUnlockedIds.contains(a.definition.id),
        )
        .map((a) => a.definition)
        .toList(growable: false);

    final sportDef = registry.resolveOrFallback(recordedSession.sportId);
    final isRecovery = xpEngine.isRecoverySession(recordedSession, sportDef);
    final didLevelUp =
        nextProgression.levelInfo.level > prevProgression.levelInfo.level;

    final now = DateTime.now();
    final newNotifications = <ProgressionNotificationItem>[];

    if (didLevelUp) {
      newNotifications.add(
        ProgressionNotificationItem(
          id: 'lvl_${nextProgression.levelInfo.level}_${now.microsecondsSinceEpoch}',
          title:
              'Niveau ${nextProgression.levelInfo.level} atteint · ${nextProgression.levelInfo.title} !',
          subtitle:
              'Votre régularité vous a permis d’atteindre ${nextProgression.totalXp} XP.',
          icon: Icons.bolt_rounded,
          createdAt: now,
          isLevelUp: true,
        ),
      );
    }

    for (final badge in newlyUnlocked) {
      newNotifications.add(
        ProgressionNotificationItem(
          id: 'badge_${badge.id}_${now.microsecondsSinceEpoch}',
          title: 'Badge débloqué : ${badge.title}',
          subtitle: badge.description,
          icon: badge.icon,
          createdAt: now,
          isBadge: true,
        ),
      );
    }

    if (isRecovery && !didLevelUp && newlyUnlocked.isEmpty) {
      newNotifications.add(
        ProgressionNotificationItem(
          id: 'rec_${recordedSession.id}_${now.microsecondsSinceEpoch}',
          title: 'Récupération valorisée (+${recordedSession.xpEarned} XP)',
          subtitle:
              'Prendre soin de votre mobilité et récupération renforce votre régularité.',
          icon: Icons.self_improvement_rounded,
          createdAt: now,
          isRecovery: true,
        ),
      );
    }

    final event = ProgressionCelebrationEvent(
      xpEarned: recordedSession.xpEarned,
      previousLevel: prevProgression.levelInfo,
      newLevel: nextProgression.levelInfo,
      newlyUnlockedBadges: newlyUnlocked,
      isRecoverySession: isRecovery,
      capApplied: recordedSession.xpBreakdown?.capApplied ?? false,
    );

    final mergedNotifications = <ProgressionNotificationItem>[
      ...newNotifications,
      ...state.notifications,
    ].take(10).toList(growable: false);

    state = state.copyWith(
      pendingLevelUp: didLevelUp ? event : state.pendingLevelUp,
      latestBanner: newNotifications.isNotEmpty
          ? newNotifications.first
          : state.latestBanner,
      notifications: mergedNotifications,
    );
  }

  void consumeLevelUp() {
    state = state.copyWith(clearPendingLevelUp: true);
  }

  void dismissBanner() {
    state = state.copyWith(clearLatestBanner: true);
  }
}

final progressionFeedbackProvider =
    NotifierProvider<ProgressionFeedbackNotifier, ProgressionFeedbackState>(
  ProgressionFeedbackNotifier.new,
);

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/consistency_status.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/widgets/app_card.dart';

/// Carte dédiée au système de récupération SportXP :
/// valorise mobilité, stretching, récupération et repos actif sans
/// encourager le surentraînement.
class RecoveryGuidanceCard extends StatelessWidget {
  const RecoveryGuidanceCard({
    required this.consistency,
    required this.recoverySessionsCount,
    super.key,
  });

  final ConsistencyStatus consistency;
  final int recoverySessionsCount;

  static const List<({String label, String sessionType, IconData icon})>
      _recoveryOptions = <({String label, String sessionType, IconData icon})>[
    (
      label: 'Mobilité',
      sessionType: 'Mobilité articulaire',
      icon: Icons.accessibility_new_rounded,
    ),
    (
      label: 'Stretching',
      sessionType: 'Stretching',
      icon: Icons.self_improvement_rounded,
    ),
    (
      label: 'Récupération',
      sessionType: 'Récupération active',
      icon: Icons.spa_outlined,
    ),
    (
      label: 'Repos actif',
      sessionType: 'Repos actif',
      icon: Icons.directions_walk_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final isRestRecommended =
        consistency.balanceState == RecoveryBalanceState.restRecommended;

    final accent =
        isRestRecommended ? sportTheme.streakAccent : sportTheme.recoveryAccent;
    final background = isRestRecommended
        ? sportTheme.xpBackground
        : sportTheme.recoveryBackground;

    final message = isRestRecommended
        ? 'Vous avez été très actif cette semaine (${consistency.activeDaysThisWeek} j). '
            'Pour éviter le surmenage, privilégiez aujourd’hui une séance douce ou un jour de repos.'
        : 'La mobilité, le stretching, la récupération et le repos actif '
            'comptent aussi pour votre progression XP et renforcent votre régularité.';

    return AppCard(
      backgroundColor: background.withValues(alpha: 0.45),
      borderColor: accent.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.favorite_outline_rounded,
                color: accent,
                size: AppSpacing.iconLg,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  isRestRecommended
                      ? 'Récupération recommandée'
                      : 'Récupération & Bien-être',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                '$recoverySessionsCount séance${recoverySessionsCount > 1 ? 's' : ''}',
                style: theme.textTheme.labelMedium?.copyWith(color: accent),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(message, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _recoveryOptions
                .map(
                  (option) => ActionChip(
                    avatar: Icon(
                      option.icon,
                      size: AppSpacing.iconSm,
                      color: sportTheme.recoveryAccent,
                    ),
                    label: Text(option.label),
                    onPressed: () => context.pushNamed(
                      AppRoutes.addActivityName,
                      queryParameters: <String, String>{
                        'sportId': 'mobility',
                        'sessionType': option.sessionType,
                        'effort': PerceivedEffort.recovery.name,
                      },
                    ),
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/features/progression/presentation/providers/progression_feedback_provider.dart';

/// Bannière non-bloquante affichant une notification récente de progression
/// (badge débloqué, montée de niveau ou valorisation de récupération).
class ProgressionNotificationBanner extends StatelessWidget {
  const ProgressionNotificationBanner({
    required this.notification,
    required this.onDismiss,
    super.key,
    this.onTap,
  });

  final ProgressionNotificationItem notification;
  final VoidCallback onDismiss;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;

    final accent = notification.isRecovery
        ? sportTheme.recoveryAccent
        : notification.isLevelUp
            ? sportTheme.xpAccent
            : theme.colorScheme.primary;

    final background = notification.isRecovery
        ? sportTheme.recoveryBackground
        : notification.isLevelUp
            ? sportTheme.xpBackground
            : theme.colorScheme.primary.withValues(alpha: 0.08);

    return AppCard(
      onTap: onTap,
      backgroundColor: background,
      borderColor: accent.withValues(alpha: 0.35),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(
              notification.icon,
              color: accent,
              size: AppSpacing.iconMd,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  notification.title,
                  style: theme.textTheme.titleSmall?.copyWith(color: accent),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  notification.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            tooltip: 'Fermer',
            icon: Icon(
              Icons.close_rounded,
              size: AppSpacing.iconMd,
              color: sportTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

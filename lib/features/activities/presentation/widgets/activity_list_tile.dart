import 'package:flutter/material.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/sports/sport_definition.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/utils/formatters.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/sport_badge.dart';

/// Carte de synthèse d'une séance affichée dans l'historique ou le tableau de bord.
class ActivityListTile extends StatelessWidget {
  const ActivityListTile({
    required this.session,
    required this.sport,
    required this.onTap,
    super.key,
  });

  final ActivitySession session;
  final SportDefinition sport;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final title = session.customSportName ?? sport.name;
    final specificSummary = AppFormatters.activitySpecificSummary(session, sport);

    return AppCard(
      onTap: onTap,
      child: Row(
        children: <Widget>[
          SportIconBadge(sport: sport, size: 46),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${AppFormatters.dateTime(session.startedAt)} · '
                  '${AppFormatters.duration(session.duration)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  specificSummary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: sportTheme.xpBackground,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  '+${session.xpEarned} XP',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: sportTheme.xpAccent,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Icon(
                Icons.chevron_right_rounded,
                size: AppSpacing.iconMd,
                color: sportTheme.textMuted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

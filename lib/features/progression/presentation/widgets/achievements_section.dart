import 'package:flutter/material.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/utils/formatters.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/xp/achievements.dart';

/// Section affichant les badges et récompenses débloqués automatiquement.
class AchievementsSection extends StatelessWidget {
  const AchievementsSection({
    required this.achievements,
    super.key,
  });

  final List<AchievementProgress> achievements;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final unlockedCount = achievements.where((a) => a.isUnlocked).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text('Badges & Récompenses', style: theme.textTheme.titleMedium),
            Text(
              '$unlockedCount / ${achievements.length} débloqués',
              style: theme.textTheme.labelMedium?.copyWith(
                color: sportTheme.xpAccent,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ...achievements.map((item) {
          final def = item.definition;
          final accent = switch (def.category) {
            AchievementCategory.recovery => sportTheme.recoveryAccent,
            AchievementCategory.milestone => sportTheme.xpAccent,
            AchievementCategory.consistency => sportTheme.streakAccent,
            AchievementCategory.goal => theme.colorScheme.primary,
            AchievementCategory.diversity => theme.colorScheme.secondary,
          };

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              borderColor: item.isUnlocked
                  ? accent.withValues(alpha: 0.45)
                  : null,
              backgroundColor: item.isUnlocked
                  ? accent.withValues(alpha: 0.06)
                  : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: item.isUnlocked
                          ? accent.withValues(alpha: 0.16)
                          : sportTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(
                      def.icon,
                      color: item.isUnlocked ? accent : sportTheme.textMuted,
                      size: AppSpacing.iconLg,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                def.title,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            if (item.isUnlocked)
                              Icon(
                                Icons.verified_rounded,
                                size: AppSpacing.iconMd,
                                color: accent,
                              )
                            else
                              Text(
                                '${item.currentCount}/${def.targetCount}',
                                style: theme.textTheme.labelMedium,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          def.description,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (item.isUnlocked && item.unlockedAt != null)
                          Text(
                            'Débloqué le ${AppFormatters.shortDate(item.unlockedAt!)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: accent,
                            ),
                          )
                        else
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                            child: LinearProgressIndicator(
                              value: item.progressRatio,
                              minHeight: 6,
                              backgroundColor: sportTheme.surfaceElevated,
                              valueColor: AlwaysStoppedAnimation<Color>(accent),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/theme/app_typography.dart';

/// Badge affichant le niveau courant de l'utilisateur dans le Design System.
class LevelBadge extends StatelessWidget {
  const LevelBadge({
    required this.level,
    super.key,
    this.title,
  });

  final int level;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: sportTheme.xpBackground,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.bolt_rounded,
            size: AppSpacing.iconSm,
            color: sportTheme.xpAccent,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            title != null ? 'Niv. $level · $title' : 'Niveau $level',
            style: theme.textTheme.labelMedium?.copyWith(
              color: sportTheme.xpAccent,
            ),
          ),
        ],
      ),
    );
  }
}

/// Barre de progression XP animée et réutilisable.
class XpProgressBar extends StatelessWidget {
  const XpProgressBar({
    required this.progress,
    required this.currentXp,
    required this.nextLevelXp,
    super.key,
    this.height = 10,
  });

  /// Ratio normalisé compris entre `0.0` et `1.0`.
  final double progress;
  final int currentXp;
  final int nextLevelXp;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final clamped = progress.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              '$currentXp XP',
              style: AppTypography.metricNumber(
                context,
                fontSize: 16,
                color: sportTheme.xpAccent,
              ),
            ),
            Text(
              '$nextLevelXp XP',
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: SizedBox(
            height: height,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: clamped),
              duration: AppSpacing.animNormal,
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  backgroundColor: sportTheme.surfaceElevated,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    sportTheme.xpAccent,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

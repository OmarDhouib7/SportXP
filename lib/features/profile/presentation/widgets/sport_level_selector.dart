import 'package:flutter/material.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/widgets/app_card.dart';

/// Sélecteur réutilisable du niveau sportif de l'utilisateur.
class SportLevelSelector extends StatelessWidget {
  const SportLevelSelector({
    required this.selectedLevel,
    required this.onSelectLevel,
    super.key,
  });

  final SportLevel selectedLevel;
  final ValueChanged<SportLevel> onSelectLevel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: SportLevel.values.map((level) {
        final isSelected = level == selectedLevel;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: AppCard(
            onTap: () => onSelectLevel(level),
            borderColor: isSelected ? theme.colorScheme.primary : null,
            backgroundColor: isSelected
                ? theme.colorScheme.primary.withValues(alpha: 0.06)
                : null,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (isSelected
                            ? theme.colorScheme.primary
                            : sportTheme.xpAccent)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(
                    _iconForLevel(level),
                    color: isSelected
                        ? theme.colorScheme.primary
                        : sportTheme.xpAccent,
                    size: AppSpacing.iconMd,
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
                              level.label,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          Text(
                            '~${level.recommendedWeeklySessions} séances/sem.',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: sportTheme.recoveryAccent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        level.description,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : sportTheme.textMuted,
                ),
              ],
            ),
          ),
        );
      }).toList(growable: false),
    );
  }

  static IconData _iconForLevel(SportLevel level) {
    return switch (level) {
      SportLevel.beginner => Icons.spa_outlined,
      SportLevel.intermediate => Icons.trending_up_rounded,
      SportLevel.advanced => Icons.bolt_rounded,
      SportLevel.expert => Icons.military_tech_outlined,
    };
  }
}

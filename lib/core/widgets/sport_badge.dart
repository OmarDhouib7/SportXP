import 'package:flutter/material.dart';
import 'package:sport_xp/core/sports/sport_definition.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';

/// Pastille d'icône dynamique pilotée par un [SportDefinition].
///
/// Aucun `switch` sur les sports n'est nécessaire : chaque discipline
/// porte sa propre couleur et icône.
class SportIconBadge extends StatelessWidget {
  const SportIconBadge({
    required this.sport,
    super.key,
    this.size = 40,
  });

  final SportDefinition sport;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: sport.accentColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Icon(
        sport.icon,
        color: sport.accentColor,
        size: size * 0.55,
      ),
    );
  }
}

/// Puce interactive ou informative associée à une discipline sportive.
class SportChip extends StatelessWidget {
  const SportChip({
    required this.sport,
    super.key,
    this.selected = false,
    this.onTap,
  });

  final SportDefinition sport;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = selected
        ? sport.accentColor.withValues(alpha: 0.18)
        : theme.colorScheme.surfaceContainerHighest;
    final borderColor =
        selected ? sport.accentColor : theme.colorScheme.outline;
    final labelColor =
        selected ? sport.accentColor : theme.colorScheme.onSurface;

    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                sport.icon,
                size: AppSpacing.iconSm,
                color: sport.accentColor,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                sport.name,
                style: theme.textTheme.labelMedium?.copyWith(color: labelColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

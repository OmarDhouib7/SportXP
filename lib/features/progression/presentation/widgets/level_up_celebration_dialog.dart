import 'package:flutter/material.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/widgets/app_button.dart';
import 'package:sport_xp/core/widgets/xp_progress_bar.dart';
import 'package:sport_xp/features/progression/presentation/providers/progression_feedback_provider.dart';

/// Boîte de dialogue animée célébrant un passage au niveau suivant.
class LevelUpCelebrationDialog extends StatefulWidget {
  const LevelUpCelebrationDialog({
    required this.event,
    super.key,
  });

  final ProgressionCelebrationEvent event;

  @override
  State<LevelUpCelebrationDialog> createState() =>
      _LevelUpCelebrationDialogState();
}

class _LevelUpCelebrationDialogState extends State<LevelUpCelebrationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppSpacing.animSlow,
    )..forward();

    _scale = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final event = widget.event;

    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.85, end: 1.0).animate(_scale),
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: sportTheme.xpBackground,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: sportTheme.xpAccent.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.bolt_rounded,
                    size: 42,
                    color: sportTheme.xpAccent,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Niveau supérieur atteint !',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                LevelBadge(
                  level: event.newLevel.level,
                  title: event.newLevel.title,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Niveau ${event.previousLevel.level} → Niveau ${event.newLevel.level}\n'
                  'Votre régularité et vos efforts (+${event.xpEarned} XP) paient !',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                if (event.newlyUnlockedBadges.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: sportTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'Badge${event.newlyUnlockedBadges.length > 1 ? 's' : ''} débloqué${event.newlyUnlockedBadges.length > 1 ? 's' : ''}',
                          style: theme.textTheme.labelMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ...event.newlyUnlockedBadges.map(
                          (badge) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xs,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Icon(
                                  badge.icon,
                                  size: AppSpacing.iconSm,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Flexible(
                                  child: Text(
                                    badge.title,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Continuer',
                  isFullWidth: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Affiche la boîte de dialogue animée de passage de niveau.
Future<void> showLevelUpCelebrationDialog(
  BuildContext context,
  ProgressionCelebrationEvent event,
) {
  return showDialog<void>(
    context: context,
    builder: (_) => LevelUpCelebrationDialog(event: event),
  );
}

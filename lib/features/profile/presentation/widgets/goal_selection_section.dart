import 'package:flutter/material.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_text_field.dart';

/// Section réutilisable permettant de choisir ses objectifs sportifs
/// et son rythme hebdomadaire réaliste.
class GoalSelectionSection extends StatelessWidget {
  const GoalSelectionSection({
    required this.selectedGoals,
    required this.onToggleGoal,
    required this.weeklySessionTarget,
    required this.onWeeklyTargetChanged,
    super.key,
    this.noteController,
    this.errorText,
  });

  final Set<SportGoalType> selectedGoals;
  final ValueChanged<SportGoalType> onToggleGoal;
  final int weeklySessionTarget;
  final ValueChanged<int> onWeeklyTargetChanged;
  final TextEditingController? noteController;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final recommendedRest = (7 - weeklySessionTarget).clamp(1, 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ...SportGoalType.values.map((goal) {
          final isSelected = selectedGoals.contains(goal);
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              onTap: () => onToggleGoal(goal),
              borderColor: isSelected ? theme.colorScheme.primary : null,
              backgroundColor: isSelected
                  ? theme.colorScheme.primary.withValues(alpha: 0.06)
                  : null,
              child: Row(
                children: <Widget>[
                  Icon(
                    _iconForGoal(goal),
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(goal.label, style: theme.textTheme.titleSmall),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(goal.subtitle, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected
                        ? theme.colorScheme.primary
                        : sportTheme.textMuted,
                  ),
                ],
              ),
            ),
          );
        }),
        if (errorText != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(
            errorText!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Objectif hebdomadaire',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '$weeklySessionTarget séance${weeklySessionTarget > 1 ? 's' : ''} / semaine '
                '· $recommendedRest jour${recommendedRest > 1 ? 's' : ''} de récupération conseillés',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: sportTheme.recoveryAccent,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: List<Widget>.generate(7, (index) {
                  final target = index + 1;
                  final selected = target == weeklySessionTarget;
                  return ChoiceChip(
                    label: Text('$target'),
                    selected: selected,
                    onSelected: (_) => onWeeklyTargetChanged(target),
                  );
                }),
              ),
            ],
          ),
        ),
        if (noteController != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            controller: noteController,
            label: 'Objectif personnel (optionnel)',
            hintText: 'Ex: Courir 10 km en aisance ou 3 séances par semaine',
            prefixIcon: Icons.flag_outlined,
            maxLines: 2,
          ),
        ],
      ],
    );
  }

  static IconData _iconForGoal(SportGoalType goal) {
    return switch (goal) {
      SportGoalType.regularity => Icons.calendar_today_rounded,
      SportGoalType.endurance => Icons.air_rounded,
      SportGoalType.strength => Icons.fitness_center_rounded,
      SportGoalType.wellness => Icons.spa_outlined,
      SportGoalType.performance => Icons.emoji_events_outlined,
      SportGoalType.recovery => Icons.favorite_outline_rounded,
    };
  }
}

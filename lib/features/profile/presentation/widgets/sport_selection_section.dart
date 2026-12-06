import 'package:flutter/material.dart';
import 'package:sport_xp/core/sports/built_in_sports.dart';
import 'package:sport_xp/core/sports/sport_definition.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_text_field.dart';
import 'package:sport_xp/core/widgets/sport_badge.dart';

/// Section réutilisable de sélection des disciplines sportives pratiquées
/// (catalogue [SportRegistry] + ajout de sports personnalisés sous "Autres").
class SportSelectionSection extends StatefulWidget {
  const SportSelectionSection({
    required this.availableSports,
    required this.selectedSportIds,
    required this.customSports,
    required this.onToggleSport,
    required this.onAddCustomSport,
    required this.onRemoveCustomSport,
    super.key,
    this.errorText,
  });

  final List<SportDefinition> availableSports;
  final Set<String> selectedSportIds;
  final List<String> customSports;
  final ValueChanged<String> onToggleSport;
  final ValueChanged<String> onAddCustomSport;
  final ValueChanged<String> onRemoveCustomSport;
  final String? errorText;

  @override
  State<SportSelectionSection> createState() => _SportSelectionSectionState();
}

class _SportSelectionSectionState extends State<SportSelectionSection> {
  final TextEditingController _customController = TextEditingController();

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _handleAddCustom() {
    final value = _customController.text.trim();
    if (value.isEmpty) {
      return;
    }
    widget.onAddCustomSport(value);
    _customController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showCustomInput =
        widget.selectedSportIds.contains(BuiltInSports.other.id) ||
            widget.customSports.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: widget.availableSports
              .map(
                (sport) => SportChip(
                  sport: sport,
                  selected: widget.selectedSportIds.contains(sport.id),
                  onTap: () => widget.onToggleSport(sport.id),
                ),
              )
              .toList(growable: false),
        ),
        if (showCustomInput) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Préciser vos autres sports',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Ajoutez librement vos disciplines (ex: Tennis, Escalade, Randonnée).',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: AppTextField(
                        controller: _customController,
                        hintText: 'Nom du sport...',
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _handleAddCustom(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    IconButton.filled(
                      onPressed: _handleAddCustom,
                      tooltip: 'Ajouter',
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                if (widget.customSports.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: widget.customSports
                        .map(
                          (label) => InputChip(
                            label: Text(label),
                            onDeleted: () => widget.onRemoveCustomSport(label),
                          ),
                        )
                        .toList(growable: false),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (widget.errorText != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            widget.errorText!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}

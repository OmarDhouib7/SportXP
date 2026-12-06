import 'package:flutter/material.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/widgets/app_button.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_text_field.dart';

/// Éditeur structuré d'exercices pour les séances de musculation/renforcement.
class StrengthExercisesEditor extends StatelessWidget {
  const StrengthExercisesEditor({
    required this.exercises,
    required this.onChanged,
    super.key,
  });

  final List<StrengthExerciseEntry> exercises;
  final ValueChanged<List<StrengthExerciseEntry>> onChanged;

  Future<void> _openExerciseDialog(
    BuildContext context, {
    int? editIndex,
  }) async {
    final existing = editIndex != null ? exercises[editIndex] : null;
    final nameController = TextEditingController(text: existing?.name ?? '');
    final setsController = TextEditingController(
      text: (existing?.sets ?? 3).toString(),
    );
    final repsController = TextEditingController(
      text: (existing?.repetitions ?? 10).toString(),
    );
    final weightController = TextEditingController(
      text: existing?.weightKg != null ? existing!.weightKg.toString() : '',
    );
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<StrengthExerciseEntry>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            existing != null ? 'Modifier l’exercice' : 'Ajouter un exercice',
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AppTextField(
                    controller: nameController,
                    label: 'Exercice',
                    hintText: 'Ex: Développé couché, Squat...',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Indiquez le nom de l’exercice.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppTextField(
                          controller: setsController,
                          label: 'Séries',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final parsed = int.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed <= 0) {
                              return 'Min. 1';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: AppTextField(
                          controller: repsController,
                          label: 'Répétitions',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final parsed = int.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed <= 0) {
                              return 'Min. 1';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: weightController,
                    label: 'Charge (kg, optionnel)',
                    hintText: 'Laisser vide si poids du corps',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) {
                  return;
                }
                final parsedWeight = double.tryParse(
                  weightController.text.trim().replaceAll(',', '.'),
                );
                Navigator.of(dialogContext).pop(
                  StrengthExerciseEntry(
                    name: nameController.text.trim(),
                    sets: int.parse(setsController.text.trim()),
                    repetitions: int.parse(repsController.text.trim()),
                    weightKg:
                        parsedWeight != null && parsedWeight > 0 ? parsedWeight : null,
                  ),
                );
              },
              child: const Text('Valider'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    setsController.dispose();
    repsController.dispose();
    weightController.dispose();

    if (saved == null) {
      return;
    }

    final next = List<StrengthExerciseEntry>.from(exercises);
    if (editIndex != null) {
      next[editIndex] = saved;
    } else {
      next.add(saved);
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text('Exercices (${exercises.length})', style: theme.textTheme.titleSmall),
            AppButton(
              label: 'Ajouter',
              icon: Icons.add_rounded,
              size: AppButtonSize.small,
              variant: AppButtonVariant.outlined,
              onPressed: () => _openExerciseDialog(context),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (exercises.isEmpty)
          AppCard(
            child: Text(
              'Ajoutez vos exercices (séries et répétitions) pour un suivi précis.',
              style: theme.textTheme.bodyMedium,
            ),
          )
        else
          ...exercises.asMap().entries.map((entry) {
            final index = entry.key;
            final ex = entry.value;
            final weightLabel =
                ex.weightKg != null ? ' · ${ex.weightKg!.toStringAsFixed(ex.weightKg! % 1 == 0 ? 0 : 1)} kg' : '';
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                onTap: () => _openExerciseDialog(context, editIndex: index),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(ex.name, style: theme.textTheme.titleSmall),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            '${ex.sets} séries × ${ex.repetitions} reps$weightLabel',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Supprimer',
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () {
                        final next = List<StrengthExerciseEntry>.from(exercises)
                          ..removeAt(index);
                        onChanged(next);
                      },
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

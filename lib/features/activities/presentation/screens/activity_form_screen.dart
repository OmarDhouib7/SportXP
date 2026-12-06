import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';
import 'package:sport_xp/core/sports/sport_definition.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/utils/formatters.dart';
import 'package:sport_xp/core/widgets/app_button.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/app_text_field.dart';
import 'package:sport_xp/core/widgets/sport_badge.dart';
import 'package:sport_xp/features/activities/presentation/providers/activities_provider.dart';
import 'package:sport_xp/features/activities/presentation/widgets/strength_exercises_editor.dart';

/// Formulaire unifié d'ajout et de modification d'une séance multi-sport.
///
/// Les champs spécifiques (distance, exercices/séries/répétitions, type de yoga,
/// activité personnalisée ou métriques d'un futur sport) sont générés
/// dynamiquement à partir du [SportDefinition] sélectionné.
class ActivityFormScreen extends ConsumerStatefulWidget {
  const ActivityFormScreen({
    super.key,
    this.activityId,
    this.initialSportId,
    this.initialSessionType,
    this.initialEffort,
  });

  final String? activityId;
  final String? initialSportId;
  final String? initialSessionType;
  final PerceivedEffort? initialEffort;

  @override
  ConsumerState<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends ConsumerState<ActivityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _durationController = TextEditingController(text: '30');
  final _customSportController = TextEditingController();
  final _notesController = TextEditingController();
  final Map<String, TextEditingController> _metricControllers =
      <String, TextEditingController>{};

  late String _selectedSportId;
  late DateTime _selectedDateTime;
  PerceivedEffort _effort = PerceivedEffort.moderate;
  String? _selectedSessionType;
  List<StrengthExerciseEntry> _exercises = const <StrengthExerciseEntry>[];

  ActivitySession? _editingSession;
  bool _isSubmitting = false;
  bool _initialized = false;

  bool get _isEditMode => widget.activityId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    _initialized = true;

    final registry = ref.read(sportRegistryProvider);
    final existing = widget.activityId != null
        ? ref.read(activitiesProvider.notifier).findById(widget.activityId!)
        : null;

    if (existing != null) {
      _editingSession = existing;
      _selectedSportId = existing.sportId;
      _selectedDateTime = existing.startedAt.toLocal();
      _durationController.text = existing.duration.inMinutes.toString();
      _effort = existing.effort;
      _customSportController.text = existing.customSportName ?? '';
      _selectedSessionType = existing.sessionType;
      _exercises = existing.strengthExercises;
      _notesController.text = existing.notes ?? '';
      for (final entry in existing.metrics.entries) {
        _metricControllerFor(entry.key).text =
            entry.value % 1 == 0 ? entry.value.round().toString() : entry.value.toString();
      }
    } else {
      final profileSports =
          ref.read(userProfileProvider).asData?.value?.preferredSportIds ??
              const <String>[];
      final fallbackSport = profileSports.isNotEmpty
          ? profileSports.first
          : registry.activeSports.first.id;
      _selectedSportId = widget.initialSportId ?? fallbackSport;
      _selectedDateTime = DateTime.now();
      if (widget.initialEffort != null) {
        _effort = widget.initialEffort!;
      }

      final sportDef = registry.resolveOrFallback(_selectedSportId);
      if (widget.initialSessionType != null &&
          sportDef.sessionTypeOptions.contains(widget.initialSessionType)) {
        _selectedSessionType = widget.initialSessionType;
      } else if (sportDef.sessionTypeOptions.isNotEmpty) {
        _selectedSessionType = sportDef.sessionTypeOptions.first;
      }
    }
  }

  @override
  void dispose() {
    _durationController.dispose();
    _customSportController.dispose();
    _notesController.dispose();
    for (final controller in _metricControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _metricControllerFor(String metricId) {
    return _metricControllers.putIfAbsent(
      metricId,
      TextEditingController.new,
    );
  }

  void _onSportSelected(SportDefinition sport) {
    setState(() {
      _selectedSportId = sport.id;
      if (sport.sessionTypeOptions.isNotEmpty &&
          !sport.sessionTypeOptions.contains(_selectedSessionType)) {
        _selectedSessionType = sport.sessionTypeOptions.first;
      } else if (sport.sessionTypeOptions.isEmpty) {
        _selectedSessionType = null;
      }
    });
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (pickedDate == null || !mounted) {
      return;
    }

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (!mounted) {
      return;
    }

    setState(() {
      _selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? _selectedDateTime.hour,
        pickedTime?.minute ?? _selectedDateTime.minute,
      );
    });
  }

  ActivitySession _buildDraftSession(SportDefinition sport) {
    final durationMinutes = int.tryParse(_durationController.text.trim()) ?? 0;
    final metrics = <String, double>{};
    final metadata = <String, dynamic>{};

    if (sport.supportsStructuredExercises) {
      if (_exercises.isNotEmpty) {
        metadata[ActivitySession.metaExercises] =
            _exercises.map((e) => e.toJson()).toList(growable: false);
        metrics['sets'] =
            _exercises.fold<int>(0, (sum, e) => sum + e.sets).toDouble();
        metrics['repetitions'] = _exercises
            .fold<int>(0, (sum, e) => sum + e.totalRepetitions)
            .toDouble();
        final volume =
            _exercises.fold<double>(0, (sum, e) => sum + e.totalVolumeKg);
        if (volume > 0) {
          metrics['volume_kg'] = volume;
        }
      }
    } else {
      for (final metric in sport.metrics) {
        final raw =
            _metricControllerFor(metric.id).text.trim().replaceAll(',', '.');
        final parsed = double.tryParse(raw);
        if (parsed != null && parsed > 0) {
          metrics[metric.id] = parsed;
        }
      }
    }

    if (sport.sessionTypeOptions.isNotEmpty && _selectedSessionType != null) {
      metadata[ActivitySession.metaSessionType] = _selectedSessionType;
    }

    if (sport.allowsCustomSportName &&
        _customSportController.text.trim().isNotEmpty) {
      metadata[ActivitySession.metaCustomSportName] =
          _customSportController.text.trim();
    }

    final notesText = _notesController.text.trim();

    return ActivitySession(
      id: _editingSession?.id ?? '',
      userId: _editingSession?.userId ?? '',
      sportId: sport.id,
      startedAt: _selectedDateTime.toUtc(),
      duration: Duration(minutes: durationMinutes.clamp(0, 1440)),
      effort: _effort,
      metrics: metrics,
      metadata: metadata,
      notes: notesText.isEmpty ? null : notesText,
    );
  }

  Future<void> _submit(SportDefinition sport) async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSubmitting = true);
    final draft = _buildDraftSession(sport);
    final notifier = ref.read(activitiesProvider.notifier);

    final result = _isEditMode
        ? await notifier.updateActivity(draft)
        : await notifier.addActivity(draft);

    if (!mounted) {
      return;
    }
    setState(() => _isSubmitting = false);

    switch (result) {
      case Success<ActivitySession>(:final data):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode
                  ? 'Séance mise à jour (+${data.xpEarned} XP).'
                  : 'Séance enregistrée ! +${data.xpEarned} XP gagnés.',
            ),
          ),
        );
        context.pop(data);
      case FailureResult<ActivitySession>(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final registry = ref.watch(sportRegistryProvider);
    final sports = registry.activeSports;
    final selectedSport = registry.resolveOrFallback(_selectedSportId);
    final customSports =
        ref.watch(userProfileProvider).asData?.value?.customSports ??
            const <String>[];

    final previewDraft = _buildDraftSession(selectedSport);
    final previewXp =
        ref.read(activitiesProvider.notifier).previewXp(previewDraft);

    return AppScaffold(
      title: _isEditMode ? 'Modifier la séance' : 'Nouvelle séance',
      scrollable: true,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Discipline', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: sports
                  .map(
                    (sport) => SportChip(
                      sport: sport,
                      selected: sport.id == selectedSport.id,
                      onTap: () => _onSportSelected(sport),
                    ),
                  )
                  .toList(growable: false),
            ),
            if (selectedSport.allowsCustomSportName) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                controller: _customSportController,
                label: 'Nom de l’activité personnalisée',
                hintText: 'Ex: Escalade, Padel, Randonnée...',
                onChanged: (_) => setState(() {}),
                validator: (value) {
                  if (selectedSport.allowsCustomSportName &&
                      (value == null || value.trim().isEmpty)) {
                    return 'Précisez le nom de l’activité.';
                  }
                  return null;
                },
              ),
              if (customSports.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: customSports
                      .map(
                        (name) => ActionChip(
                          label: Text(name),
                          onPressed: () {
                            setState(() {
                              _customSportController.text = name;
                            });
                          },
                        ),
                      )
                      .toList(growable: false),
                ),
              ],
            ],
            const SizedBox(height: AppSpacing.xl),
            Text('Date et durée', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              onTap: _pickDateTime,
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.calendar_today_rounded,
                    color: theme.colorScheme.primary,
                    size: AppSpacing.iconMd,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      AppFormatters.dateTime(_selectedDateTime),
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                  Text(
                    'Modifier',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _durationController,
              label: 'Durée (minutes)',
              hintText: 'Ex: 45',
              keyboardType: TextInputType.number,
              prefixIcon: Icons.timer_outlined,
              onChanged: (_) => setState(() {}),
              validator: (value) {
                final parsed = int.tryParse(value?.trim() ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Entrez une durée positive en minutes.';
                }
                if (parsed > 720) {
                  return 'La durée ne peut pas dépasser 720 minutes.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              children: <int>[15, 30, 45, 60]
                  .map(
                    (minutes) => ChoiceChip(
                      label: Text('$minutes min'),
                      selected: _durationController.text.trim() == '$minutes',
                      onSelected: (_) {
                        setState(() {
                          _durationController.text = '$minutes';
                        });
                      },
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildSportSpecificSection(context, selectedSport),
            const SizedBox(height: AppSpacing.xl),
            Text('Effort perçu', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: PerceivedEffort.values
                  .map(
                    (level) => ChoiceChip(
                      label: Text(level.label),
                      selected: _effort == level,
                      onSelected: (_) => setState(() => _effort = level),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _notesController,
              label: 'Notes (optionnel)',
              hintText: 'Sensations, météo, objectifs atteints...',
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppCard(
              backgroundColor: sportTheme.xpBackground,
              borderColor: sportTheme.xpAccent.withValues(alpha: 0.35),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.bolt_rounded,
                    color: sportTheme.xpAccent,
                    size: AppSpacing.iconLg,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Estimation XP : +${previewXp.totalXp} XP',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: sportTheme.xpAccent,
                          ),
                        ),
                        if (previewXp.reasons.isNotEmpty)
                          Text(
                            previewXp.reasons.join(' · '),
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: _isEditMode
                  ? 'Enregistrer les modifications'
                  : 'Enregistrer la séance',
              isLoading: _isSubmitting,
              isFullWidth: true,
              onPressed: () => _submit(selectedSport),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _buildSportSpecificSection(
    BuildContext context,
    SportDefinition sport,
  ) {
    final theme = Theme.of(context);

    if (sport.supportsStructuredExercises) {
      return StrengthExercisesEditor(
        exercises: _exercises,
        onChanged: (next) => setState(() => _exercises = next),
      );
    }

    if (sport.sessionTypeOptions.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Type de séance', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: sport.sessionTypeOptions
                .map(
                  (option) => ChoiceChip(
                    label: Text(option),
                    selected: _selectedSessionType == option,
                    onSelected: (_) =>
                        setState(() => _selectedSessionType = option),
                  ),
                )
                .toList(growable: false),
          ),
        ],
      );
    }

    if (sport.metrics.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Données de la séance', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        ...sport.metrics.map(
          (metric) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: AppTextField(
              controller: _metricControllerFor(metric.id),
              label: '${metric.label} (${metric.unitSymbol})',
              hintText: metric.allowsDecimal ? 'Ex: 5.5' : 'Ex: 1000',
              keyboardType: TextInputType.numberWithOptions(
                decimal: metric.allowsDecimal,
              ),
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return null;
                }
                final parsed = double.tryParse(trimmed.replaceAll(',', '.'));
                if (parsed == null || parsed < metric.minValue) {
                  return 'Valeur invalide (min. ${metric.minValue}).';
                }
                return null;
              },
            ),
          ),
        ),
      ],
    );
  }
}

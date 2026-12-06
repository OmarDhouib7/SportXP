import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/validation/form_validators.dart';
import 'package:sport_xp/core/widgets/app_button.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_loading_view.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/app_text_field.dart';
import 'package:sport_xp/features/auth/presentation/widgets/auth_feedback_banner.dart';
import 'package:sport_xp/features/profile/presentation/widgets/goal_selection_section.dart';
import 'package:sport_xp/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:sport_xp/features/profile/presentation/widgets/sport_level_selector.dart';
import 'package:sport_xp/features/profile/presentation/widgets/sport_selection_section.dart';

/// Écran de modification complète du profil utilisateur.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _avatarUrlController = TextEditingController();
  final TextEditingController _goalNoteController = TextEditingController();

  bool _initialized = false;
  bool _isSaving = false;
  bool _hasAttemptedSubmit = false;
  String? _avatarUrl;
  Set<String> _selectedSportIds = <String>{};
  List<String> _customSports = <String>[];
  Set<SportGoalType> _selectedGoals = <SportGoalType>{};
  SportLevel _selectedLevel = SportLevel.beginner;
  int _weeklySessionTarget = 3;

  String? _sportsError;
  String? _goalsError;
  AppFailure? _saveFailure;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _avatarUrlController.dispose();
    _goalNoteController.dispose();
    super.dispose();
  }

  void _initFromProfile(UserProfile user) {
    if (_initialized) {
      return;
    }
    _initialized = true;
    final nameParts = user.fullName.split(RegExp(r'\s+'));
    _firstNameController.text = user.firstName.isNotEmpty
        ? user.firstName
        : (nameParts.isNotEmpty ? nameParts.first : '');
    _lastNameController.text = user.lastName.isNotEmpty
        ? user.lastName
        : (nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '');
    _emailController.text = user.email;
    _avatarUrl = user.avatarUrl;
    if (user.avatarUrl != null && !user.avatarUrl!.startsWith('preset:')) {
      _avatarUrlController.text = user.avatarUrl!;
    }
    _goalNoteController.text = user.personalGoalNote ?? '';
    _selectedSportIds = Set<String>.from(user.preferredSportIds);
    _customSports = List<String>.from(user.customSports);
    _selectedGoals = Set<SportGoalType>.from(user.goals);
    _selectedLevel = user.sportLevel;
    _weeklySessionTarget = user.preferences.weeklySessionTarget;
  }

  Future<void> _openAvatarPicker() async {
    final tempUrlController = TextEditingController(
      text: (_avatarUrl != null && !_avatarUrl!.startsWith('preset:'))
          ? _avatarUrl!
          : '',
    );
    String? urlError;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            final theme = Theme.of(sheetContext);
            return Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.pageHorizontal,
                right: AppSpacing.pageHorizontal,
                top: AppSpacing.xl,
                bottom: MediaQuery.viewInsetsOf(sheetContext).bottom +
                    AppSpacing.xl,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Photo de profil',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Choisissez un avatar sportif ou renseignez une URL d’image.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      children: AvatarPreset.all.map((preset) {
                        final selected = _avatarUrl == preset.storageValue;
                        return ChoiceChip(
                          avatar: Icon(
                            preset.icon,
                            size: AppSpacing.iconSm,
                            color: preset.color,
                          ),
                          label: Text(preset.label),
                          selected: selected,
                          onSelected: (_) {
                            setState(() => _avatarUrl = preset.storageValue);
                            Navigator.of(sheetContext).pop();
                          },
                        );
                      }).toList(growable: false),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      controller: tempUrlController,
                      label: 'URL de photo (optionnel)',
                      hintText: 'https://exemple.com/avatar.jpg',
                      prefixIcon: Icons.link_rounded,
                      keyboardType: TextInputType.url,
                    ),
                    if (urlError != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        urlError!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppButton(
                            label: 'Initiales',
                            variant: AppButtonVariant.outlined,
                            onPressed: () {
                              setState(() => _avatarUrl = null);
                              Navigator.of(sheetContext).pop();
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppButton(
                            label: 'Appliquer l’URL',
                            onPressed: () {
                              final candidate = tempUrlController.text.trim();
                              final validation =
                                  FormValidators.optionalImageUrl(candidate);
                              if (validation != null || candidate.isEmpty) {
                                setModalState(() {
                                  urlError = validation ??
                                      'Entrez une URL valide commençant par http:// ou https://.';
                                });
                                return;
                              }
                              setState(() => _avatarUrl = candidate);
                              Navigator.of(sheetContext).pop();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    tempUrlController.dispose();
  }

  Future<void> _save(UserProfile currentProfile) async {
    setState(() {
      _hasAttemptedSubmit = true;
      _sportsError = null;
      _goalsError = null;
      _saveFailure = null;
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    final hasSports = _selectedSportIds.isNotEmpty || _customSports.isNotEmpty;
    final hasGoals = _selectedGoals.isNotEmpty;

    if (!hasSports) {
      setState(() {
        _sportsError = 'Sélectionnez au moins un sport favori.';
      });
    }
    if (!hasGoals) {
      setState(() {
        _goalsError = 'Sélectionnez au moins un objectif personnel.';
      });
    }

    if (!formValid || !hasSports || !hasGoals) {
      return;
    }

    setState(() => _isSaving = true);

    final updatedPrefs = currentProfile.preferences.copyWith(
      weeklySessionTarget: _weeklySessionTarget,
      minimumRestDaysPerWeek: (7 - _weeklySessionTarget).clamp(1, 3),
    );
    final trimmedNote = _goalNoteController.text.trim();

    final result = await ref.read(userProfileProvider.notifier).updateProfile(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          email: _emailController.text.trim(),
          avatarUrl: _avatarUrl,
          clearAvatarUrl: _avatarUrl == null || _avatarUrl!.isEmpty,
          preferredSportIds: _selectedSportIds.toList(growable: false),
          customSports: List<String>.unmodifiable(_customSports),
          goals: _selectedGoals.toList(growable: false),
          personalGoalNote: trimmedNote,
          clearPersonalGoalNote: trimmedNote.isEmpty,
          sportLevel: _selectedLevel,
          preferences: updatedPrefs,
        );

    if (!mounted) {
      return;
    }

    setState(() => _isSaving = false);

    switch (result) {
      case Success<UserProfile>():
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour avec succès.')),
        );
        if (context.canPop()) {
          context.pop();
        } else {
          context.goNamed(AppRoutes.profileName);
        }
      case FailureResult<UserProfile>(:final failure):
        setState(() => _saveFailure = failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);
    final currentUser = profileAsync.asData?.value;
    final sports = ref.watch(sportRegistryProvider).activeSports;
    final theme = Theme.of(context);

    if (currentUser == null) {
      return const AppScaffold(
        title: 'Modifier le profil',
        body: AppLoadingView(message: 'Chargement du profil...'),
      );
    }

    _initFromProfile(currentUser);

    return AppScaffold(
      title: 'Modifier le profil',
      scrollable: true,
      body: Form(
        key: _formKey,
        autovalidateMode: _hasAttemptedSubmit
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (_saveFailure != null) ...<Widget>[
              AuthFeedbackBanner.fromFailure(_saveFailure!),
              const SizedBox(height: AppSpacing.lg),
            ],
            AppCard(
              child: Column(
                children: <Widget>[
                  ProfileAvatar(
                    initials: currentUser.initials,
                    avatarUrl: _avatarUrl,
                    radius: 40,
                    onTap: _isSaving ? null : _openAvatarPicker,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    onPressed: _isSaving ? null : _openAvatarPicker,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Changer la photo de profil'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Identité', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: AppTextField(
                    controller: _firstNameController,
                    label: 'Prénom',
                    prefixIcon: Icons.person_outline_rounded,
                    textInputAction: TextInputAction.next,
                    enabled: !_isSaving,
                    validator: (v) =>
                        FormValidators.name(v, fieldLabel: 'Le prénom'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    controller: _lastNameController,
                    label: 'Nom',
                    textInputAction: TextInputAction.next,
                    enabled: !_isSaving,
                    validator: (v) =>
                        FormValidators.name(v, fieldLabel: 'Le nom'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _emailController,
              label: 'Email',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: !_isSaving,
              validator: FormValidators.email,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Sports favoris', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            SportSelectionSection(
              availableSports: sports,
              selectedSportIds: _selectedSportIds,
              customSports: _customSports,
              errorText: _sportsError,
              onToggleSport: (sportId) {
                setState(() {
                  _sportsError = null;
                  if (_selectedSportIds.contains(sportId)) {
                    _selectedSportIds.remove(sportId);
                  } else {
                    _selectedSportIds.add(sportId);
                  }
                });
              },
              onAddCustomSport: (label) {
                final normalized = label.trim();
                if (normalized.isEmpty) {
                  return;
                }
                final exists = _customSports.any(
                  (item) => item.toLowerCase() == normalized.toLowerCase(),
                );
                if (!exists) {
                  setState(() {
                    _sportsError = null;
                    _customSports.add(normalized);
                    _selectedSportIds.add('other');
                  });
                }
              },
              onRemoveCustomSport: (label) {
                setState(() => _customSports.remove(label));
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Objectifs personnels', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            GoalSelectionSection(
              selectedGoals: _selectedGoals,
              weeklySessionTarget: _weeklySessionTarget,
              noteController: _goalNoteController,
              errorText: _goalsError,
              onToggleGoal: (goal) {
                setState(() {
                  _goalsError = null;
                  if (_selectedGoals.contains(goal)) {
                    _selectedGoals.remove(goal);
                  } else {
                    _selectedGoals.add(goal);
                  }
                });
              },
              onWeeklyTargetChanged: (value) {
                setState(() => _weeklySessionTarget = value);
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Niveau sportif', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            SportLevelSelector(
              selectedLevel: _selectedLevel,
              onSelectLevel: (level) {
                setState(() => _selectedLevel = level);
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Enregistrer les modifications',
              isFullWidth: true,
              size: AppButtonSize.large,
              isLoading: _isSaving,
              onPressed: () => _save(currentUser),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

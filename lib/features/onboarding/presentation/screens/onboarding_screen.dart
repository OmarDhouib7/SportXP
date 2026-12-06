import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/providers/auth_state_provider.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/widgets/app_button.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/features/auth/presentation/widgets/auth_feedback_banner.dart';
import 'package:sport_xp/features/profile/presentation/widgets/goal_selection_section.dart';
import 'package:sport_xp/features/profile/presentation/widgets/sport_level_selector.dart';
import 'package:sport_xp/features/profile/presentation/widgets/sport_selection_section.dart';

/// Parcours d'onboarding guidé en 4 étapes :
/// 1. Présentation de l'application
/// 2. Choix des sports pratiqués
/// 3. Définition des objectifs sportifs
/// 4. Sélection du niveau sportif initial
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _totalSteps = 4;

  final PageController _pageController = PageController();
  final TextEditingController _goalNoteController = TextEditingController();

  int _currentStep = 0;
  final Set<String> _selectedSportIds = <String>{'running'};
  final List<String> _customSports = <String>[];
  final Set<SportGoalType> _selectedGoals = <SportGoalType>{
    SportGoalType.regularity,
  };
  SportLevel _selectedLevel = SportLevel.beginner;
  int _weeklySessionTarget = 3;
  bool _hasCustomWeeklyTarget = false;

  String? _stepValidationError;
  AppFailure? _submitFailure;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _pageController.dispose();
    _goalNoteController.dispose();
    super.dispose();
  }

  void _toggleSport(String sportId) {
    setState(() {
      _stepValidationError = null;
      if (_selectedSportIds.contains(sportId)) {
        _selectedSportIds.remove(sportId);
      } else {
        _selectedSportIds.add(sportId);
      }
    });
  }

  void _addCustomSport(String label) {
    final normalized = label.trim();
    if (normalized.isEmpty) {
      return;
    }
    final alreadyAdded = _customSports.any(
      (item) => item.toLowerCase() == normalized.toLowerCase(),
    );
    if (alreadyAdded) {
      return;
    }
    setState(() {
      _stepValidationError = null;
      _customSports.add(normalized);
      _selectedSportIds.add('other');
    });
  }

  void _removeCustomSport(String label) {
    setState(() {
      _customSports.remove(label);
    });
  }

  void _toggleGoal(SportGoalType goal) {
    setState(() {
      _stepValidationError = null;
      if (_selectedGoals.contains(goal)) {
        _selectedGoals.remove(goal);
      } else {
        _selectedGoals.add(goal);
      }
    });
  }

  void _selectLevel(SportLevel level) {
    setState(() {
      _selectedLevel = level;
      if (!_hasCustomWeeklyTarget) {
        _weeklySessionTarget = level.recommendedWeeklySessions;
      }
    });
  }

  bool _validateCurrentStep() {
    if (_currentStep == 1 &&
        _selectedSportIds.isEmpty &&
        _customSports.isEmpty) {
      setState(() {
        _stepValidationError =
            'Sélectionnez au moins un sport pour personnaliser votre espace.';
      });
      return false;
    }
    if (_currentStep == 2 && _selectedGoals.isEmpty) {
      setState(() {
        _stepValidationError =
            'Choisissez au moins un objectif sportif pour continuer.';
      });
      return false;
    }
    return true;
  }

  Future<void> _goNext() async {
    if (!_validateCurrentStep()) {
      return;
    }

    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _stepValidationError = null;
        _submitFailure = null;
        _currentStep += 1;
      });
      await _pageController.animateToPage(
        _currentStep,
        duration: AppSpacing.animNormal,
        curve: Curves.easeOutCubic,
      );
    } else {
      await _finishOnboarding();
    }
  }

  Future<void> _goBack() async {
    if (_currentStep <= 0) {
      return;
    }
    setState(() {
      _stepValidationError = null;
      _submitFailure = null;
      _currentStep -= 1;
    });
    await _pageController.animateToPage(
      _currentStep,
      duration: AppSpacing.animNormal,
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finishOnboarding() async {
    setState(() {
      _isSubmitting = true;
      _submitFailure = null;
    });

    final result =
        await ref.read(userProfileProvider.notifier).completeOnboarding(
              preferredSportIds: _selectedSportIds.toList(growable: false),
              customSports: List<String>.unmodifiable(_customSports),
              goals: _selectedGoals.toList(growable: false),
              sportLevel: _selectedLevel,
              weeklySessionTarget: _weeklySessionTarget,
              personalGoalNote: _goalNoteController.text.trim(),
            );

    if (!mounted) {
      return;
    }

    setState(() => _isSubmitting = false);

    if (result case FailureResult<UserProfile>(:final failure)) {
      setState(() => _submitFailure = failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final profile = ref.watch(userProfileProvider).asData?.value;
    final sports = ref.watch(sportRegistryProvider).activeSports;
    final firstName = profile?.firstName.isNotEmpty == true
        ? profile!.firstName
        : profile?.fullName;

    return AppScaffold(
      title: 'Configuration',
      actions: <Widget>[
        TextButton(
          onPressed: _isSubmitting
              ? null
              : () => ref.read(authStateProvider.notifier).signOut(),
          child: const Text('Quitter'),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Étape ${_currentStep + 1} sur $_totalSteps',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              Text(
                _stepLabel(_currentStep),
                style: theme.textTheme.labelMedium,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: LinearProgressIndicator(
              value: (_currentStep + 1) / _totalSteps,
              minHeight: 8,
              backgroundColor: sportTheme.surfaceElevated,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_submitFailure != null) ...<Widget>[
            AuthFeedbackBanner.fromFailure(_submitFailure!),
            const SizedBox(height: AppSpacing.md),
          ],
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: <Widget>[
                _PresentationStep(firstName: firstName),
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Quels sports pratiquez-vous ?',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Sélectionnez une ou plusieurs disciplines pour adapter votre tableau de bord et vos futurs gains XP.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SportSelectionSection(
                        availableSports: sports,
                        selectedSportIds: _selectedSportIds,
                        customSports: _customSports,
                        onToggleSport: _toggleSport,
                        onAddCustomSport: _addCustomSport,
                        onRemoveCustomSport: _removeCustomSport,
                        errorText: _currentStep == 1 ? _stepValidationError : null,
                      ),
                    ],
                  ),
                ),
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Vos objectifs sportifs',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Définissez ce qui vous motive et un rythme hebdomadaire tenable sur la durée.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      GoalSelectionSection(
                        selectedGoals: _selectedGoals,
                        onToggleGoal: _toggleGoal,
                        weeklySessionTarget: _weeklySessionTarget,
                        onWeeklyTargetChanged: (value) {
                          setState(() {
                            _hasCustomWeeklyTarget = true;
                            _weeklySessionTarget = value;
                          });
                        },
                        noteController: _goalNoteController,
                        errorText: _currentStep == 2 ? _stepValidationError : null,
                      ),
                    ],
                  ),
                ),
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Votre niveau sportif actuel',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Ce repère permet d’ajuster vos objectifs initiaux et préparera votre profil pour le système XP.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SportLevelSelector(
                        selectedLevel: _selectedLevel,
                        onSelectLevel: _selectLevel,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              if (_currentStep > 0) ...<Widget>[
                Expanded(
                  child: AppButton(
                    label: 'Précédent',
                    variant: AppButtonVariant.outlined,
                    onPressed: _isSubmitting ? null : _goBack,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                flex: 2,
                child: AppButton(
                  label: _currentStep == _totalSteps - 1
                      ? 'Terminer'
                      : 'Continuer',
                  isLoading: _isSubmitting,
                  onPressed: _goNext,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _stepLabel(int index) {
    return switch (index) {
      0 => 'Présentation',
      1 => 'Sports',
      2 => 'Objectifs',
      3 => 'Niveau',
      _ => '',
    };
  }
}

class _PresentationStep extends StatelessWidget {
  const _PresentationStep({this.firstName});

  final String? firstName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final greeting = firstName != null && firstName!.isNotEmpty
        ? 'Bienvenue, $firstName !'
        : 'Bienvenue dans SportXP !';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(greeting, style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Prenons 1 minute pour configurer votre profil sportif.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          _OnboardingFeatureCard(
            icon: Icons.bolt_rounded,
            accentColor: sportTheme.xpAccent,
            title: 'Chaque séance vous rapporte de l’XP',
            description:
                'Peu importe votre discipline, la durée, l’intensité et votre régularité font progresser votre niveau.',
          ),
          const SizedBox(height: AppSpacing.md),
          _OnboardingFeatureCard(
            icon: Icons.directions_bike_rounded,
            accentColor: theme.colorScheme.primary,
            title: 'Toutes vos pratiques réunies',
            description:
                'Course à pied, musculation, natation, vélo, yoga ou autres sports : tout est centralisé au même endroit.',
          ),
          const SizedBox(height: AppSpacing.md),
          _OnboardingFeatureCard(
            icon: Icons.favorite_outline_rounded,
            accentColor: sportTheme.recoveryAccent,
            title: 'Progresser sans surmenage',
            description:
                'SportXP valorise la constance et les jours de récupération pour une pratique saine sur le long terme.',
          ),
        ],
      ),
    );
  }
}

class _OnboardingFeatureCard extends StatelessWidget {
  const _OnboardingFeatureCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(icon, color: accentColor, size: AppSpacing.iconLg),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(description, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

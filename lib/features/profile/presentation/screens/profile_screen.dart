import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/providers/auth_state_provider.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/theme_mode_provider.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/widgets/app_button.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_empty_view.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/async_value_widget.dart';
import 'package:sport_xp/core/widgets/sport_badge.dart';
import 'package:sport_xp/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:sport_xp/features/progression/presentation/providers/progression_provider.dart';

/// Écran Profil utilisateur affichant identité, sports favoris, objectifs,
/// niveau sportif, apparence et déconnexion.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text(
          'Votre session sera fermée sur cet appareil. Vous pourrez vous reconnecter à tout moment avec votre email.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Se déconnecter',
              style: TextStyle(color: Theme.of(dialogContext).colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (shouldSignOut == true) {
      await ref.read(authStateProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(userProfileProvider);
    final currentMode = ref.watch(themeModeProvider);
    final sportRegistry = ref.watch(sportRegistryProvider);
    final progression = ref.watch(userProgressionProvider).asData?.value;
    final achievements = ref.watch(achievementsProvider).asData?.value;
    final streak = ref.watch(streakStatusProvider).asData?.value;
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;

    return AppScaffold(
      title: 'Profil',
      scrollable: true,
      actions: <Widget>[
        IconButton(
          onPressed: () => context.pushNamed(AppRoutes.editProfileName),
          tooltip: 'Modifier le profil',
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
      body: AsyncValueWidget<UserProfile?>(
        value: profileState,
        onRetry: () => ref.read(userProfileProvider.notifier).loadProfile(),
        isEmpty: (profile) => profile == null,
        emptyBuilder: () => AppEmptyView(
          icon: Icons.person_outline_rounded,
          title: 'Profil indisponible',
          subtitle: 'Impossible de retrouver les informations de votre compte.',
          actionLabel: 'Recharger',
          onAction: () => ref.read(userProfileProvider.notifier).loadProfile(),
        ),
        data: (profile) {
          final user = profile!;
          final sports = user.preferredSportIds
              .map(sportRegistry.resolveOrFallback)
              .toList(growable: false);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppCard(
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        ProfileAvatar(
                          initials: user.initials,
                          avatarUrl: user.avatarUrl,
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                user.fullName,
                                style: theme.textTheme.headlineSmall,
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                user.email,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: sportTheme.xpBackground,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusPill,
                                  ),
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
                                      'Niveau sportif : ${user.sportLevel.label}',
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: sportTheme.xpAccent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Modifier mes informations',
                      icon: Icons.edit_outlined,
                      variant: AppButtonVariant.outlined,
                      isFullWidth: true,
                      onPressed: () =>
                          context.pushNamed(AppRoutes.editProfileName),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (progression != null) ...<Widget>[
                AppCard(
                  onTap: () => context.goNamed(AppRoutes.progressionName),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Progression & Succès',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Niveau ${progression.levelInfo.level} (${progression.levelInfo.title}) · '
                              '${progression.totalXp} XP · '
                              '${achievements?.where((a) => a.isUnlocked).length ?? 0}/'
                              '${achievements?.length ?? 6} badges · '
                              'Série ${streak?.currentDayStreak ?? 0} j',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: sportTheme.textMuted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Sports favoris',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (sports.isEmpty && user.customSports.isEmpty)
                      Text(
                        'Aucun sport favori sélectionné.',
                        style: theme.textTheme.bodyMedium,
                      )
                    else
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: <Widget>[
                          ...sports.map((sport) => SportChip(sport: sport)),
                          ...user.customSports.map(
                            (label) => Chip(
                              avatar: const Icon(
                                Icons.sports_rounded,
                                size: AppSpacing.iconSm,
                              ),
                              label: Text(label),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Objectifs personnels',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Rythme cible : ${user.preferences.weeklySessionTarget} séance'
                      '${user.preferences.weeklySessionTarget > 1 ? 's' : ''} / semaine '
                      '· ${user.preferences.minimumRestDaysPerWeek} jour'
                      '${user.preferences.minimumRestDaysPerWeek > 1 ? 's' : ''} de récupération',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: sportTheme.recoveryAccent,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (user.goals.isEmpty)
                      Text(
                        'Aucun objectif défini.',
                        style: theme.textTheme.bodyMedium,
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: user.goals
                            .map(
                              (goal) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: AppSpacing.iconMd,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Text(
                                        goal.label,
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(growable: false),
                      ),
                    if (user.personalGoalNote != null &&
                        user.personalGoalNote!.isNotEmpty) ...<Widget>[
                      const Divider(height: AppSpacing.xl),
                      Text(
                        'Cap personnel',
                        style: theme.textTheme.labelMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        user.personalGoalNote!,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Apparence', style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    SegmentedButton<ThemeMode>(
                      selected: <ThemeMode>{currentMode},
                      onSelectionChanged: (selection) {
                        ref
                            .read(themeModeProvider.notifier)
                            .setThemeMode(selection.first);
                      },
                      segments: const <ButtonSegment<ThemeMode>>[
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          label: Text('Système'),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          label: Text('Clair'),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          label: Text('Sombre'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Se déconnecter',
                icon: Icons.logout_rounded,
                variant: AppButtonVariant.destructive,
                isFullWidth: true,
                onPressed: () => _confirmSignOut(context, ref),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          );
        },
      ),
    );
  }
}

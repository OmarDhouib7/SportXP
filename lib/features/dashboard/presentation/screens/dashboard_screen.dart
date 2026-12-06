import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/models/xp_progression.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/widgets/app_button.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/sport_badge.dart';
import 'package:sport_xp/core/widgets/xp_progress_bar.dart';
import 'package:sport_xp/features/activities/presentation/widgets/activity_list_tile.dart';
import 'package:sport_xp/features/progression/presentation/providers/progression_provider.dart';

/// Tableau de bord principal affichant le niveau XP en direct,
/// l'objectif hebdomadaire, les sports suivis et les dernières séances.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final registry = ref.watch(sportRegistryProvider);
    final profile = ref.watch(userProfileProvider).asData?.value;
    final progression =
        ref.watch(userProgressionProvider).asData?.value ??
            const UserProgression(
              totalXp: 0,
              levelInfo: LevelInfo(
                level: 1,
                title: 'Débutant',
                currentLevelMinXp: 0,
                nextLevelMinXp: 120,
              ),
            );
    final consistency = ref.watch(consistencyStatusProvider).asData?.value;
    final recentSessions =
        ref.watch(recentActivitiesProvider).asData?.value ??
            const <ActivitySession>[];

    final favoriteSports = profile != null && profile.preferredSportIds.isNotEmpty
        ? profile.preferredSportIds
            .map(registry.resolveOrFallback)
            .toList(growable: false)
        : registry.activeSports;

    final greeting = profile != null && profile.firstName.isNotEmpty
        ? 'Bonjour, ${profile.firstName}'
        : 'Tableau de bord';

    final activeDays = consistency?.activeDaysThisWeek ?? 0;
    final weeklyTarget =
        profile?.preferences.weeklySessionTarget ?? consistency?.weeklyGoalDays ?? 3;

    return AppScaffold(
      title: 'SportXP',
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                LevelBadge(
                  level: progression.levelInfo.level,
                  title: progression.levelInfo.title,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  greeting,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Régularité cette semaine : $activeDays / $weeklyTarget '
                  'séance${weeklyTarget > 1 ? 's' : ''} · '
                  '${profile?.sportLevel.label ?? 'Débutant'}',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                XpProgressBar(
                  progress: progression.levelProgress,
                  currentXp: progression.totalXp,
                  nextLevelXp: progression.levelInfo.nextLevelMinXp,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Ajouter une séance',
                  icon: Icons.add_rounded,
                  isFullWidth: true,
                  onPressed: () => context.pushNamed(AppRoutes.addActivityName),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Vos sports suivis (${favoriteSports.length})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: favoriteSports
                .map(
                  (sport) => SportChip(
                    sport: sport,
                    onTap: () => context.pushNamed(
                      AppRoutes.addActivityName,
                      queryParameters: <String, String>{'sportId': sport.id},
                    ),
                  ),
                )
                .toList(growable: false),
          ),
          if (recentSessions.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('Dernières séances', style: theme.textTheme.titleMedium),
                TextButton(
                  onPressed: () => context.goNamed(AppRoutes.activitiesName),
                  child: const Text('Tout voir'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ...recentSessions.map(
              (session) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ActivityListTile(
                  session: session,
                  sport: registry.resolveOrFallback(session.sportId),
                  onTap: () => context.pushNamed(
                    AppRoutes.activityDetailName,
                    pathParameters: <String, String>{'id': session.id},
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

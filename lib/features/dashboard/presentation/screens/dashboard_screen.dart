import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/consistency_status.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/models/xp_progression.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/theme/app_typography.dart';
import 'package:sport_xp/core/utils/formatters.dart';
import 'package:sport_xp/core/widgets/app_button.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/sport_badge.dart';
import 'package:sport_xp/core/widgets/xp_progress_bar.dart';
import 'package:sport_xp/features/activities/presentation/widgets/activity_list_tile.dart';
import 'package:sport_xp/features/progression/presentation/providers/progression_feedback_provider.dart';
import 'package:sport_xp/features/progression/presentation/providers/progression_provider.dart';
import 'package:sport_xp/features/progression/presentation/widgets/progression_notification_banner.dart';
import 'package:sport_xp/features/progression/presentation/widgets/recovery_guidance_card.dart';

/// Tableau de bord principal affichant :
/// - XP total, niveau actuel, barre de progression et XP requis pour le palier suivant
/// - Notifications de progression récentes
/// - Statistiques hebdomadaires et série en cours
/// - Objectifs personnels et suivi de récupération
/// - Bouton d'ajout d'activité et activités récentes
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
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
    final weeklyStats = ref.watch(weeklyStatsSummaryProvider).asData?.value;
    final streakStatus = ref.watch(streakStatusProvider).asData?.value;
    final achievements = ref.watch(achievementsProvider).asData?.value;
    final recentSessions =
        ref.watch(recentActivitiesProvider).asData?.value ??
            const <ActivitySession>[];
    final feedbackState = ref.watch(progressionFeedbackProvider);

    final favoriteSports = profile != null && profile.preferredSportIds.isNotEmpty
        ? profile.preferredSportIds
            .map(registry.resolveOrFallback)
            .toList(growable: false)
        : registry.activeSports;

    final greeting = profile != null && profile.firstName.isNotEmpty
        ? 'Bonjour, ${profile.firstName}'
        : 'Tableau de bord';

    final xpRemaining = math.max(
      0,
      progression.levelInfo.nextLevelMinXp - progression.totalXp,
    );
    final activeDays = consistency?.activeDaysThisWeek ?? 0;
    final weeklyTarget =
        profile?.preferences.weeklySessionTarget ?? consistency?.weeklyGoalDays ?? 3;
    final goalProgress =
        weeklyTarget > 0 ? (activeDays / weeklyTarget).clamp(0.0, 1.0) : 0.0;
    final unlockedBadgesCount =
        achievements?.where((a) => a.isUnlocked).length ?? 0;
    final totalBadgesCount = achievements?.length ?? 0;

    return AppScaffold(
      title: 'SportXP',
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (feedbackState.latestBanner != null) ...<Widget>[
            ProgressionNotificationBanner(
              notification: feedbackState.latestBanner!,
              onDismiss: () =>
                  ref.read(progressionFeedbackProvider.notifier).dismissBanner(),
              onTap: () => context.goNamed(AppRoutes.progressionName),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    LevelBadge(
                      level: progression.levelInfo.level,
                      title: progression.levelInfo.title,
                    ),
                    if (totalBadgesCount > 0)
                      InkWell(
                        onTap: () => context.goNamed(AppRoutes.progressionName),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusPill),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: sportTheme.surfaceElevated,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusPill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.emoji_events_outlined,
                                size: AppSpacing.iconSm,
                                color: sportTheme.xpAccent,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                '$unlockedBadgesCount/$totalBadgesCount',
                                style: theme.textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  greeting,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Text(
                      '${progression.totalXp} XP',
                      style: AppTypography.metricNumber(
                        context,
                        fontSize: 28,
                        color: sportTheme.xpAccent,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Encore $xpRemaining XP pour le niveau ${progression.levelInfo.level + 1}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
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
          const SizedBox(height: AppSpacing.lg),
          Text('Statistiques de la semaine', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: _DashboardStatCard(
                  icon: Icons.bolt_rounded,
                  color: sportTheme.xpAccent,
                  value: '+${weeklyStats?.xpThisWeek ?? 0}',
                  label: 'XP semaine',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DashboardStatCard(
                  icon: Icons.fitness_center_rounded,
                  color: theme.colorScheme.primary,
                  value: '${weeklyStats?.sessionsThisWeek ?? 0}',
                  label: 'Séances sem.',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DashboardStatCard(
                  icon: Icons.timer_outlined,
                  color: sportTheme.recoveryAccent,
                  value: AppFormatters.duration(
                    weeklyStats?.totalDurationThisWeek ?? Duration.zero,
                  ),
                  label: 'Temps actif',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DashboardStatCard(
                  icon: Icons.local_fire_department_rounded,
                  color: sportTheme.streakAccent,
                  value: '${streakStatus?.currentDayStreak ?? 0} j',
                  label: 'Série',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Objectifs personnels',
                      style: theme.textTheme.titleMedium,
                    ),
                    TextButton(
                      onPressed: () =>
                          context.pushNamed(AppRoutes.editProfileName),
                      child: const Text('Ajuster'),
                    ),
                  ],
                ),
                Text(
                  'Régularité : $activeDays / $weeklyTarget jour${weeklyTarget > 1 ? 's' : ''} actif${activeDays > 1 ? 's' : ''} cette semaine',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  child: LinearProgressIndicator(
                    value: goalProgress,
                    minHeight: 8,
                    backgroundColor: sportTheme.surfaceElevated,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      sportTheme.recoveryAccent,
                    ),
                  ),
                ),
                if (profile != null && profile.goals.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: profile.goals
                        .map(
                          (goal) => Chip(
                            label: Text(goal.label),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                        .toList(growable: false),
                  ),
                ],
                if (profile?.personalGoalNote != null &&
                    profile!.personalGoalNote!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Cap : ${profile.personalGoalNote!}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          RecoveryGuidanceCard(
            consistency: consistency ??
                ConsistencyStatus(
                  activeDaysThisWeek: activeDays,
                  weeklyGoalDays: weeklyTarget,
                  restDaysThisWeek: 0,
                  healthyStreakWeeks: 0,
                  balanceState: RecoveryBalanceState.buildingHabit,
                ),
            recoverySessionsCount: streakStatus?.recoverySessionsCount ?? 0,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Vos sports suivis (${favoriteSports.length})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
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
          if (recentSessions.isEmpty)
            AppCard(
              child: Text(
                'Aucune séance enregistrée pour le moment. '
                'Ajoutez votre première activité pour lancer votre progression XP !',
                style: theme.textTheme.bodyMedium,
              ),
            )
          else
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
      ),
    );
  }
}

class _DashboardStatCard extends StatelessWidget {
  const _DashboardStatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, color: color, size: AppSpacing.iconMd),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metricNumber(context, fontSize: 15),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

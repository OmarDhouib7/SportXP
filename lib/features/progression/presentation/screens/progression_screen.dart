import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/models/consistency_status.dart';
import 'package:sport_xp/core/models/xp_progression.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/theme/app_typography.dart';
import 'package:sport_xp/core/utils/formatters.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_empty_view.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/async_value_widget.dart';
import 'package:sport_xp/core/widgets/sport_badge.dart';
import 'package:sport_xp/core/widgets/xp_progress_bar.dart';
import 'package:sport_xp/core/xp/xp_progress_stats.dart';
import 'package:sport_xp/features/activities/presentation/providers/activities_provider.dart';
import 'package:sport_xp/features/progression/presentation/providers/progression_provider.dart';
import 'package:sport_xp/features/progression/presentation/widgets/xp_timeline_chart.dart';

/// Écran de suivi de progression : XP total, niveau, évolution dans le temps,
/// répartition par activité, régularité et statistiques personnelles.
class ProgressionScreen extends ConsumerWidget {
  const ProgressionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final registry = ref.watch(sportRegistryProvider);

    final progressionAsync = ref.watch(userProgressionProvider);
    final statsAsync = ref.watch(personalProgressStatsProvider);
    final consistencyAsync = ref.watch(consistencyStatusProvider);
    final transactionsAsync = ref.watch(xpTransactionsProvider);

    return AppScaffold(
      title: 'Progression XP',
      scrollable: true,
      body: AsyncValueWidget<PersonalProgressStats>(
        value: statsAsync,
        onRetry: () => ref.read(activitiesProvider.notifier).refresh(),
        isEmpty: (stats) => stats.totalSessions == 0,
        emptyBuilder: () => AppEmptyView(
          icon: Icons.insights_rounded,
          title: 'Votre progression commence ici',
          subtitle:
              'Enregistrez votre première séance pour suivre vos points XP, '
              'votre régularité et votre évolution multi-sport.',
          actionLabel: 'Ajouter une séance',
          onAction: () => context.pushNamed(AppRoutes.addActivityName),
        ),
        data: (stats) {
          final progression = progressionAsync.asData?.value;
          final consistency = consistencyAsync.asData?.value;
          final transactions =
              transactionsAsync.asData?.value ?? const <XpTransaction>[];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (progression != null)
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
                          _WeeklyDeltaBadge(delta: stats.weeklyXpDelta),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        '${progression.totalXp} XP',
                        style: AppTypography.metricNumber(
                          context,
                          fontSize: 30,
                          color: sportTheme.xpAccent,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${stats.currentWeekXp} XP cette semaine · '
                        '${progression.levelInfo.nextLevelMinXp - progression.totalXp} '
                        'XP avant le niveau ${progression.levelInfo.level + 1}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      XpProgressBar(
                        progress: progression.levelProgress,
                        currentXp: progression.totalXp,
                        nextLevelXp: progression.levelInfo.nextLevelMinXp,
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
                      'Progression sur 7 jours',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'XP gagnés chaque jour cette semaine',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    XpTimelineChart(points: stats.xpTimeline),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Statistiques personnelles', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.55,
                children: <Widget>[
                  _StatTile(
                    label: 'Séances totales',
                    value: '${stats.totalSessions}',
                    icon: Icons.check_circle_outline_rounded,
                  ),
                  _StatTile(
                    label: 'Temps actif total',
                    value: AppFormatters.duration(stats.totalDuration),
                    icon: Icons.schedule_rounded,
                  ),
                  _StatTile(
                    label: 'Durée moyenne',
                    value: AppFormatters.duration(stats.averageSessionDuration),
                    icon: Icons.av_timer_rounded,
                  ),
                  _StatTile(
                    label: 'Sports pratiqués',
                    value: '${stats.distinctSportsCount}',
                    icon: Icons.category_outlined,
                  ),
                ],
              ),
              if (consistency != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            'Régularité & Récupération',
                            style: theme.textTheme.titleMedium,
                          ),
                          _BalancePill(state: consistency.balanceState),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${consistency.activeDaysThisWeek} / '
                        '${consistency.weeklyGoalDays} jours actifs cette semaine · '
                        '${consistency.restDaysThisWeek} jour(s) de repos · '
                        '${consistency.healthyStreakWeeks} sem. régulières',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Text('XP par activité', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              ...stats.sportSummaries.map((summary) {
                final sport = registry.resolveOrFallback(summary.sportId);
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            SportIconBadge(sport: sport, size: 38),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    summary.displayName,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${summary.sessionCount} séance(s) · '
                                    '${AppFormatters.duration(summary.totalDuration)}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${summary.totalXp} XP',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: sportTheme.xpAccent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusPill),
                          child: LinearProgressIndicator(
                            value: summary.shareRatio,
                            minHeight: 6,
                            backgroundColor: sportTheme.surfaceElevated,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(sport.accentColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              if (transactions.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                Text('Derniers gains XP', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                ...transactions.take(5).map(
                      (tx) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.bolt_rounded,
                                color: sportTheme.xpAccent,
                                size: AppSpacing.iconMd,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      tx.description ?? 'Séance complétée',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.shortDate(tx.createdAt),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '+${tx.amount} XP',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: sportTheme.xpAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Icon(icon, size: AppSpacing.iconMd, color: theme.colorScheme.primary),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.metricNumber(context, fontSize: 18),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeeklyDeltaBadge extends StatelessWidget {
  const _WeeklyDeltaBadge({required this.delta});

  final int delta;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final prefix = delta >= 0 ? '+' : '';
    final color =
        delta >= 0 ? sportTheme.recoveryAccent : theme.colorScheme.onSurfaceVariant;

    return Text(
      '$prefix$delta XP vs sem. préc.',
      style: theme.textTheme.labelMedium?.copyWith(color: color),
    );
  }
}

class _BalancePill extends StatelessWidget {
  const _BalancePill({required this.state});

  final RecoveryBalanceState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;

    final (String text, Color fg, Color bg) = switch (state) {
      RecoveryBalanceState.balanced => (
          'Équilibré',
          sportTheme.recoveryAccent,
          sportTheme.recoveryBackground,
        ),
      RecoveryBalanceState.buildingHabit => (
          'En progression',
          theme.colorScheme.primary,
          theme.colorScheme.primary.withValues(alpha: 0.12),
        ),
      RecoveryBalanceState.restRecommended => (
          'Repos conseillé',
          sportTheme.streakAccent,
          sportTheme.xpBackground,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(color: fg),
      ),
    );
  }
}

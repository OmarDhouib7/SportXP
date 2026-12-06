import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/sports/sport_definition.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/utils/formatters.dart';
import 'package:sport_xp/core/widgets/app_button.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_error_view.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/sport_badge.dart';
import 'package:sport_xp/features/activities/presentation/providers/activities_provider.dart';

/// Écran de détail d'une séance sportive affichant ses métriques,
/// le détail des points XP gagnés et les actions Modifier / Supprimer.
class ActivityDetailScreen extends ConsumerWidget {
  const ActivityDetailScreen({
    required this.activityId,
    super.key,
  });

  final String activityId;

  Future<void> _confirmAndDelete(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Supprimer cette séance ?'),
          content: const Text(
            'La séance et les points XP associés seront retirés de votre historique.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final result =
        await ref.read(activitiesProvider.notifier).deleteActivity(activityId);
    if (!context.mounted) {
      return;
    }

    switch (result) {
      case Success<void>():
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Séance supprimée.')),
        );
        context.pop();
      case FailureResult<void>(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message)),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activitiesAsync = ref.watch(activitiesProvider);
    final session = activitiesAsync.asData?.value
        .where((item) => item.id == activityId)
        .firstOrNull;

    if (session == null) {
      return AppScaffold(
        title: 'Détail de la séance',
        body: AppErrorView(
          failure: const NotFoundFailure(
            message: 'Cette séance est introuvable ou a été supprimée.',
          ),
          retryLabel: 'Retour',
          onRetry: () => context.pop(),
        ),
      );
    }

    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;
    final sport = ref.watch(sportRegistryProvider).resolveOrFallback(
          session.sportId,
        );
    final title = session.customSportName ?? sport.name;
    final breakdown = session.xpBreakdown;

    return AppScaffold(
      title: title,
      scrollable: true,
      actions: <Widget>[
        IconButton(
          tooltip: 'Modifier',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => context.pushNamed(
            AppRoutes.editActivityName,
            pathParameters: <String, String>{'id': session.id},
          ),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppCard(
            child: Row(
              children: <Widget>[
                SportIconBadge(sport: sport, size: 54),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: theme.textTheme.headlineSmall),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        AppFormatters.dateTime(session.startedAt),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: sportTheme.xpBackground,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    '+${session.xpEarned} XP',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: sportTheme.xpAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Résumé de la séance', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                _DetailRow(
                  label: 'Durée',
                  value: AppFormatters.duration(session.duration),
                ),
                _DetailRow(
                  label: 'Effort perçu',
                  value: session.effort.label,
                ),
                if (session.sessionType != null)
                  _DetailRow(
                    label: 'Type de séance',
                    value: session.sessionType!,
                  ),
                ..._buildMetricRows(session, sport),
              ],
            ),
          ),
          if (session.strengthExercises.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Exercices réalisés', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  ...session.strengthExercises.map(
                    (ex) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              ex.name,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                          Text(
                            '${ex.sets} × ${ex.repetitions}'
                            '${ex.weightKg != null ? ' · ${ex.weightKg!.toStringAsFixed(ex.weightKg! % 1 == 0 ? 0 : 1)} kg' : ''}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (breakdown != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Détail des XP gagnés', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  _DetailRow(
                    label: 'Participation',
                    value: '+${breakdown.participationXp} XP',
                  ),
                  _DetailRow(
                    label: 'Effort & durée',
                    value: '+${breakdown.effortDurationXp} XP',
                  ),
                  if (breakdown.consistencyBonusXp > 0)
                    _DetailRow(
                      label: 'Bonus régularité',
                      value: '+${breakdown.consistencyBonusXp} XP',
                    ),
                  if (breakdown.diversityBonusXp > 0)
                    _DetailRow(
                      label: 'Bonus diversité',
                      value: '+${breakdown.diversityBonusXp} XP',
                    ),
                  if (breakdown.personalProgressBonusXp > 0)
                    _DetailRow(
                      label: 'Progrès personnel',
                      value: '+${breakdown.personalProgressBonusXp} XP',
                    ),
                  if (breakdown.capApplied) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Plafond journalier sain appliqué pour encourager la récupération.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (session.notes != null && session.notes!.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Notes', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(session.notes!, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  label: 'Modifier',
                  icon: Icons.edit_outlined,
                  variant: AppButtonVariant.outlined,
                  onPressed: () => context.pushNamed(
                    AppRoutes.editActivityName,
                    pathParameters: <String, String>{'id': session.id},
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  label: 'Supprimer',
                  icon: Icons.delete_outline_rounded,
                  variant: AppButtonVariant.destructive,
                  onPressed: () => _confirmAndDelete(context, ref),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  List<Widget> _buildMetricRows(
    ActivitySession session,
    SportDefinition sport,
  ) {
    final rows = <Widget>[];
    for (final metric in sport.metrics) {
      final value = session.metrics[metric.id];
      if (value != null && value > 0) {
        rows.add(
          _DetailRow(
            label: metric.label,
            value: AppFormatters.metricValue(value, metric),
          ),
        );
      }
    }
    return rows;
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: theme.textTheme.bodyMedium),
          Text(value, style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}

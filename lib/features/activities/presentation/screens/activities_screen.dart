import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/widgets/app_empty_view.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/async_value_widget.dart';
import 'package:sport_xp/core/widgets/sport_badge.dart';
import 'package:sport_xp/features/activities/presentation/providers/activities_provider.dart';
import 'package:sport_xp/features/activities/presentation/widgets/activity_list_tile.dart';

/// Historique complet des activités avec filtrage par sport,
/// accès au détail, création, modification et suppression.
class ActivitiesScreen extends ConsumerWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final registry = ref.watch(sportRegistryProvider);
    final sports = registry.activeSports;
    final activeFilter = ref.watch(activitySportFilterProvider);
    final filteredAsync = ref.watch(filteredActivitiesProvider);

    return AppScaffold(
      title: 'Historique des séances',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(AppRoutes.addActivityName),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ajouter'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: const Text('Tous'),
                    selected: activeFilter == null,
                    onSelected: (_) => ref
                        .read(activitySportFilterProvider.notifier)
                        .select(null),
                  ),
                ),
                ...sports.map(
                  (sport) => Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: SportChip(
                      sport: sport,
                      selected: activeFilter == sport.id,
                      onTap: () => ref
                          .read(activitySportFilterProvider.notifier)
                          .select(
                            activeFilter == sport.id ? null : sport.id,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: AsyncValueWidget<List<ActivitySession>>(
              value: filteredAsync,
              onRetry: () => ref.read(activitiesProvider.notifier).refresh(),
              isEmpty: (items) => items.isEmpty,
              emptyBuilder: () => AppEmptyView(
                icon: Icons.directions_run_rounded,
                title: activeFilter == null
                    ? 'Aucune séance enregistrée'
                    : 'Aucune séance pour ce sport',
                subtitle: activeFilter == null
                    ? 'Ajoutez votre première activité pour cumuler des XP.'
                    : 'Enregistrez une séance dans cette discipline ou réinitialisez le filtre.',
                actionLabel: activeFilter == null
                    ? 'Ajouter une séance'
                    : 'Voir tous les sports',
                onAction: () {
                  if (activeFilter == null) {
                    context.pushNamed(AppRoutes.addActivityName);
                  } else {
                    ref.read(activitySportFilterProvider.notifier).select(null);
                  }
                },
              ),
              data: (sessions) {
                final totalFilteredXp = sessions.fold<int>(
                  0,
                  (sum, s) => sum + s.xpEarned,
                );
                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(activitiesProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 84),
                    itemCount: sessions.length + 1,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Text(
                          '${sessions.length} séance${sessions.length > 1 ? 's' : ''} '
                          '· $totalFilteredXp XP',
                          style: theme.textTheme.labelMedium,
                        );
                      }

                      final session = sessions[index - 1];
                      final sport = registry.resolveOrFallback(session.sportId);
                      return ActivityListTile(
                        session: session,
                        sport: sport,
                        onTap: () => context.pushNamed(
                          AppRoutes.activityDetailName,
                          pathParameters: <String, String>{'id': session.id},
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

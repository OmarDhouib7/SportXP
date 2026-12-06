import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/sport_badge.dart';

/// Coque de l'onglet Séances multi-sport (Phase fondation).
class ActivitiesScreen extends ConsumerWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sports = ref.watch(sportRegistryProvider).activeSports;

    return AppScaffold(
      title: 'Séances',
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Disciplines prêtes pour la saisie de séances',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          ...sports.map(
            (sport) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppCard(
                child: Row(
                  children: <Widget>[
                    SportIconBadge(sport: sport),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(sport.name, style: theme.textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Métrique principale : '
                            '${sport.primaryMetric?.label ?? 'Durée'} '
                            '(${sport.primaryMetric?.unitSymbol ?? 'min'})',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

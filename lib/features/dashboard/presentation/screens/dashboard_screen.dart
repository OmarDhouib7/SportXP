import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/sport_badge.dart';
import 'package:sport_xp/core/widgets/xp_progress_bar.dart';

/// Coque du tableau de bord principal (Phase fondation).
///
/// Valide l'intégration du Design System, du registre multi-sport
/// et des widgets réutilisables avant le développement des flux métier.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sports = ref.watch(sportRegistryProvider).activeSports;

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
                const LevelBadge(level: 1, title: 'Socle Technique'),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Fondation prête',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Architecture modulaire, Design System, gestion d’erreurs et '
                  'catalogue multi-sport configurés.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                const XpProgressBar(
                  progress: 0.35,
                  currentXp: 35,
                  nextLevelXp: 100,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Sports enregistrés (${sports.length})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: sports
                .map((sport) => SportChip(sport: sport))
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

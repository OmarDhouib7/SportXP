import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/user_profile_provider.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';
import 'package:sport_xp/core/widgets/sport_badge.dart';
import 'package:sport_xp/core/widgets/xp_progress_bar.dart';

/// Tableau de bord principal affichant le résumé du profil athlète
/// en attendant l'activation du moteur XP en phase suivante.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final registry = ref.watch(sportRegistryProvider);
    final profile = ref.watch(userProfileProvider).asData?.value;

    final favoriteSports = profile != null && profile.preferredSportIds.isNotEmpty
        ? profile.preferredSportIds
            .map(registry.resolveOrFallback)
            .toList(growable: false)
        : registry.activeSports;

    final greeting = profile != null && profile.firstName.isNotEmpty
        ? 'Bonjour, ${profile.firstName}'
        : 'Tableau de bord';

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
                  level: 1,
                  title: profile?.sportLevel.label ?? 'Départ',
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  greeting,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  profile != null
                      ? 'Objectif hebdomadaire : ${profile.preferences.weeklySessionTarget} '
                          'séance${profile.preferences.weeklySessionTarget > 1 ? 's' : ''} / semaine.'
                      : 'Votre espace sportif est prêt.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                const XpProgressBar(
                  progress: 0.0,
                  currentXp: 0,
                  nextLevelXp: 100,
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
                .map((sport) => SportChip(sport: sport))
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

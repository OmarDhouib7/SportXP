import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/widgets/app_button.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';

/// Écran d'accueil / onboarding de phase fondation.
///
/// Les parcours complets d'inscription et de connexion seront implémentés
/// dans la phase dédiée à l'authentification.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      showAppBar: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Spacer(),
          Icon(
            Icons.bolt_rounded,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'SportXP',
            textAlign: TextAlign.center,
            style: theme.textTheme.displaySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Chaque progrès compte. Construisez votre régularité sans surmenage.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const Spacer(),
          AppButton(
            label: 'Explorer la fondation',
            isFullWidth: true,
            onPressed: () => context.goNamed(AppRoutes.dashboardName),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}

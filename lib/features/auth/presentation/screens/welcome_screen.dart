import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_xp/core/navigation/app_routes.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';
import 'package:sport_xp/core/widgets/app_button.dart';
import 'package:sport_xp/core/widgets/app_card.dart';
import 'package:sport_xp/core/widgets/app_scaffold.dart';

/// Écran d'accueil public présentant SportXP et proposant
/// l'inscription ou la connexion.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportTheme = context.sportTheme;

    return AppScaffold(
      showAppBar: false,
      scrollable: true,
      body: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.sizeOf(context).height -
              MediaQuery.paddingOf(context).vertical -
              (AppSpacing.pageVertical * 2),
        ),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  ),
                  child: Icon(
                    Icons.bolt_rounded,
                    size: 44,
                    color: sportTheme.xpAccent,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Bienvenue sur SportXP',
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Transformez chaque progrès sportif en points XP, construisez '
                'votre régularité et progressez à votre rythme.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppCard(
                child: Column(
                  children: <Widget>[
                    _WelcomeHighlightRow(
                      icon: Icons.directions_run_rounded,
                      accentColor: theme.colorScheme.primary,
                      title: 'Multi-sport unifié',
                      subtitle:
                          'Running, musculation, natation, vélo, yoga et plus encore.',
                    ),
                    const Divider(height: AppSpacing.xl),
                    _WelcomeHighlightRow(
                      icon: Icons.bolt_rounded,
                      accentColor: sportTheme.xpAccent,
                      title: 'Progression par XP',
                      subtitle:
                          'Chaque séance et votre constance alimentent votre niveau.',
                    ),
                    const Divider(height: AppSpacing.xl),
                    _WelcomeHighlightRow(
                      icon: Icons.favorite_outline_rounded,
                      accentColor: sportTheme.recoveryAccent,
                      title: 'Rythme durable',
                      subtitle:
                          'Des objectifs adaptés à votre niveau, sans surmenage.',
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Créer un compte',
                isFullWidth: true,
                size: AppButtonSize.large,
                onPressed: () => context.pushNamed(AppRoutes.registerName),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'J’ai déjà un compte · Se connecter',
                variant: AppButtonVariant.outlined,
                isFullWidth: true,
                size: AppButtonSize.large,
                onPressed: () => context.pushNamed(AppRoutes.loginName),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeHighlightRow extends StatelessWidget {
  const _WelcomeHighlightRow({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Icon(icon, color: accentColor, size: AppSpacing.iconMd),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xxs),
              Text(subtitle, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

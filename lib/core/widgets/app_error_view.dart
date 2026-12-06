import 'package:flutter/material.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/widgets/app_button.dart';

/// Vue d'erreur réutilisable exploitant la hiérarchie scellée [AppFailure]
/// pour afficher une icône, un titre et une action de reprise adaptés.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    required this.failure,
    super.key,
    this.onRetry,
    this.retryLabel = 'Réessayer',
  });

  final AppFailure failure;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (IconData icon, String title) = switch (failure) {
      NetworkFailure() => (Icons.wifi_off_rounded, 'Problème de connexion'),
      UnauthorizedFailure() => (
          Icons.lock_outline_rounded,
          'Session expirée',
        ),
      NotFoundFailure() => (
          Icons.search_off_rounded,
          'Contenu introuvable',
        ),
      ValidationFailure() => (
          Icons.error_outline_rounded,
          'Données invalides',
        ),
      ServerFailure() => (
          Icons.cloud_off_rounded,
          'Serveur indisponible',
        ),
      CacheFailure() => (
          Icons.storage_rounded,
          'Erreur de stockage local',
        ),
      UnknownFailure() => (
          Icons.warning_amber_rounded,
          'Une erreur est survenue',
        ),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: colors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: AppSpacing.iconXl,
                color: colors.error,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            if (onRetry != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: retryLabel,
                icon: Icons.refresh_rounded,
                variant: AppButtonVariant.outlined,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';

/// Bannière compacte affichant une erreur [AppFailure] ou un message de confirmation
/// dans les formulaires d'authentification, d'onboarding et de profil.
class AuthFeedbackBanner extends StatelessWidget {
  const AuthFeedbackBanner({
    required this.message,
    super.key,
    this.isError = true,
  });

  factory AuthFeedbackBanner.fromFailure(AppFailure failure) {
    return AuthFeedbackBanner(message: failure.message);
  }

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sportTheme = context.sportTheme;

    final accent = isError ? colors.error : sportTheme.success;
    final background = accent.withValues(alpha: 0.1);
    final icon = isError
        ? Icons.error_outline_rounded
        : Icons.check_circle_outline_rounded;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: accent, size: AppSpacing.iconMd),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: accent),
            ),
          ),
        ],
      ),
    );
  }
}

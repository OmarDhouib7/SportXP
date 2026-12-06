import 'package:flutter/material.dart';
import 'package:sport_xp/core/theme/app_spacing.dart';
import 'package:sport_xp/core/theme/app_theme_extension.dart';

/// Variantes visuelles du composant [AppButton].
enum AppButtonVariant {
  primary,
  secondary,
  outlined,
  ghost,
  destructive,
}

/// Tailles normalisées pour [AppButton].
enum AppButtonSize {
  small,
  medium,
  large,
}

/// Bouton réutilisable du Design System SportXP gérant variantes,
/// icône optionnelle, état de chargement et accessibilité.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sportTheme = context.sportTheme;

    final effectiveOnPressed = isLoading ? null : onPressed;
    final height = switch (size) {
      AppButtonSize.small => 38.0,
      AppButtonSize.medium => 46.0,
      AppButtonSize.large => 52.0,
    };

    final padding = switch (size) {
      AppButtonSize.small => const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
        ),
      AppButtonSize.medium => const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
        ),
      AppButtonSize.large => const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
        ),
    };

    final (Color background, Color foreground, BorderSide? border) =
        switch (variant) {
      AppButtonVariant.primary => (colors.primary, colors.onPrimary, null),
      AppButtonVariant.secondary => (
          sportTheme.recoveryAccent,
          colors.onSecondary,
          null,
        ),
      AppButtonVariant.outlined => (
          Colors.transparent,
          colors.primary,
          BorderSide(color: colors.primary),
        ),
      AppButtonVariant.ghost => (Colors.transparent, colors.primary, null),
      AppButtonVariant.destructive => (colors.error, colors.onError, null),
    };

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      side: border ?? BorderSide.none,
    );

    final child = _ButtonContent(
      label: label,
      icon: icon,
      isLoading: isLoading,
      foreground: foreground,
      textStyle: theme.textTheme.labelLarge?.copyWith(color: foreground),
    );

    final button = Material(
      color: effectiveOnPressed == null && variant != AppButtonVariant.ghost
          ? background.withValues(alpha: 0.5)
          : background,
      shape: shape,
      child: InkWell(
        onTap: effectiveOnPressed,
        customBorder: shape,
        child: Container(
          height: height,
          padding: padding,
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.isLoading,
    required this.foreground,
    this.icon,
    this.textStyle,
  });

  final String label;
  final IconData? icon;
  final bool isLoading;
  final Color foreground;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(foreground),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(icon, size: AppSpacing.iconMd, color: foreground),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
          ),
        ),
      ],
    );
  }
}

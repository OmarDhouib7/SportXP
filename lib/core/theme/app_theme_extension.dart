import 'package:flutter/material.dart';
import 'package:sport_xp/core/theme/app_colors.dart';

/// Extension de thème exposant les tokens métier propres à SportXP
/// (XP, récupération, surfaces élevées, bordures subtiles).
@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.xpAccent,
    required this.xpBackground,
    required this.recoveryAccent,
    required this.recoveryBackground,
    required this.streakAccent,
    required this.surfaceElevated,
    required this.borderSubtle,
    required this.textMuted,
    required this.success,
    required this.warning,
  });

  final Color xpAccent;
  final Color xpBackground;
  final Color recoveryAccent;
  final Color recoveryBackground;
  final Color streakAccent;
  final Color surfaceElevated;
  final Color borderSubtle;
  final Color textMuted;
  final Color success;
  final Color warning;

  static const AppThemeExtension light = AppThemeExtension(
    xpAccent: AppColors.xpGoldDark,
    xpBackground: AppColors.xpGoldSoft,
    recoveryAccent: AppColors.recoveryTeal,
    recoveryBackground: AppColors.recoveryTealSoft,
    streakAccent: AppColors.streakAmber,
    surfaceElevated: AppColors.lightSurfaceElevated,
    borderSubtle: AppColors.lightBorder,
    textMuted: AppColors.lightTextMuted,
    success: AppColors.success,
    warning: AppColors.warning,
  );

  static const AppThemeExtension dark = AppThemeExtension(
    xpAccent: AppColors.xpGold,
    xpBackground: Color(0xFF422006),
    recoveryAccent: Color(0xFF2DD4BF),
    recoveryBackground: Color(0xFF042F2E),
    streakAccent: AppColors.streakAmber,
    surfaceElevated: AppColors.darkSurfaceElevated,
    borderSubtle: AppColors.darkBorder,
    textMuted: AppColors.darkTextMuted,
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFACC15),
  );

  @override
  AppThemeExtension copyWith({
    Color? xpAccent,
    Color? xpBackground,
    Color? recoveryAccent,
    Color? recoveryBackground,
    Color? streakAccent,
    Color? surfaceElevated,
    Color? borderSubtle,
    Color? textMuted,
    Color? success,
    Color? warning,
  }) {
    return AppThemeExtension(
      xpAccent: xpAccent ?? this.xpAccent,
      xpBackground: xpBackground ?? this.xpBackground,
      recoveryAccent: recoveryAccent ?? this.recoveryAccent,
      recoveryBackground: recoveryBackground ?? this.recoveryBackground,
      streakAccent: streakAccent ?? this.streakAccent,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      textMuted: textMuted ?? this.textMuted,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) {
      return this;
    }
    return AppThemeExtension(
      xpAccent: Color.lerp(xpAccent, other.xpAccent, t)!,
      xpBackground: Color.lerp(xpBackground, other.xpBackground, t)!,
      recoveryAccent: Color.lerp(recoveryAccent, other.recoveryAccent, t)!,
      recoveryBackground:
          Color.lerp(recoveryBackground, other.recoveryBackground, t)!,
      streakAccent: Color.lerp(streakAccent, other.streakAccent, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

/// Raccourci ergonomique pour accéder aux tokens SportXP depuis un [BuildContext].
extension SportXpThemeContext on BuildContext {
  AppThemeExtension get sportTheme =>
      Theme.of(this).extension<AppThemeExtension>() ?? AppThemeExtension.light;
}

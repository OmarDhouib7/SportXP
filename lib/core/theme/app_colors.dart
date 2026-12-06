import 'package:flutter/material.dart';

/// Palette centrale du Design System SportXP.
///
/// Conçue pour allier dynamisme sportif et sérénité (récupération saine,
/// absence de codes visuels anxiogènes ou punitifs).
abstract final class AppColors {
  // Couleurs de marque
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryLight = Color(0xFF60A5FA);
  static const Color primaryDark = Color(0xFF1D4ED8);

  // Couleurs XP & progression
  static const Color xpGold = Color(0xFFF59E0B);
  static const Color xpGoldSoft = Color(0xFFFEF3C7);
  static const Color xpGoldDark = Color(0xFFD97706);

  // Couleurs récupération & régularité saine
  static const Color recoveryTeal = Color(0xFF0D9488);
  static const Color recoveryTealSoft = Color(0xFFCCFBF1);
  static const Color streakAmber = Color(0xFFF97316);

  // Sémantique
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFEAB308);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0284C7);

  // Surfaces claires
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // Surfaces sombres
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceElevated = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextMuted = Color(0xFF64748B);

  // Couleurs par discipline sportive
  static const Color sportRunning = Color(0xFF2563EB);
  static const Color sportCycling = Color(0xFF0D9488);
  static const Color sportStrength = Color(0xFF7C3AED);
  static const Color sportSwimming = Color(0xFF0284C7);
  static const Color sportMobility = Color(0xFF16A34A);
}

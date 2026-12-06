/// Échelle d'espacements, de rayons et de durées du Design System SportXP.
///
/// Basée sur une grille de 4 pt pour garantir un rythme visuel cohérent.
abstract final class AppSpacing {
  // Espacements
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  // Marges de page standards
  static const double pageHorizontal = 20;
  static const double pageVertical = 16;

  // Rayons de bordure
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;
  static const double radiusPill = 999;

  // Tailles d'icônes
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 32;

  // Durées d'animation
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animNormal = Duration(milliseconds: 280);
  static const Duration animSlow = Duration(milliseconds: 450);
}

/// Constantes globales de l'application Queue Virtuelle
abstract final class AppConstants {
  static const String appName = 'Queue Virtuelle';
  static const String appVersion = '1.0.0';

  /// Durée de simulation pour les mises à jour de file (en secondes)
  static const int queueRefreshIntervalSeconds = 10;

  /// Nombre maximum de tickets actifs simultanés
  static const int maxActiveTickets = 3;

  /// Temps moyen par personne en minutes (estimation par défaut)
  static const int defaultAvgMinutesPerPerson = 3;

  /// Durée d'animation standard
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationSlow = Duration(milliseconds: 500);

  /// Système de spacing sur grille 4px
  static const double space2 = 2.0;
  static const double space4 = 4.0;
  static const double space6 = 6.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space20 = 20.0;
  static const double space24 = 24.0;
  static const double space28 = 28.0;
  static const double space32 = 32.0;
  static const double space40 = 40.0;
  static const double space48 = 48.0;

  /// Aliases sémantiques pour le spacing
  static const double paddingXS = space4;
  static const double paddingS = space8;
  static const double paddingM = space16;
  static const double paddingL = space24;
  static const double paddingXL = space32;

  /// Rayons de bordure
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusFull = 999.0;

  /// Hauteur tactile minimum (mobile premium)
  static const double touchTargetMin = 48.0;
  static const double buttonHeight = 52.0;
  static const double buttonHeightLarge = 56.0;

  /// Tailles d'icônes
  static const double iconS = 16.0;
  static const double iconM = 20.0;
  static const double iconL = 24.0;
  static const double iconXL = 28.0;
}

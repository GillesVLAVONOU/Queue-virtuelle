import 'package:flutter/material.dart';

/// Palette de couleurs professionnelle de l'application
abstract final class AppColors {
  // Couleurs principales
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryLight = Color(0xFF60A5FA);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Couleurs secondaires
  static const Color secondary = Color(0xFF0D9488);
  static const Color secondaryLight = Color(0xFF5EEAD4);
  static const Color secondaryDark = Color(0xFF0F766E);

  // Couleurs de surface avec profondeur
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);

  // Couleurs de texte
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Couleurs sémantiques
  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFDC2626);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF2563EB);
  static const Color infoLight = Color(0xFFDBEAFE);

  // Couleurs de statut de ticket
  static const Color statusWaiting = Color(0xFFF59E0B);
  static const Color statusInProgress = Color(0xFF3B82F6);
  static const Color statusCompleted = Color(0xFF16A34A);
  static const Color statusCancelled = Color(0xFFEF4444);

  // Bordures et dividers
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);
  static const Color divider = Color(0xFFF1F5F9);

  // Système d'ombres
  static const Color shadowXS = Color(0x08000000);
  static const Color shadowS = Color(0x0D000000);
  static const Color shadowM = Color(0x14000000);
  static const Color shadowL = Color(0x1F000000);

  /// Ombre douce niveau 1 (cards)
  static List<BoxShadow> get shadowElevation1 => [
        const BoxShadow(
          color: Color(0x08000000),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
        const BoxShadow(
          color: Color(0x05000000),
          blurRadius: 4,
          offset: Offset(0, 1),
        ),
      ];

  /// Ombre douce niveau 2 (cartes actives, boutons)
  static List<BoxShadow> get shadowElevation2 => [
        const BoxShadow(
          color: Color(0x0F000000),
          blurRadius: 16,
          offset: Offset(0, 4),
        ),
        const BoxShadow(
          color: Color(0x08000000),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ];

  /// Ombre douce niveau 3 (modals, bottom sheets)
  static List<BoxShadow> get shadowElevation3 => [
        const BoxShadow(
          color: Color(0x18000000),
          blurRadius: 24,
          offset: Offset(0, 8),
        ),
        const BoxShadow(
          color: Color(0x0A000000),
          blurRadius: 8,
          offset: Offset(0, 4),
        ),
      ];

  /// Ombre colorée pour boutons primaires
  static List<BoxShadow> get primaryButtonShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.25),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
}

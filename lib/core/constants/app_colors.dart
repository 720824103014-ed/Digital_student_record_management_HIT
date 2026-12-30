import 'package:material_ui/material_ui.dart';

/// Color palette for the Smart Student Hub college management dashboard.
class AppColors {
  const AppColors._();

  // Dark navy-blue sidebar tokens
  static const Color sidebarBg = Color(0xFF0F172A);
  static const Color sidebarSurface = Color(0xFF1E293B);
  static const Color sidebarActive = Color(0xFF2563EB);
  static const Color sidebarText = Color(0xFFCBD5E1);
  static const Color sidebarMuted = Color(0xFF64748B);
  static const Color sidebarDivider = Color(0xFF1E293B);

  // Light grey canvas & crisp white card tokens
  static const Color canvasBg = Color(0xFFF4F6FA);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color surfaceTint = Color(0xFFF8FAFC);
  static const Color border = Color(0xFFE2E8F0);
  static const Color shadow = Color(0x0D0F172A);

  // Typography
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  // Primary blue accents
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryLight = Color(0xFFEFF6FF);

  // Semantic status & chart accents
  static const Color success = Color(0xFF16A34A);
  static const Color successBg = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFD97706);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerBg = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF0284C7);
  static const Color infoBg = Color(0xFFE0F2FE);
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleBg = Color(0xFFF3E8FF);
  static const Color teal = Color(0xFF0D9488);
  static const Color tealBg = Color(0xFFCCFBF1);

  static const List<Color> chartPalette = [
    Color(0xFF2563EB),
    Color(0xFF0D9488),
    Color(0xFF7C3AED),
    Color(0xFFD97706),
    Color(0xFF0284C7),
    Color(0xFF16A34A),
  ];
}

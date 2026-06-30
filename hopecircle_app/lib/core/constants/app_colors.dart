import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1B8A5A);
  static const Color primaryLight = Color(0xFF4CAF82);
  static const Color primaryDark = Color(0xFF0D6B44);

  static const Color secondary = Color(0xFFFF6B35);
  static const Color secondaryLight = Color(0xFFFF8F65);
  static const Color secondaryDark = Color(0xFFE54E18);

  static const Color accent = Color(0xFFFFC107);

  static const Color background = Color(0xFFF5F7F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0F4F0);

  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFFB0B7C3);

  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  static const Color divider = Color(0xFFE5E7EB);
  static const Color border = Color(0xFFD1D5DB);
  static const Color shadow = Color(0x1A000000);

  static const Color adminBadge = Color(0xFF7C3AED);
  static const Color donorBadge = Color(0xFF0EA5E9);
  static const Color recipientBadge = Color(0xFFEC4899);

  static const Color cardGradientStart = Color(0xFF1B8A5A);
  static const Color cardGradientEnd = Color(0xFF0D6B44);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient donorGradient = LinearGradient(
    colors: [Color(0xFF0EA5E9), Color(0xFF0369A1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient adminGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

import 'package:flutter/material.dart';

class AppColors {
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFE8C547);
  static const Color goldDark = Color(0xFFB8962E);
  static const Color amber = Color(0xFFFFB800);

  static const Color primary = gold;
  static const Color primaryLight = goldLight;
  static const Color primaryDark = goldDark;
  static const Color accent = amber;

  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF6B7280);

  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFE5E7EB);

  static const Color onPrimary = Color(0xFF0A0A0A);
  static const Color onSurface = Color(0xFF1F2937);
  static const Color onSurfaceVariant = Color(0xFF6B7280);

  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color coin = goldLight;

  static const Color trueBlack = Color(0xFF0A0A0A);
  static const Color darkBackground = Color(0xFF0A0A0A);
  static const Color darkSurface = Color(0xFF141414);
  static const Color darkCard = Color(0xFF1A1A1A);
  static const Color darkNavBar = Color(0xFF0F0F0F);
  static const Color border = Color(0xFF2A2A2A);

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFB8962E), Color(0xFFD4AF37), Color(0xFFE8C547), Color(0xFFD4AF37), Color(0xFFB8962E)],
  );

  static const LinearGradient goldButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE8C547), Color(0xFFD4AF37), Color(0xFFB8962E)],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A0A0A), Color(0xFF111111), Color(0xFF1A1A1A)],
  );

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A1A1A), Color(0xFF0A0A0A)],
  );

  static const LinearGradient heroGradient = goldButtonGradient;

  static const LinearGradient accentGradient = goldGradient;

  static const LinearGradient shieldGlow = goldButtonGradient;

  static const LinearGradient shopCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A1A1A), Color(0xFF141008)],
  );

  static const LinearGradient shopPromoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1C1810), Color(0xFF100E0A)],
  );

  static const LinearGradient shopCardGradientLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFBF5), Color(0xFFF3EDE0)],
  );

  static const LinearGradient shopPromoGradientLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFF8EB), Color(0xFFF5EDD8)],
  );

  static const List<Color> categoryPalette = [
    Color(0xFFD4AF37),
    Color(0xFF22C55E),
    Color(0xFF3B82F6),
    Color(0xFFEC4899),
    Color(0xFF8B5CF6),
    Color(0xFFF97316),
    Color(0xFF06B6D4),
    Color(0xFFEAB308),
  ];
}

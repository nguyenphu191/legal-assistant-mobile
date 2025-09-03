// lib/core/theme/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Light Theme Colors
  static const Color primary = Color(0xFF0891B2); // Cyan-600 giống web
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE0F7FA);
  static const Color onPrimaryContainer = Color(0xFF0E4A52);

  static const Color secondary = Color(0xFF14B8A6); // Teal-500
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFE0F2F1);
  static const Color onSecondaryContainer = Color(0xFF0D4A44);

  // Surface colors
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1A1A1A);
  static const Color surfaceVariant = Color(0xFFF5F5F5);
  static const Color onSurfaceVariant = Color(0xFF6B7280);

  // Background
  static const Color background = Color(0xFFFAFAFA);
  static const Color onBackground = Color(0xFF1A1A1A);

  // Error
  static const Color error = Color(0xFFEF4444);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onErrorContainer = Color(0xFF7F1D1D);

  // Outline
  static const Color outline = Color(0xFFE5E7EB);
  static const Color outlineVariant = Color(0xFFF3F4F6);

  // Dark Theme Colors
  static const Color primaryDark = Color(0xFF22D3EE); // Brighter cyan for dark
  static const Color onPrimaryDark = Color(0xFF0F172A);
  static const Color primaryContainerDark = Color(0xFF164E63);
  static const Color onPrimaryContainerDark = Color(0xFFE0F7FA);

  static const Color secondaryDark = Color(0xFF2DD4BF);
  static const Color onSecondaryDark = Color(0xFF0F172A);
  static const Color secondaryContainerDark = Color(0xFF134E4A);
  static const Color onSecondaryContainerDark = Color(0xFFE0F2F1);

  // Surface colors dark
  static const Color surfaceDark = Color(0xFF1F2937);
  static const Color onSurfaceDark = Color(0xFFF9FAFB);
  static const Color surfaceVariantDark = Color(0xFF374151);
  static const Color onSurfaceVariantDark = Color(0xFF9CA3AF);

  // Background dark
  static const Color backgroundDark = Color(0xFF111827);
  static const Color onBackgroundDark = Color(0xFFF9FAFB);

  // Error dark
  static const Color errorDark = Color(0xFFF87171);
  static const Color onErrorDark = Color(0xFF1F2937);
  static const Color errorContainerDark = Color(0xFF7F1D1D);
  static const Color onErrorContainerDark = Color(0xFFFEE2E2);

  // Outline dark
  static const Color outlineDark = Color(0xFF4B5563);
  static const Color outlineVariantDark = Color(0xFF374151);

  // Semantic Colors
  static const Color success = Color(0xFF10B981); // Green-500
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFD1FAE5);
  static const Color onSuccessContainer = Color(0xFF064E3B);

  static const Color warning = Color(0xFFF59E0B); // Amber-500
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF78350F);

  static const Color info = Color(0xFF3B82F6); // Blue-500
  static const Color onInfo = Color(0xFFFFFFFF);
  static const Color infoContainer = Color(0xFFDEF7FF);
  static const Color onInfoContainer = Color(0xFF1E3A8A);

  // Chat specific colors
  static const Color userMessageBg = Color(0xFF0891B2);
  static const Color userMessageText = Color(0xFFFFFFFF);
  static const Color assistantMessageBg = Color(0xFFF8FAFC);
  static const Color assistantMessageText = Color(0xFF334155);

  // Dark theme chat colors
  static const Color userMessageBgDark = Color(0xFF22D3EE);
  static const Color userMessageTextDark = Color(0xFF0F172A);
  static const Color assistantMessageBgDark = Color(0xFF374151);
  static const Color assistantMessageTextDark = Color(0xFFF1F5F9);

  // Document status colors
  static const Color activeStatus = success;
  static const Color expiredStatus = error;
  static const Color draftStatus = warning;

  // Gradient colors
  static const List<Color> primaryGradient = [
    Color(0xFF0891B2), // Cyan-600
    Color(0xFF14B8A6), // Teal-500
  ];

  static const List<Color> secondaryGradient = [
    Color(0xFF8B5CF6), // Violet-500
    Color(0xFFA855F7), // Purple-500
  ];

  // Chat quick action colors
  static const Color quickActionBg = Color(0xFFF1F5F9);
  static const Color quickActionBorder = Color(0xFFE2E8F0);
  static const Color quickActionText = Color(0xFF475569);

  // Document type colors
  static const Map<String, Color> documentTypeColors = {
    'Luật': Color(0xFF7C3AED), // Purple
    'Nghị định': Color(0xFF059669), // Emerald
    'Thông tư': Color(0xFF0891B2), // Cyan
    'Quyết định': Color(0xFFDC2626), // Red
    'Nghị quyết': Color(0xFFF59E0B), // Amber
  };

  // Utility colors
  static const Color shimmerBase = Color(0xFFF1F5F9);
  static const Color shimmerHighlight = Color(0xFFFFFFFF);

  static const Color divider = Color(0xFFE2E8F0);
  static const Color shadow = Color(0x1A000000);

  // Status colors with opacity
  static Color get successWithOpacity => success.withOpacity(0.1);
  static Color get errorWithOpacity => error.withOpacity(0.1);
  static Color get warningWithOpacity => warning.withOpacity(0.1);
  static Color get infoWithOpacity => info.withOpacity(0.1);
}

// Extension for color utilities
extension AppColorsExtension on Color {
  /// Convert color to Material color
  MaterialColor toMaterialColor() {
    final int red = this.red;
    final int green = this.green;
    final int blue = this.blue;

    final Map<int, Color> shades = {
      50: Color.fromRGBO(red, green, blue, .1),
      100: Color.fromRGBO(red, green, blue, .2),
      200: Color.fromRGBO(red, green, blue, .3),
      300: Color.fromRGBO(red, green, blue, .4),
      400: Color.fromRGBO(red, green, blue, .5),
      500: Color.fromRGBO(red, green, blue, .6),
      600: Color.fromRGBO(red, green, blue, .7),
      700: Color.fromRGBO(red, green, blue, .8),
      800: Color.fromRGBO(red, green, blue, .9),
      900: Color.fromRGBO(red, green, blue, 1),
    };

    return MaterialColor(value, shades);
  }

  /// Darken color by percentage
  Color darken([double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  /// Lighten color by percentage
  Color lighten([double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslLight =
        hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }
}

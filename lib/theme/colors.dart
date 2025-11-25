import 'package:flutter/material.dart';

/// App color palette with professional dark/light theme support
class AppColors {
  AppColors._();

  // Primary Brand Colors
  static const Color primaryTeal = Color(0xFF00BFA6);
  static const Color primaryTealLight = Color(0xFF5DF2D6);
  static const Color primaryTealDark = Color(0xFF008E76);

  // Accent Colors
  static const Color accentCyan = Color(0xFF00E5FF);
  static const Color accentOrange = Color(0xFFFF6D00);
  static const Color accentPurple = Color(0xFF7C4DFF);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0xFF81C784);
  static const Color error = Color(0xFFEF5350);
  static const Color errorLight = Color(0xFFE57373);
  static const Color warning = Color(0xFFFFB74D);
  static const Color warningDark = Color(0xFFF57C00);
  static const Color info = Color(0xFF29B6F6);

  // Dark Theme Colors
  static const Color darkBackground = Color(0xFF0D1117);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkSurfaceVariant = Color(0xFF21262D);
  static const Color darkCard = Color(0xFF1C2128);
  static const Color darkBorder = Color(0xFF30363D);
  static const Color darkDivider = Color(0xFF21262D);

  // Dark Theme Text Colors
  static const Color darkTextPrimary = Color(0xFFF0F6FC);
  static const Color darkTextSecondary = Color(0xFF8B949E);
  static const Color darkTextTertiary = Color(0xFF6E7681);
  static const Color darkTextDisabled = Color(0xFF484F58);

  // Light Theme Colors
  static const Color lightBackground = Color(0xFFF6F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF3F4F6);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFD0D7DE);
  static const Color lightDivider = Color(0xFFD8DEE4);

  // Light Theme Text Colors
  static const Color lightTextPrimary = Color(0xFF1F2328);
  static const Color lightTextSecondary = Color(0xFF57606A);
  static const Color lightTextTertiary = Color(0xFF6E7781);
  static const Color lightTextDisabled = Color(0xFF8C959F);

  // Log Colors (for terminal panel)
  static const Color logSuccess = Color(0xFF3FB950);
  static const Color logError = Color(0xFFF85149);
  static const Color logWarning = Color(0xFFD29922);
  static const Color logInfo = Color(0xFF58A6FF);
  static const Color logCommand = Color(0xFFA371F7);
  static const Color logTimestamp = Color(0xFF6E7681);

  // App Status Colors
  static const Color appEnabled = Color(0xFF3FB950);
  static const Color appDisabled = Color(0xFFF85149);
  static const Color appSystem = Color(0xFFD29922);
  static const Color appUser = Color(0xFF58A6FF);

  // Category Colors
  static const Color categoryGoogle = Color(0xFF4285F4);
  static const Color categorySamsung = Color(0xFF1428A0);
  static const Color categorySocial = Color(0xFFE91E63);
  static const Color categorySystem = Color(0xFF607D8B);
  static const Color categoryCarrier = Color(0xFFFF5722);
  static const Color categoryOther = Color(0xFF9E9E9E);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryTeal, accentCyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [darkBackground, darkSurface],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [success, successLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shadows
  static List<BoxShadow> get cardShadowDark => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.3),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get cardShadowLight => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get elevatedShadowDark => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.4),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get elevatedShadowLight => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];
}


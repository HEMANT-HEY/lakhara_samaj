import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFE05C1A);
  static const Color primaryLight = Color(0xFFFF7B34);
  static const Color primaryDark = Color(0xFFB84A12);
  static const Color maroon = Color(0xFF8B0000);
  static const Color maroonLight = Color(0xFFAA1A1A);
  static const Color gold = Color(0xFFFFB347);
  static const Color goldDark = Color(0xFFE8920A);
  static const Color bg = Color(0xFF0A0300);
  static const Color bgSecondary = Color(0xFF140600);
  static const Color surface = Color(0xFF1E0B00);
  static const Color card = Color(0xFF2A1100);
  static const Color textPrimary = Color(0xFFFFF8F0);
  static const Color textSecondary = Color(0xFFCCAA88);
  static const Color textHint = Color(0xFF8A6A50);
  static const Color divider = Color(0xFF3D2010);
  static const Color border = Color(0xFF5D3A1A);
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFFF5252);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF8B0000), Color(0xFFE05C1A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFF0A0300), Color(0xFF1E0800), Color(0xFF0A0300)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFB347), Color(0xFFE05C1A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF2A1100), Color(0xFF1A0800)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.maroon,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.bg,
      textTheme: ThemeData.dark().textTheme
          .apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}

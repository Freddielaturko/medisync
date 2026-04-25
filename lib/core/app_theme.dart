import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.background,

      textTheme: const TextTheme(
        displayLarge:   TextStyle(fontSize: 32, fontWeight: FontWeight.bold,   color: AppColors.textPrimary),
        headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w600,   color: AppColors.textPrimary),
        titleLarge:     TextStyle(fontSize: 22, fontWeight: FontWeight.w600,   color: AppColors.textPrimary),
        bodyLarge:      TextStyle(fontSize: 18, fontWeight: FontWeight.normal, color: AppColors.textPrimary),
        bodyMedium:     TextStyle(fontSize: 16, fontWeight: FontWeight.normal, color: AppColors.textSecondary),
        labelLarge:     TextStyle(fontSize: 18, fontWeight: FontWeight.w600,   color: Colors.white),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.textHint),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        labelStyle: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF0B132B);
  static const primary = Color(0xFF5BC0BE);
  static const card = Color(0xFF1C2541);
  static const secondary = Color(0xFF3A506B);
  static const text = Color(0xFFB8C4D9);
  static const sos = Color(0xFFD92D20);
}

class AppTheme {
  static final darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.card,
      error: AppColors.sos,
    ),
  );

  static final lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF4F7FA),
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.background,
      secondary: AppColors.secondary,
      surface: Colors.white,
      onSurface: AppColors.background,
      error: AppColors.sos,
    ),
  );
}

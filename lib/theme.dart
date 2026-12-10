import 'package:material_ui/material_ui.dart';


class AppColors {
  static const Color primary = Color(0xFF285943); // Forest Green
  static const Color secondary = Color(0xFFA8BFA3); // Sage Green
  static const Color background = Color(0xFFF7F7F0); // Warm Off-white
  static const Color surface = Color(0xFFFFFFFF); // White
  static const Color accent = Color(0xFFB58B63); // Earthy Brown
  static const Color textMain = Color(0xFF26332D); // Dark Charcoal
  static const Color textSecondary = Color(0xFF5F6B63); // Muted Grey
}


ThemeData buildTheme() {
  return ThemeData(
    fontFamily: 'Nunito',
    scaffoldBackgroundColor: AppColors.background,

    // Main colour scheme
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.secondary,
      onSecondary: AppColors.textMain,
      tertiary: AppColors.accent,
      surface: AppColors.surface,
      onSurface: AppColors.textMain,
    ),

    // Text styles used across the app
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: AppColors.textMain,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.textMain,
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        color: AppColors.textMain,
      ),
      bodySmall: TextStyle(
        fontSize: 13,
        color: AppColors.textSecondary,
      ),
    ),

    // Top bar
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
    ),

    // Cards: rounded with a very light shadow
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 1,
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    // Buttons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    // Text fields
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.secondary),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.secondary),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    ),

    // Bottom navigation bar
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
    ),
  );
}
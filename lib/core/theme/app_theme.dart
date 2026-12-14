import 'package:flutter/material.dart';
import 'package:fluxo_caixa/core/theme/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.deepNight,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.neonPink,
        secondary: AppColors.tropicalTeal,
        tertiary: AppColors.electricPurple,
        surface: AppColors.coralSunset,
        error: AppColors.sunsetOrange,
        onPrimary: Colors.white,
        onSecondary: AppColors.deepNight,
        onSurface: Colors.white,
        surfaceContainerHighest: AppColors.nightCard,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.deepNight,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.coralSunset,
        indicatorColor: AppColors.neonPink.withValues(alpha: 0.25),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.neonPink,
            );
          }
          return const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.neonPink, size: 24);
          }
          return const IconThemeData(color: Colors.white70, size: 24);
        }),
      ),
      cardTheme: CardThemeData(
        color: AppColors.nightCard,
        elevation: 2,
        shadowColor: AppColors.electricPurple.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: BorderSide(
            color: AppColors.electricPurple.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.nightCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.electricPurple.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.electricPurple.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.neonPink, width: 2),
        ),
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIconColor: AppColors.tropicalTeal,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.neonPink,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.neonPink,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.nightCard,
        selectedColor: AppColors.neonPink,
        labelStyle: const TextStyle(color: Colors.white),
        secondaryLabelStyle: const TextStyle(color: Colors.white),
        side: BorderSide(color: AppColors.electricPurple.withValues(alpha: 0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  static ThemeData get light {
    // Para manter a vibração do tema Vice City mesmo no tema claro,
    // usamos fundos claros com toques marcantes de Neon Pink e Tropical Teal
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF6F8FD),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.electricPurple,
        primary: AppColors.neonPink,
        secondary: AppColors.tropicalTeal,
        tertiary: AppColors.electricPurple,
        surface: Colors.white,
        error: AppColors.sunsetOrange,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF6F8FD),
        foregroundColor: AppColors.coralSunset,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: AppColors.coralSunset,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.neonPink.withValues(alpha: 0.15),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: BorderSide(
            color: AppColors.electricPurple.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.neonPink,
        foregroundColor: Colors.white,
      ),
    );
  }
}

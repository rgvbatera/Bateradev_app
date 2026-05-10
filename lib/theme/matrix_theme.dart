import 'package:flutter/material.dart';

class MatrixTheme {
  // Cores principais
  static const Color background = Color(0xFF190032);
  static const Color backgroundDark = Color(0xFF0d001a);
  static const Color primaryGreen = Color(0xFFa0e8b0);
  static const Color secondaryGreen = Color(0xFFc8e6c9);
  static const Color accentPurple = Color(0xFFb388dd);
  static const Color textGreen = Color(0xFFa0e8b0);
  static const Color cardBackground = Color(0xFF2a0050);
  static const Color cardBorder = Color(0xFF4a0080);

  // Tema completo
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    primaryColor: primaryGreen,
    colorScheme: const ColorScheme.dark(
      primary: primaryGreen,
      secondary: accentPurple,
      surface: cardBackground,
      onPrimary: background,
      onSecondary: Colors.white,
      onSurface: textGreen,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: backgroundDark,
      foregroundColor: primaryGreen,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Orbitron',
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: primaryGreen,
      ),
    ),
    cardTheme: CardThemeData(
      color: cardBackground,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: cardBorder, width: 1),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryGreen,
        foregroundColor: background,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(
          fontFamily: 'ShareTechMono',
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: primaryGreen),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: backgroundDark,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: cardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: cardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryGreen, width: 2),
      ),
      labelStyle: const TextStyle(color: secondaryGreen),
      hintStyle: TextStyle(color: secondaryGreen.withOpacity(0.5)),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Orbitron',
        color: primaryGreen,
        fontSize: 32,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Orbitron',
        color: primaryGreen,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: TextStyle(
        fontFamily: 'ShareTechMono',
        color: textGreen,
        fontSize: 20,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'ShareTechMono',
        color: secondaryGreen,
        fontSize: 16,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'ShareTechMono',
        color: secondaryGreen,
        fontSize: 14,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: backgroundDark,
      selectedItemColor: primaryGreen,
      unselectedItemColor: accentPurple,
      type: BottomNavigationBarType.fixed,
    ),
    iconTheme: const IconThemeData(color: primaryGreen),
  );

  // Decorações reutilizáveis
  static BoxDecoration get glowBox => BoxDecoration(
    color: cardBackground,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: primaryGreen.withOpacity(0.5), width: 1),
    boxShadow: [
      BoxShadow(
        color: primaryGreen.withOpacity(0.2),
        blurRadius: 10,
        spreadRadius: 2,
      ),
    ],
  );

  static BoxDecoration get gradientBackground => const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [backgroundDark, background],
    ),
  );
}

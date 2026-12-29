import 'package:flutter/material.dart';

// Darva official brand identity (Brand Guidelines, Dimeh Design Studio):
// Mid Mauve #946C73, Dusty Pink #D7B2AE, Deep Mauve #6A4C4B,
// Pearl Beige #E8DACF, Off-White #F5EEE8, Champagne Gold #BB9C65.
// Typography: Butler (Latin headings), Snaga Arabic (Arabic text),
// Palace Script / Quiverleaf (script accents).
class DarvaColors {
  static const white = Color(0xFFF5EEE8); // Off-White
  static const purple = Color(0xFF946C73); // Mid Mauve (primary)
  static const purpleDark = Color(0xFF6A4C4B); // Deep Mauve
  static const mauve = Color(0xFFD7B2AE); // Dusty Pink
  static const mauveDark = Color(0xFF946C73);
  static const gold = Color(0xFFBB9C65); // Champagne Gold
  static const cream = Color(0xFFF5EEE8); // Off-White
  static const lilac = Color(0xFFE8DACF); // Pearl Beige
  static const text = Color(0xFF6A4C4B); // Deep Mauve
  static const muted = Color(0xFF946C73); // Mid Mauve
}

ThemeData darvaTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: DarvaColors.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: DarvaColors.purple,
      primary: DarvaColors.purple,
      secondary: DarvaColors.gold,
      surface: DarvaColors.cream,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: DarvaColors.cream,
      foregroundColor: DarvaColors.purpleDark,
      elevation: 0,
      centerTitle: true,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: DarvaColors.cream,
      indicatorColor: DarvaColors.lilac,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 12, color: DarvaColors.purpleDark),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: DarvaColors.purple,
        foregroundColor: DarvaColors.cream,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
  );
}

import 'package:flutter/material.dart';

class AppTheme {
  // ── Core palette ──────────────────────────────────────────────────────────
  static const Color primaryColor   = Color(0xFF6C63FF);   // electric violet
  static const Color primaryLight   = Color(0xFF8B85FF);
  static const Color secondaryColor = Color(0xFFFF6584);   // coral pink
  static const Color accentColor    = Color(0xFFFF6584);
  static const Color mintAccent     = Color(0xFF00E5CC);   // teal mint
  static const Color amberAccent    = Color(0xFFFFB347);   // warm amber

  // ── Gradient sets ─────────────────────────────────────────────────────────
  static const List<Color> headerGradient = [Color(0xFF6C63FF), Color(0xFFFF6584)];
  static const List<Color> todayGradient  = [Color(0xFF6C63FF), Color(0xFFFF6584)];
  static const List<Color> cardGradientA  = [Color(0xFF6C63FF), Color(0xFF9B59B6)];
  static const List<Color> cardGradientB  = [Color(0xFFFF6584), Color(0xFFFFB347)];
  static const List<Color> cardGradientC  = [Color(0xFF00E5CC), Color(0xFF6C63FF)];

  // ── Light surfaces ────────────────────────────────────────────────────────
  static const Color surfaceColor = Color(0xFFF0EFFF);
  static const Color cardColor    = Colors.white;
  static const Color lightBg      = Color(0xFFF5F4FF);

  // ── Dark surfaces ─────────────────────────────────────────────────────────
  static const Color darkBg      = Color(0xFF0D0C1E);
  static const Color darkSurface = Color(0xFF161528);
  static const Color darkCard    = Color(0xFF1E1C35);
  static const Color darkBorder  = Color(0xFF2A2845);

  // ── Themes ────────────────────────────────────────────────────────────────
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
      primary: primaryColor,
      secondary: secondaryColor,
      surface: surfaceColor,
    ),
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: lightBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF1A1A2E),
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Color(0xFF1A1A2E), fontSize: 20,
        fontWeight: FontWeight.w800, letterSpacing: -0.5,
      ),
    ),
    cardTheme: CardThemeData(
      color: cardColor, elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor, foregroundColor: Colors.white,
        elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: const Color(0xFFF0EFFF),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDDDBFF))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDDDBFF))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryColor, width: 1.5)),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor, brightness: Brightness.dark,
      primary: primaryLight, secondary: secondaryColor,
      surface: darkSurface, onSurface: Colors.white,
    ),
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: darkBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: darkSurface, foregroundColor: Colors.white, elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white, fontSize: 20,
        fontWeight: FontWeight.w800, letterSpacing: -0.5,
      ),
    ),
    cardTheme: CardThemeData(
      color: darkCard, elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor, foregroundColor: Colors.white,
        elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: darkCard,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkBorder)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkBorder)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryLight, width: 1.5)),
      hintStyle: TextStyle(color: Colors.white.withOpacity(0.35)),
      labelStyle: const TextStyle(color: Colors.white70),
    ),
  );
}
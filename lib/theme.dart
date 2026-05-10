import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ------------------------------------------------
/// REWARDLY PREMIUM THEME SYSTEM
/// ------------------------------------------------

class RewardlyTheme {
  // Brand Colors
  static const Color primary = Color(0xFF8A2BE2); // Purple
  static const Color accent = Color(0xFFFFC107); // Amber
  static const Color gradientStart = Color(0xFF8A2BE2);
  static const Color gradientMid = Color(0xFF6A5CFF);
  static const Color gradientEnd = Color(0xFF00D1FF);

  static LinearGradient headerGradient = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      gradientStart,
      gradientMid,
      gradientEnd,
    ],
  );

  /// TEXT STYLE SYSTEM (Inter applied globally)
  static TextStyle titleLarge = GoogleFonts.inter(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static TextStyle titleMedium = GoogleFonts.inter(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static TextStyle bodyLarge = GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: Colors.white,
  );

  static TextStyle bodyMedium = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: Colors.white70,
  );

  static TextStyle bodySmall = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: Colors.white60,
  );

  // WHITE TEXT USED ON DARK SURFACES
  static TextStyle darkTitle = GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static TextStyle darkBody = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: Colors.white70,
  );

  /// PRIMARY BUTTON STYLE
  static ButtonStyle primaryButton = ElevatedButton.styleFrom(
    backgroundColor: accent,
    foregroundColor: Colors.black,
    elevation: 3,
    minimumSize: const Size(double.infinity, 52),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    textStyle: GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
  );

  /// CATEGORY CHIP STYLE
  static BoxDecoration chipDecoration = BoxDecoration(
    color: Colors.white.withValues(alpha: 0.15),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: Colors.white24),
  );

  /// DARK THEME BASE
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0F0F0F),
    colorScheme: const ColorScheme.dark(
      primary: primary,
      secondary: accent,
    ),
    useMaterial3: true,

    textTheme: TextTheme(
      headlineLarge: titleLarge,
      headlineMedium: titleMedium,
      bodyLarge: bodyLarge,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
    ),
  );
}

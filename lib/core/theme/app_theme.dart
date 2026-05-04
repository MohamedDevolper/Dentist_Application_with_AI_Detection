import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Medical-Tech Color Palette
  static const Color primaryTeal = Color(0xFF008080);
  static const Color darkTeal = Color(0xFF004D4D);
  static const Color mintGreen = Color(0xFF20B2AA);
  static const Color alertCoral = Color(0xFFFF6F61);
  static const Color backgroundSoft = Color(0xFFF5F7F8);
  static const Color pureWhite = Colors.white;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: backgroundSoft,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryTeal,
        primary: primaryTeal,
        secondary: mintGreen,
        error: alertCoral,
        background: backgroundSoft,
        surface: pureWhite,
      ),
      textTheme: GoogleFonts.poppinsTextTheme().copyWith(
        displayLarge: GoogleFonts.poppins(color: darkTeal, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.poppins(color: darkTeal, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.poppins(color: Colors.black87),
        bodyMedium: GoogleFonts.poppins(color: Colors.black54),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundSoft,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: darkTeal),
        titleTextStyle: GoogleFonts.poppins(
          color: darkTeal,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BrutColors {
  // June Palette (App-wide base colors)
  static const Color kSweetDaisy = Color(0xFFFFFBF0); // Primary background
  static const Color kHoneysuckle = Color(0xFFFEDC7B); // Primary Accent (XP bars, CTAs)
  static const Color kFuzzyPeach = Color(0xFFF49069); // Secondary Accent
  static const Color kMossGreen = Color(0xFF708240); // Success, Streaks, Checkboxes
  static const Color kSage = Color(0xFFABBA72); // Low priority, secondary labels
  static const Color kCoralBlush = Color(0xFFDF6149); // Danger, overdue
  static const Color kBlack = Color(0xFF1A1A1A); // Borders, shadows, text
}

class BrutStyles {
  // Neobrutalist Rules applied globally
  static const double borderWidth = 2.5;
  
  static final Border brutBorder = Border.all(
    color: BrutColors.kBlack,
    width: borderWidth,
  );

  static final BorderRadius zeroRadius = BorderRadius.circular(0);

  static const List<BoxShadow> brutShadow = [
    BoxShadow(
      color: BrutColors.kBlack,
      offset: Offset(4, 4),
      blurRadius: 0,
      spreadRadius: 0,
    ),
  ];
}

class BrutTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      scaffoldBackgroundColor: BrutColors.kSweetDaisy,
      colorScheme: const ColorScheme.light(
        primary: BrutColors.kHoneysuckle,
        secondary: BrutColors.kFuzzyPeach,
        surface: BrutColors.kSweetDaisy,
        error: BrutColors.kCoralBlush,
        onPrimary: BrutColors.kBlack,
        onSecondary: BrutColors.kBlack,
        onSurface: BrutColors.kBlack,
        onError: BrutColors.kSweetDaisy,
      ),
      textTheme: TextTheme(
        // Headlines -> Archivo Black (Weight 900)
        displayLarge: GoogleFonts.archivoBlack(color: BrutColors.kBlack, fontSize: 48, fontWeight: FontWeight.w900),
        displayMedium: GoogleFonts.archivoBlack(color: BrutColors.kBlack, fontSize: 36, fontWeight: FontWeight.w900),
        headlineLarge: GoogleFonts.archivoBlack(color: BrutColors.kBlack, fontSize: 28, fontWeight: FontWeight.w900),
        headlineMedium: GoogleFonts.archivoBlack(color: BrutColors.kBlack, fontSize: 24, fontWeight: FontWeight.w900),
        headlineSmall: GoogleFonts.archivoBlack(color: BrutColors.kBlack, fontSize: 20, fontWeight: FontWeight.w900),
        
        // Body / Monospace -> Space Mono
        bodyLarge: GoogleFonts.spaceMono(color: BrutColors.kBlack, fontSize: 16),
        bodyMedium: GoogleFonts.spaceMono(color: BrutColors.kBlack, fontSize: 14),
        bodySmall: GoogleFonts.spaceMono(color: BrutColors.kBlack, fontSize: 12),
        labelLarge: GoogleFonts.spaceMono(color: BrutColors.kBlack, fontSize: 14, fontWeight: FontWeight.w700), // Buttons
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
          TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
        },
      ),
      useMaterial3: true,
    );
  }
}

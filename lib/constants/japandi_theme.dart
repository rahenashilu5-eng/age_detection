import 'package:flutter/material.dart';

class JapandiColors {
  // Core neutrals - warm, calm palette
  static const primaryBeige = Color(0xFFF5F0E6);      // Warm off-white
  static const lightWood = Color(0xFFD4C5B0);           // Light oak wood
  static const sageGreen = Color(0xFF8FA880);             // Muted natural green
  static const warmGray = Color(0xFF5C5750);             // Soft dark text
  static const cream = Color(0xFFFEFCF7);                // Card surfaces
  static const terracotta = Color(0xFFC49170);            // Muted warning
  static const stoneGray = Color(0xFFE8E4DD);            // Subtle borders
  static const mistGray = Color(0xFFF0EDE8);            // Alternative surface
}

class JapandiTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: JapandiColors.sageGreen,
          onPrimary: Colors.white,
          secondary: JapandiColors.lightWood,
          onSecondary: JapandiColors.warmGray,
          surface: JapandiColors.cream,
          onSurface: JapandiColors.warmGray,
          error: JapandiColors.terracotta,
          onError: Colors.white,
          outline: JapandiColors.stoneGray,
        ),
        scaffoldBackgroundColor: JapandiColors.primaryBeige,
        fontFamily: 'Inter',

        // AppBar - minimal, no elevation
        appBarTheme: AppBarTheme(
          elevation: 0,
          backgroundColor: JapandiColors.primaryBeige,
          foregroundColor: JapandiColors.warmGray,
          centerTitle: true,
          titleTextStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w300,
            color: JapandiColors.warmGray,
            letterSpacing: 1.0,
          ),
        ),

        // Cards - soft, warm, minimal elevation
        cardTheme: CardThemeData(
          elevation: 0,
          color: JapandiColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: JapandiColors.stoneGray, width: 0.5),
          ),
          margin: EdgeInsets.zero,
        ),

        // Elevated buttons - sage green, rounded
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: JapandiColors.sageGreen,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.5,
            ),
          ),
        ),

        // Outlined/Text buttons - warm, minimal
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: JapandiColors.warmGray,
            side: const BorderSide(color: JapandiColors.stoneGray, width: 1),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.5,
            ),
          ),
        ),

        // Text button
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: JapandiColors.warmGray,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),

        // Progress indicator
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: JapandiColors.sageGreen,
          linearTrackColor: JapandiColors.stoneGray,
          linearMinHeight: 2,
        ),

        // Icon theme
        iconTheme: const IconThemeData(
          color: JapandiColors.warmGray,
          size: 20,
        ),
      );
}

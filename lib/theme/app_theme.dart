import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Every colour of the app lives here, so the look stays consistent.
class AppColors {
  static const bg = Color(0xFF0B0713);
  static const surface = Color(0xFF171026);
  static const primary = Color(0xFF8B5CF6);
  static const secondary = Color(0xFFFF4D8D);
  static const accent = Color(0xFF29E7CD);
  static const text = Color(0xFFF5F2FF);
  static const muted = Color(0xFF9A93B5);
  static const mutedDeep = Color(0xFF2A2340);
  static const primaryGlow = Color(0x668B5CF6);

  static const gradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const bgGradient = LinearGradient(
    colors: [Color(0xFF1B0F2E), Color(0xFF0B0713), Color(0xFF12081C)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const scrim = LinearGradient(
    colors: [Color(0xB30B0713), Color(0xE60B0713)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

/// Shared text styles. Google Fonts downloads Outfit once, then caches it.
class AppText {
  static final hero = GoogleFonts.outfit(
    fontSize: 27,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
    letterSpacing: -0.4,
  );

  static final songTitle = GoogleFonts.outfit(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
  );

  static final title = GoogleFonts.outfit(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );

  static final caption = GoogleFonts.outfit(
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    color: AppColors.muted,
  );

  static final lyric = GoogleFonts.outfit(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.muted,
  );

  static final lyricActive = GoogleFonts.outfit(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
  );
}

ThemeData buildTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
    ),
    textTheme: GoogleFonts.outfitTextTheme(base.textTheme).apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    iconTheme: const IconThemeData(color: AppColors.text),
    sliderTheme: base.sliderTheme.copyWith(
      trackHeight: 4,
      activeTrackColor: AppColors.accent,
      inactiveTrackColor: AppColors.mutedDeep,
      thumbColor: AppColors.accent,
      overlayColor: AppColors.primaryGlow,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.surface,
      contentTextStyle: TextStyle(color: AppColors.text),
    ),
  );
}

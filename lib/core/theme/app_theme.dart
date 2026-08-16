import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design direction: "signal in the dark" — a near-black field that reads
/// like an offline radio/security console, not a chat-app clone. The mesh
/// accent (teal-green) stands for an active nearby signal; violet stands
/// for cryptographic material; amber is reserved for time pressure
/// (session countdowns) so it never gets diluted by decorative use.
class AppColors {
  AppColors._();

  static const bg = Color(0xFF0A0E13);
  static const surface = Color(0xFF121821);
  static const surfaceRaised = Color(0xFF1A2230);
  static const divider = Color(0xFF232C3A);

  static const textPrimary = Color(0xFFE8ECF1);
  static const textMuted = Color(0xFF8B96A5);
  static const textFaint = Color(0xFF57626F);

  // Signature accent: an active nearby signal.
  static const signal = Color(0xFF35E0A1);
  static const signalDim = Color(0xFF1E7A5A);

  // Cryptographic / key material.
  static const crypto = Color(0xFF8B7CFF);

  // Reserved strictly for expiry/time-pressure UI.
  static const amber = Color(0xFFFFB454);

  static const danger = Color(0xFFFF5C6C);
}

class AppFonts {
  AppFonts._();

  static TextStyle display = GoogleFonts.spaceGrotesk();
  static TextStyle body = GoogleFonts.inter();
  static TextStyle mono = GoogleFonts.ibmPlexMono();
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: base.colorScheme.copyWith(
        surface: AppColors.surface,
        primary: AppColors.signal,
        secondary: AppColors.crypto,
        error: AppColors.danger,
      ),
      dividerColor: AppColors.divider,
      textTheme: base.textTheme
          .apply(
            bodyColor: AppColors.textPrimary,
            displayColor: AppColors.textPrimary,
          )
          .copyWith(
            displayLarge: AppFonts.display.copyWith(
              fontSize: 34,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
              color: AppColors.textPrimary,
            ),
            headlineMedium: AppFonts.display.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            titleMedium: AppFonts.display.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            bodyLarge: AppFonts.body.copyWith(
              fontSize: 15,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
            bodyMedium: AppFonts.body.copyWith(
              fontSize: 13,
              color: AppColors.textMuted,
              height: 1.4,
            ),
            labelSmall: AppFonts.mono.copyWith(
              fontSize: 12,
              color: AppColors.textMuted,
              letterSpacing: 0.5,
            ),
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.divider),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.signal,
          foregroundColor: Colors.black,
          textStyle: AppFonts.display.copyWith(fontWeight: FontWeight.w600),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.divider),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceRaised,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

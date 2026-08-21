import 'package:flutter/material.dart';

class ClarionColors {
  static const canvas = Color(0xFFF2F2F7);
  static const card = Color(0xFFFFFFFF);
  static const frost = Color(0xFFF7F7F8);
  static const water = Color(0xFFEEF5FA);
  static const waterDeep = Color(0xFFE4F0F8);
  static const ink = Color(0xFF1C1C1E);
  static const inkStrong = Color(0xFF000000);
  static const muted = Color(0xFF8E8E93);
  static const accent = Color(0xFF007AFF);
  static const accentSoft = Color(0xFF8B7CFF);
  static const playTop = Color(0xFF9BDBF6);
  static const playBottom = Color(0xFF4B9FD6);
  static const white = Color(0xFFFFFFFF);
  static const shadow = Color(0xFFD1D1D6);
  static const record = Color(0xFFFF3B30);
  static const danger = Color(0xFFFF3B30);
  static const success = Color(0xFF34C759);
  static const gold = Color(0xFFFFCC00);
  static const goldSoft = Color(0xFFFFD60A);
  static const search = Color(0xFFE8E8ED);
  static const hairline = Color(0xFFC6C6C8);
  static const night = Color(0xFF070B18);
  static const nightSoft = Color(0xFF101628);
  static const nightBar = Color(0xFF161C2E);
  static const waveHi = Color(0xFFC6BBFF);
  static const waveMid = Color(0xFF7B6CFF);
  static const waveLo = Color(0xFF3A2FA8);
  static const pauseBlue = Color(0xFF3B7CFF);
}

class ClarionTheme {
  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: ClarionColors.accent,
      onPrimary: Colors.white,
      secondary: ClarionColors.accentSoft,
      surface: ClarionColors.canvas,
      onSurface: ClarionColors.ink,
      error: ClarionColors.danger,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: Colors.transparent,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: ClarionColors.ink,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ClarionColors.inkStrong,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ClarionColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: ClarionColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: ClarionColors.card,
        surfaceTintColor: Colors.transparent,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return ClarionColors.accent;
          return ClarionColors.muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return ClarionColors.accent.withOpacity(0.35);
          }
          return ClarionColors.shadow;
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ClarionColors.search,
        hintStyle: const TextStyle(color: ClarionColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.8,
          color: ClarionColors.inkStrong,
        ),
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: ClarionColors.inkStrong,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w600,
          color: ClarionColors.inkStrong,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w600,
          color: ClarionColors.ink,
        ),
        bodyLarge: TextStyle(color: ClarionColors.ink, height: 1.35),
        bodyMedium: TextStyle(color: ClarionColors.ink, height: 1.4),
        bodySmall: TextStyle(color: ClarionColors.muted, height: 1.35),
        labelLarge: TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: ClarionColors.ink,
        ),
      ),
    );
  }

  /// Kept for older tests and any explicit dark preview.
  static ThemeData get dark => light;
}

import 'package:flutter/material.dart';

class ClarionColors {
  static const ink = Color(0xFF0A0C10);
  static const inkElevated = Color(0xFF12161D);
  static const panel = Color(0xFF171C24);
  static const panelStrong = Color(0xFF1E2530);
  static const line = Color(0xFF2A3240);
  static const gold = Color(0xFFD4A054);
  static const goldSoft = Color(0xFFE8C48A);
  static const copper = Color(0xFFC46A3A);
  static const record = Color(0xFFE23B3B);
  static const cream = Color(0xFFF3EDE2);
  static const muted = Color(0xFF8B93A7);
  static const danger = Color(0xFFFF6B6B);
  static const success = Color(0xFF7CDBB0);
}

class ClarionTheme {
  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: ClarionColors.gold,
      onPrimary: ClarionColors.ink,
      secondary: ClarionColors.goldSoft,
      surface: ClarionColors.ink,
      onSurface: ClarionColors.cream,
      error: ClarionColors.danger,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: ClarionColors.ink,
      canvasColor: ClarionColors.ink,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: ClarionColors.ink,
        foregroundColor: ClarionColors.cream,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ClarionColors.panelStrong,
        contentTextStyle: const TextStyle(color: ClarionColors.cream),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ClarionColors.panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return ClarionColors.gold;
          return ClarionColors.muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return ClarionColors.gold.withOpacity(0.35);
          }
          return ClarionColors.line;
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ClarionColors.panel,
        hintStyle: const TextStyle(color: ClarionColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ClarionColors.gold, width: 1.2),
        ),
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.8,
          color: ClarionColors.cream,
        ),
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: ClarionColors.cream,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w600,
          color: ClarionColors.cream,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w600,
          color: ClarionColors.cream,
        ),
        bodyLarge: TextStyle(color: ClarionColors.cream, height: 1.35),
        bodyMedium: TextStyle(color: ClarionColors.cream, height: 1.4),
        bodySmall: TextStyle(color: ClarionColors.muted, height: 1.35),
        labelLarge: TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: ClarionColors.cream,
        ),
      ),
    );
  }
}

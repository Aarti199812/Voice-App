import 'package:flutter/material.dart';

class ClarionColors {
  static const canvas = Color(0xFFE6EBEF);
  static const card = Color(0xFFF4F6F8);
  static const water = Color(0xFFC5E0F4);
  static const waterDeep = Color(0xFFB7D6EE);
  static const ink = Color(0xFF4A6A82);
  static const inkStrong = Color(0xFF3A586E);
  static const muted = Color(0xFF8AA6BA);
  static const accent = Color(0xFF5AA3D6);
  static const accentSoft = Color(0xFF8ED0F0);
  static const playTop = Color(0xFF9BDBF6);
  static const playBottom = Color(0xFF4B9FD6);
  static const white = Color(0xFFFFFFFF);
  static const shadow = Color(0xFFC5CED8);
  static const record = Color(0xFFE24B4B);
  static const danger = Color(0xFFE05656);
  static const success = Color(0xFF5CBC9A);
  static const gold = Color(0xFFE0B15A);
  static const goldSoft = Color(0xFFE8C48A);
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
      scaffoldBackgroundColor: ClarionColors.canvas,
      canvasColor: ClarionColors.canvas,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: ClarionColors.canvas,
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
        fillColor: const Color(0xFFDDE3EA),
        hintStyle: const TextStyle(color: ClarionColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: ClarionColors.accent, width: 1.2),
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

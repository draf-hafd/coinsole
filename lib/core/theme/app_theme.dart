import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';

/// Deep Obsidian dark theme (Material 3) for Coinsole.
///
/// Font IBM Plex Mono dibundel di `assets/fonts/` (keluarga `IBMPlexMono`),
/// tidak ada unduhan font saat runtime.

class AppTheme {
  AppTheme._();

  static const String fontFamily = 'IBMPlexMono';

  /// Tanpa sorotan saat ditekan; status lain (fokus, hover) memakai bawaan.
  static final WidgetStateProperty<Color?> _noPressOverlay =
      WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.pressed) ? Colors.transparent : null,
      );

  /// Umpan balik tekan tombol bawaan Material: teks atau ikonnya meredup dari
  /// [color] tanpa kotak sorotan; status lain memakai bawaan.
  static ButtonStyle pressStyle(Color color) => ButtonStyle(
    overlayColor: _noPressOverlay,
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed)
          ? color.withValues(alpha: 0.6)
          : null,
    ),
  );

  static ThemeData get dark {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primary,
      onPrimary: AppColors.textDark,
      secondary: AppColors.primary,
      onSecondary: AppColors.textDark,
      error: AppColors.expense,
      onError: AppColors.textDark,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      surfaceContainerHighest: AppColors.surfaceVariant,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.background,
      // Umpan balik tekan ada di `AppPressable`, bukan percikan Material.
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      textButtonTheme: TextButtonThemeData(
        style: pressStyle(AppColors.primary),
      ),
      // Tanpa warna: `foregroundColor` di sini membuat IconButton mengabaikan
      // warna ikon warisannya. Pasang `pressStyle` di tombolnya.
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(overlayColor: _noPressOverlay),
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: fontFamily,
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        // AppBar pakai jalur titleTextStyle sendiri (bukan textTheme),
        // jadi font mono harus diset eksplisit di sini.
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSizing.radiusCard)),
          side: BorderSide(color: AppColors.border),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppSizing.radiusModal),
          ),
          side: BorderSide(color: AppColors.border),
        ),
      ),
      // Input: sudut tajam + garis border, emas saat fokus, merah saat error.
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: AppColors.expense),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: AppColors.expense, width: 2),
        ),
      ),
      // Dark, sharp-cornered calendar matching the pixel cards: yellow selected
      // day, primary-outlined "today", hard border.
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.zero,
        ),
        headerBackgroundColor: AppColors.surfaceVariant,
        headerForegroundColor: AppColors.textPrimary,
        weekdayStyle: const TextStyle(color: AppColors.textSecondary),
        dayStyle: const TextStyle(color: AppColors.textPrimary),
        dividerColor: AppColors.border,
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.textDark;
          if (states.contains(WidgetState.disabled)) return AppColors.textMuted;
          return AppColors.textPrimary;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.primary
              : null;
        }),
        dayOverlayColor: _noPressOverlay,
        yearOverlayColor: _noPressOverlay,
        dayShape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
        todayForegroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.textDark
              : AppColors.primary;
        }),
        todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.primary
              : null;
        }),
        todayBorder: const BorderSide(color: AppColors.primary),
        yearForegroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.textDark
              : AppColors.textPrimary;
        }),
        yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.primary
              : null;
        }),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

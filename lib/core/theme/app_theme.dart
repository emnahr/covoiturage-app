import 'package:flutter/material.dart';

abstract final class AppColors {
  static const ink = Color(0xFF1B1835);
  static const inkForeground = Color(0xFFFBF6EC);
  static const sun = Color(0xFFFBD73D);
  static const sunForeground = ink;
  static const mint = Color(0xFF6EDCB9);
  static const mintForeground = Color(0xFF002D28);
  static const lilac = Color(0xFFD9C6FE);
  static const lilacForeground = ink;
  static const background = Color(0xFFFAF5EB);
  static const foreground = ink;
  static const card = Color(0xFFFFFDFA);
  static const primary = Color(0xFFEF3D39);
  static const primaryForeground = Color(0xFFFFF8EE);
  static const secondary = Color(0xFFF1EADC);
  static const muted = Color(0xFFF2ECE1);
  static const mutedForeground = Color(0xFF58586E);
  static const accent = Color(0xFFFAECB6);
  static const destructive = Color(0xFFD81327);
  static const border = Color(0xFFE4DDCF);
  static const input = border;
  static const ring = primary;
}

abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 40.0;
}

abstract final class AppRadii {
  static const small = 12.0;
  static const medium = 16.0;
  static const large = 24.0;
  static const extraLarge = 28.0;
  static const modal = 32.0;
  static const pill = 999.0;
}

abstract final class AppTheme {
  static final light = _buildLightTheme();

  static ThemeData _buildLightTheme() {
    const bodyFont = 'DMSans';
    const displayFont = 'BricolageGrotesque';

    TextStyle bodyStyle(double size, double weight) => TextStyle(
      fontFamily: bodyFont,
      fontSize: size,
      fontVariations: [
        FontVariation('wght', weight),
        FontVariation('opsz', size),
      ],
      color: AppColors.foreground,
    );

    TextStyle displayStyle(double size, double weight) => TextStyle(
      fontFamily: displayFont,
      fontSize: size,
      letterSpacing: -size * 0.02,
      fontVariations: [
        FontVariation('wght', weight),
        FontVariation('opsz', size),
        const FontVariation('wdth', 100),
      ],
      color: AppColors.foreground,
    );

    final textTheme = TextTheme(
      displayLarge: displayStyle(56, 800),
      displayMedium: displayStyle(48, 800),
      displaySmall: displayStyle(40, 800),
      headlineLarge: displayStyle(36, 800),
      headlineMedium: displayStyle(28, 800),
      headlineSmall: displayStyle(24, 700),
      titleLarge: displayStyle(20, 700),
      titleMedium: bodyStyle(16, 700),
      titleSmall: bodyStyle(14, 700),
      bodyLarge: bodyStyle(16, 400),
      bodyMedium: bodyStyle(14, 400),
      bodySmall: bodyStyle(12, 400),
      labelLarge: bodyStyle(14, 700),
      labelMedium: bodyStyle(12, 700),
      labelSmall: bodyStyle(11, 700),
    );

    final scheme = const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.primaryForeground,
      secondary: AppColors.sun,
      onSecondary: AppColors.sunForeground,
      tertiary: AppColors.mint,
      onTertiary: AppColors.mintForeground,
      error: AppColors.destructive,
      onError: AppColors.primaryForeground,
      surface: AppColors.card,
      onSurface: AppColors.foreground,
      onSurfaceVariant: AppColors.mutedForeground,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
      shadow: AppColors.ink,
      scrim: AppColors.ink,
      inverseSurface: AppColors.ink,
      onInverseSurface: AppColors.inkForeground,
      inversePrimary: AppColors.sun,
      surfaceTint: AppColors.primary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      cardColor: AppColors.card,
      textTheme: textTheme,
      dividerColor: AppColors.border,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: displayStyle(24, 800),
      ),
      iconTheme: const IconThemeData(color: AppColors.foreground),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.primaryForeground,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
          disabledForegroundColor: AppColors.primaryForeground,
          textStyle: bodyStyle(14, 700),
          minimumSize: const Size(48, 52),
          shape: const StadiumBorder(),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.muted,
        hintStyle: bodyStyle(
          14,
          500,
        ).copyWith(color: AppColors.mutedForeground),
        labelStyle: bodyStyle(
          14,
          600,
        ).copyWith(color: AppColors.mutedForeground),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          borderSide: const BorderSide(color: AppColors.ink, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          borderSide: const BorderSide(
            color: AppColors.destructive,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          borderSide: const BorderSide(color: AppColors.destructive, width: 2),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.modal),
        ),
        titleTextStyle: displayStyle(24, 800),
        contentTextStyle: bodyStyle(14, 400),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.border,
        dragHandleSize: Size(40, 4),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: bodyStyle(
          14,
          600,
        ).copyWith(color: AppColors.inkForeground),
        behavior: SnackBarBehavior.floating,
        shape: const StadiumBorder(),
      ),
    );
  }
}

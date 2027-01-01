import 'package:flutter/material.dart';

/// The app's original navy and teal.
abstract final class AppColors {
  static const navy = Color(0xFF06283D);
  static const teal = Color(0xFF00796B);
  static const tealSoft = Color(0xFFE0F2EF);
  static const tealInk = Color(0xFF00574D);
  static const mint = Color(0xFF5FD6A9);
  static const background = Color(0xFFF4F7F9);
  static const border = Color(0xFFDCE4E9);
  static const muted = Color(0xFF546672);
  static const onNavyMuted = Color(0xFFB3C5D1);
  static const danger = Color(0xFFB3261E);
}

abstract final class AppTheme {
  static final _radius = BorderRadius.circular(12);

  static ThemeData get light {
    final colors = ColorScheme.fromSeed(seedColor: AppColors.teal).copyWith(
      primary: AppColors.teal,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: AppColors.navy,
      onSurfaceVariant: AppColors.muted,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
      error: AppColors.danger,
    );
    final buttonShape = RoundedRectangleBorder(borderRadius: _radius);
    const buttonText = TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w600);

    OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: _radius,
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      fontFamily: 'Poppins',
      colorScheme: colors,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontSize: 24, height: 1.3, fontWeight: FontWeight.w600),
        titleLarge: TextStyle(fontSize: 19, height: 1.35, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontSize: 16, height: 1.4, fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(fontSize: 14, height: 1.5),
        bodySmall: TextStyle(fontSize: 12.5, height: 1.45, color: AppColors.muted),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 19,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.white),
      dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(color: AppColors.muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: inputBorder(const Color(0xFF8FA1AC)),
        enabledBorder: inputBorder(const Color(0xFF8FA1AC)),
        focusedBorder: inputBorder(AppColors.teal, 2),
        errorBorder: inputBorder(AppColors.danger),
        focusedErrorBorder: inputBorder(AppColors.danger, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          foregroundColor: AppColors.tealInk,
          side: const BorderSide(color: AppColors.teal),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.tealInk,
          minimumSize: const Size(48, 48),
          textStyle: buttonText.copyWith(fontSize: 14),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navy,
        indicatorColor: AppColors.mint,
        height: 68,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? AppColors.navy : Colors.white,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: states.contains(WidgetState.selected) ? Colors.white : AppColors.onNavyMuted,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
        contentTextStyle: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
        shape: buttonShape,
      ),
    );
  }
}

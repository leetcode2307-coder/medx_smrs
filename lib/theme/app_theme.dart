import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared Material 3 light and dark themes for MedX.
///
/// Dark palette uses calm healthcare slate surfaces (`#0F172A` / `#182235` /
/// `#1E293B`) paired with accessible blue accents (`#60A5FA` on dark, `#FFFFFF`
/// on `#2563EB` primary buttons) meeting WCAG AA 4.5:1 contrast.
class AppTheme {
  const AppTheme._();

  static const Color _lightScaffold = Color(0xFFF4F6FA);
  static const Color _lightPrimary = Color(0xFF2563EB);

  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkElevated = Color(0xFF151F32);
  static const Color darkCard = Color(0xFF182235);
  static const Color darkInput = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkText = Color(0xFFF8FAFC);
  static const Color darkMutedText = Color(0xFFCBD5E1);
  static const Color darkHintText = Color(0xFF94A3B8);
  static const Color darkPrimary = Color(0xFF60A5FA);
  static const Color darkButtonFill = Color(0xFF2563EB);
  static const Color darkPrimaryContainer = Color(0xFF1E3A5F);
  static const Color darkOnPrimaryContainer = Color(0xFFDBEAFE);

  static ThemeData light({bool useGoogleFonts = true}) {
    final base = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: _lightPrimary,
      brightness: Brightness.light,
    );

    return base.copyWith(
      textTheme: useGoogleFonts
          ? GoogleFonts.poppinsTextTheme(base.textTheme)
          : base.textTheme,
      scaffoldBackgroundColor: _lightScaffold,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 1.5,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  static ThemeData dark({bool useGoogleFonts = true}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF3B82F6),
      brightness: Brightness.dark,
    ).copyWith(
      primary: darkPrimary,
      onPrimary: darkBackground,
      primaryContainer: darkPrimaryContainer,
      onPrimaryContainer: darkOnPrimaryContainer,
      surface: darkBackground,
      surfaceContainerLowest: const Color(0xFF0B1120),
      surfaceContainerLow: darkElevated,
      surfaceContainer: darkCard,
      surfaceContainerHigh: darkInput,
      surfaceContainerHighest: const Color(0xFF263349),
      onSurface: darkText,
      onSurfaceVariant: darkMutedText,
      outline: const Color(0xFF475569),
      outlineVariant: darkBorder,
      error: const Color(0xFFF87171),
      onError: darkBackground,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
    );

    final textTheme = (useGoogleFonts
            ? GoogleFonts.poppinsTextTheme(base.textTheme)
            : base.textTheme)
        .apply(
      bodyColor: darkText,
      displayColor: darkText,
    );

    return base.copyWith(
      textTheme: textTheme,
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: darkBackground,
        foregroundColor: darkText,
        surfaceTintColor: Colors.transparent,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: darkElevated,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkBorder, width: 0.8),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkInput,
        hintStyle: const TextStyle(color: darkHintText),
        labelStyle: const TextStyle(color: darkMutedText),
        prefixIconColor: darkMutedText,
        suffixIconColor: darkMutedText,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkBorder, width: 0.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkBorder, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkPrimary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkButtonFill,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkText,
          side: const BorderSide(color: darkBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: darkPrimaryContainer,
        foregroundColor: darkOnPrimaryContainer,
      ),
      dividerTheme: const DividerThemeData(
        color: darkBorder,
        thickness: 0.8,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkBorder, width: 0.8),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: darkInput,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: darkBorder, width: 0.8),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: darkInput,
        contentTextStyle: TextStyle(color: darkText),
        behavior: SnackBarBehavior.floating,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: darkMutedText,
        textColor: darkText,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: darkInput,
        selectedColor: darkPrimaryContainer,
        side: const BorderSide(color: darkBorder),
        labelStyle: const TextStyle(color: darkText),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : darkMutedText,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? darkButtonFill
              : darkInput,
        ),
      ),
    );
  }
}

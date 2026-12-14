import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';

/// Centralized Material 3 Netflix-inspired Dark Theme for CineStream.
class CineStreamTheme {
  const CineStreamTheme._();

  // Core Color Palette
  static const Color background = Color(0xFF080808);
  static const Color surface = Color(0xFF141414);
  static const Color card = Color(0xFF202020);
  static const Color primary = Color(0xFFE50914);
  static const Color primaryVariant = Color(0xFFB80710);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB3B3B3);
  static const Color textMuted = Color(0xFF757575);
  static const Color border = Color(0xFF2A2A2A);
  static const Color error = Color(0xFFCF6679);

  /// ColorScheme adhering to Material 3 with CineStream Netflix dark palette.
  static const ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: primary,
    onPrimary: textPrimary,
    primaryContainer: primaryVariant,
    onPrimaryContainer: textPrimary,
    secondary: primary,
    onSecondary: textPrimary,
    secondaryContainer: card,
    onSecondaryContainer: textPrimary,
    tertiary: Color(0xFFE5A00D),
    onTertiary: Colors.black,
    error: error,
    onError: Colors.black,
    surface: surface,
    onSurface: textPrimary,
    surfaceContainerHighest: card,
    outline: border,
    outlineVariant: Color(0xFF1F1F1F),
  );

  /// Typography definitions.
  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w900,
      letterSpacing: -1,
      color: textPrimary,
      height: 1.15,
    ),
    displayMedium: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: textPrimary,
      height: 1.2,
    ),
    displaySmall: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: textPrimary,
      height: 1.25,
    ),
    headlineMedium: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: textPrimary,
      height: 1.3,
    ),
    headlineSmall: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: textPrimary,
      height: 1.35,
    ),
    titleLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: textPrimary,
      letterSpacing: 0.1,
    ),
    titleMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: textPrimary,
    ),
    titleSmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: textSecondary,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.normal,
      color: textPrimary,
      height: 1.45,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.normal,
      color: textSecondary,
      height: 1.4,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.normal,
      color: textMuted,
      height: 1.35,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
      color: textPrimary,
    ),
  );

  /// FilledButton style.
  static final ButtonStyle primaryButtonStyle = FilledButton.styleFrom(
    backgroundColor: primary,
    foregroundColor: textPrimary,
    elevation: 0,
    padding: const EdgeInsets.symmetric(
      horizontal: CineStreamConstants.spacing24,
      vertical: CineStreamConstants.spacing16,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: CineStreamConstants.borderRadiusSm,
    ),
    textStyle: const TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.bold,
      letterSpacing: 0.2,
    ),
  );

  /// Secondary/Outlined Button style.
  static final ButtonStyle secondaryButtonStyle = OutlinedButton.styleFrom(
    foregroundColor: textPrimary,
    side: const BorderSide(color: border, width: 1.5),
    padding: const EdgeInsets.symmetric(
      horizontal: CineStreamConstants.spacing20,
      vertical: CineStreamConstants.spacing12,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: CineStreamConstants.borderRadiusSm,
    ),
  );

  /// Card Theme.
  static final CardThemeData cardTheme = CardThemeData(
    color: card,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: CineStreamConstants.borderRadiusMd,
      side: const BorderSide(color: border, width: 0.5),
    ),
    margin: EdgeInsets.zero,
  );

  /// InputDecoration Theme.
  static final InputDecorationTheme inputDecorationTheme = InputDecorationTheme(
    filled: true,
    fillColor: surface,
    hintStyle: const TextStyle(color: textMuted, fontSize: 14),
    labelStyle: const TextStyle(color: textSecondary, fontSize: 14),
    prefixIconColor: textSecondary,
    suffixIconColor: textSecondary,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: CineStreamConstants.spacing16,
      vertical: CineStreamConstants.spacing12,
    ),
    border: OutlineInputBorder(
      borderRadius: CineStreamConstants.borderRadiusSm,
      borderSide: const BorderSide(color: border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: CineStreamConstants.borderRadiusSm,
      borderSide: const BorderSide(color: border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: CineStreamConstants.borderRadiusSm,
      borderSide: const BorderSide(color: primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: CineStreamConstants.borderRadiusSm,
      borderSide: const BorderSide(color: error),
    ),
  );

  /// AppBar Theme.
  static const AppBarTheme appBarTheme = AppBarTheme(
    backgroundColor: background,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    iconTheme: IconThemeData(color: textPrimary),
    titleTextStyle: TextStyle(
      color: textPrimary,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  /// NavigationBar Theme.
  static final NavigationBarThemeData navigationBarTheme = NavigationBarThemeData(
    backgroundColor: surface,
    indicatorColor: primary.withValues(alpha: 0.2),
    labelTextStyle: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const TextStyle(
          color: textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        );
      }
      return const TextStyle(
        color: textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      );
    }),
    iconTheme: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const IconThemeData(color: primary);
      }
      return const IconThemeData(color: textSecondary);
    }),
  );

  /// Centralized ThemeData for CineStream.
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardTheme: cardTheme,
      textTheme: textTheme,
      appBarTheme: appBarTheme,
      navigationBarTheme: navigationBarTheme,
      inputDecorationTheme: inputDecorationTheme,
      filledButtonTheme: FilledButtonThemeData(style: primaryButtonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: secondaryButtonStyle),
      dividerColor: border,
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ), dialogTheme: const DialogThemeData(backgroundColor: surface),
    );
  }
}

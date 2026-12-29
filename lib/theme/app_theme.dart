import 'package:flutter/material.dart';

/// The palette, a vibrant emerald green. Every text-on-background pair below is
/// checked to be readable (WCAG AA, 4.5:1) by test/theme/app_theme_test.dart,
/// so a later tweak cannot quietly break it.
abstract final class AppColors {
  /// Buttons, links, icons, stepper, and the light end of the hero and footer
  /// gradient. White on it is 5.5:1.
  static const primaryGreen = Color(0xFF047857);

  /// The dark end of the hero and footer gradient.
  static const deepGreen = Color(0xFF064E3B);

  /// Graphics only, never text: the thin rule under the hero.
  static const brightGreen = Color(0xFF34D399);

  /// A pale green tint for chips, selected rows and the hero's sub-line.
  static const softGreen = Color(0xFFD1FAE5);

  /// The page tint for quiet bands (the stat strip, callouts).
  static const mist = Color(0xFFF2FBF6);

  /// The hero and the footer.
  static const bandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepGreen, primaryGreen],
  );

  /// Card borders and dividers.
  static const hairline = Color(0xFFD3E8DD);

  /// A firmer green-grey for the borders of form fields (3:1 on white, as
  /// the standard asks of controls).
  static const fieldBorder = Color(0xFF6B8578);

  /// Text.
  static const ink = Color(0xFF10231B);

  /// Secondary text. 6.4:1 on white.
  static const mutedText = Color(0xFF4B5F55);

  /// The one warm accent: small badges and warnings.
  static const clay = Color(0xFFA8502F);

  /// Errors stay red on purpose: green must never read as "fine".
  static const error = Color(0xFFB3261E);

  /// The green for "your message was sent".
  static const success = Color(0xFF2F7A4A);

  static const white = Color(0xFFFFFFFF);
}

/// Bundled with the app (pubspec.yaml's `fonts:`), never fetched at
/// runtime — see the note there.
const _fontFamily = 'Inter';

/// Corners are small and uniform (12px): cards, buttons and fields all share it.
const _radius = 12.0;

/// CBAEngine's single branding seam: one light theme, green. There is no dark
/// theme (the app is light whatever the device is set to).
ThemeData buildAppTheme() {
  const colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primaryGreen,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.softGreen,
    onPrimaryContainer: AppColors.primaryGreen,
    secondary: AppColors.primaryGreen,
    onSecondary: AppColors.white,
    secondaryContainer: AppColors.softGreen,
    onSecondaryContainer: AppColors.primaryGreen,
    tertiary: AppColors.clay,
    onTertiary: AppColors.white,
    tertiaryContainer: Color(0xFFF6E3DA),
    onTertiaryContainer: Color(0xFF6B2F18),
    error: AppColors.error,
    onError: AppColors.white,
    errorContainer: Color(0xFFFCE8E6),
    onErrorContainer: Color(0xFF7A1A14),
    surface: AppColors.white,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.mutedText,
    surfaceContainerLowest: AppColors.white,
    surfaceContainerLow: AppColors.mist,
    surfaceContainer: AppColors.mist,
    surfaceContainerHigh: Color(0xFFE6F6EE),
    surfaceContainerHighest: Color(0xFFDCF1E6),
    outline: AppColors.fieldBorder,
    outlineVariant: AppColors.hairline,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: AppColors.ink,
    onInverseSurface: AppColors.white,
    inversePrimary: AppColors.softGreen,
    surfaceTint: Colors.transparent,
  );

  // 16px body text (Material's default is 14) with generous leading, and bold
  // headlines with tight leading.
  final textTheme = const TextTheme(
    headlineLarge: TextStyle(fontSize: 40, height: 1.15, fontWeight: FontWeight.w700, letterSpacing: -0.8),
    headlineMedium: TextStyle(fontSize: 32, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: -0.5),
    headlineSmall: TextStyle(fontSize: 24, height: 1.25, fontWeight: FontWeight.w700, letterSpacing: -0.3),
    titleLarge: TextStyle(fontSize: 22, height: 1.3, fontWeight: FontWeight.w600),
    titleMedium: TextStyle(fontSize: 18, height: 1.35, fontWeight: FontWeight.w600),
    titleSmall: TextStyle(fontSize: 16, height: 1.4, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontSize: 18, height: 1.5),
    bodyMedium: TextStyle(fontSize: 16, height: 1.5),
    bodySmall: TextStyle(fontSize: 14, height: 1.45),
    labelLarge: TextStyle(fontSize: 15, height: 1.3, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(fontSize: 13, height: 1.3, fontWeight: FontWeight.w500),
    labelSmall: TextStyle(fontSize: 12, height: 1.3, fontWeight: FontWeight.w500),
  ).apply(fontFamily: _fontFamily, bodyColor: AppColors.ink, displayColor: AppColors.ink);

  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius));

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: _fontFamily,
    colorScheme: colorScheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: AppColors.white,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleMedium?.copyWith(color: AppColors.ink),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: AppColors.white,
        minimumSize: const Size.fromHeight(48),
        shape: shape,
        textStyle: const TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryGreen,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: AppColors.primaryGreen),
        shape: shape,
        textStyle: const TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryGreen,
        shape: shape,
        textStyle: const TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: const BorderSide(color: AppColors.fieldBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: const BorderSide(color: AppColors.fieldBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: const BorderSide(color: AppColors.hairline),
      ),
      margin: const EdgeInsets.symmetric(vertical: 6),
    ),
    listTileTheme: ListTileThemeData(
      shape: shape,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.softGreen,
      labelStyle: textTheme.labelMedium?.copyWith(color: AppColors.primaryGreen),
      side: BorderSide.none,
      shape: const StadiumBorder(),
    ),
    checkboxTheme: CheckboxThemeData(
      side: const BorderSide(color: AppColors.fieldBorder, width: 1.5),
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? AppColors.primaryGreen : null,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.hairline, space: 24),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primaryGreen,
      linearTrackColor: AppColors.softGreen,
    ),
  );
}

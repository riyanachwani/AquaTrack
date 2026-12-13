import 'package:aquatrack/widgets/app_colors.dart';
import 'package:flutter/material.dart';

/// Light and dark themes built on the Iris & Coral palette, with Fredoka for
/// headings and numbers and Manrope for body text.
class MyTheme {
  const MyTheme._();

  static const headingFont = 'Fredoka';
  static const bodyFont = 'Manrope';

  static const _light = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.iris,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE4DFFF),
    onPrimaryContainer: Color(0xFF1C1462),
    secondary: AppColors.coral,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.coralSoft,
    onSecondaryContainer: Color(0xFF5C1710),
    tertiary: AppColors.mint,
    onTertiary: Colors.white,
    error: Color(0xFFD93A4A),
    onError: Colors.white,
    surface: AppColors.lilacWhite,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.mutedInk,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFF7F5FF),
    surfaceContainer: AppColors.lilacMist,
    surfaceContainerHigh: AppColors.lilacCard,
    surfaceContainerHighest: Color(0xFFE3DEF8),
    outline: AppColors.outlineLight,
    outlineVariant: Color(0xFFE6E2F7),
  );

  static const _dark = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.irisLight,
    onPrimary: Color(0xFF1B1356),
    primaryContainer: Color(0xFF3B3094),
    onPrimaryContainer: Color(0xFFE4DFFF),
    secondary: Color(0xFFFF897D),
    onSecondary: Color(0xFF4A120B),
    secondaryContainer: Color(0xFF6B2A22),
    onSecondaryContainer: AppColors.coralSoft,
    tertiary: Color(0xFF5DE0C4),
    onTertiary: Color(0xFF00382D),
    error: Color(0xFFFF8A94),
    onError: Color(0xFF5C0010),
    surface: AppColors.midnight,
    onSurface: Color(0xFFEDEAFF),
    onSurfaceVariant: AppColors.mutedLilac,
    surfaceContainerLowest: Color(0xFF0C0A1D),
    surfaceContainerLow: Color(0xFF16132F),
    surfaceContainer: AppColors.midnightRaised,
    surfaceContainerHigh: AppColors.midnightCard,
    surfaceContainerHighest: Color(0xFF302A58),
    outline: AppColors.outlineDark,
    outlineVariant: Color(0xFF2C2752),
  );

  static ThemeData lightTheme(BuildContext context) => _build(_light);
  static ThemeData darkTheme(BuildContext context) => _build(_dark);

  static TextTheme _textTheme(ColorScheme scheme) {
    TextStyle heading(double size, FontWeight weight) => TextStyle(
        fontFamily: headingFont,
        fontSize: size,
        fontWeight: weight,
        color: scheme.onSurface,
        height: 1.15);
    TextStyle body(double size, FontWeight weight) => TextStyle(
        fontFamily: bodyFont,
        fontSize: size,
        fontWeight: weight,
        color: scheme.onSurface,
        height: 1.4);
    return TextTheme(
      displayLarge: heading(56, FontWeight.w600),
      displayMedium: heading(44, FontWeight.w600),
      displaySmall: heading(36, FontWeight.w600),
      headlineLarge: heading(32, FontWeight.w600),
      headlineMedium: heading(28, FontWeight.w600),
      headlineSmall: heading(24, FontWeight.w600),
      titleLarge: heading(20, FontWeight.w600),
      titleMedium: body(16, FontWeight.w700),
      titleSmall: body(14, FontWeight.w700),
      bodyLarge: body(16, FontWeight.w500),
      bodyMedium: body(14, FontWeight.w500),
      bodySmall: body(12, FontWeight.w500),
      labelLarge: body(14, FontWeight.w700),
      labelMedium: body(12, FontWeight.w700),
      labelSmall: body(11, FontWeight.w600),
    );
  }

  static ThemeData _build(ColorScheme scheme) {
    final text = _textTheme(scheme);
    final radius = BorderRadius.circular(18);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: bodyFont,
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        labelStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: OutlineInputBorder(
            borderRadius: radius, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: radius, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: scheme.primary, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: scheme.error, width: 1.5)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: scheme.error, width: 2)),
        errorStyle: text.bodySmall?.copyWith(color: scheme.error),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: text.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: text.titleMedium,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: text.labelLarge,
        ),
      ),
      cardTheme: CardTheme(
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.primary,
        labelStyle: text.labelLarge,
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
        trackHeight: 10,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? Colors.white
                : scheme.outline),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.surfaceContainerHighest),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) =>
            text.labelMedium?.copyWith(
                color: states.contains(WidgetState.selected)
                    ? scheme.primary
                    : scheme.onSurfaceVariant)),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant)),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: text.titleLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.onSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.surface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme:
          DividerThemeData(color: scheme.outlineVariant, thickness: 1),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.primary,
        titleTextStyle: text.bodyLarge,
        subtitleTextStyle:
            text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    );
  }
}

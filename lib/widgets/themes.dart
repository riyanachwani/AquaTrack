import 'package:aquatrack/widgets/app_colors.dart';
import 'package:flutter/material.dart';

/// Light and dark themes built on the Lagoon palette. Barlow Condensed sets
/// the numbers and headings, like the markings on a measuring glass, and
/// Barlow is used for body text. Corners are kept tight and fields are
/// underlined, so the screens read like an instrument rather than a stack
/// of cards.
class MyTheme {
  const MyTheme._();

  static const displayFont = 'Barlow Condensed';
  static const bodyFont = 'Barlow';

  static const _light = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.lagoonInk,
    onPrimary: Colors.white,
    primaryContainer: AppColors.mist,
    onPrimaryContainer: AppColors.ink,
    secondary: AppColors.ink,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFD3E6E2),
    onSecondaryContainer: AppColors.ink,
    tertiary: AppColors.turquoise,
    onTertiary: AppColors.ink,
    error: Color(0xFFC9363B),
    onError: Colors.white,
    errorContainer: Color(0xFFFBE0E0),
    onErrorContainer: Color(0xFF6B1114),
    surface: AppColors.foam,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.mutedInk,
    surfaceContainerLowest: AppColors.shell,
    surfaceContainerLow: Color(0xFFF6FBF9),
    surfaceContainer: Color(0xFFE6F3EF),
    surfaceContainerHigh: AppColors.mist,
    surfaceContainerHighest: Color(0xFFCFE5DF),
    outline: Color(0xFF9DBDB7),
    outlineVariant: AppColors.hairline,
  );

  static const _dark = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.glow,
    onPrimary: AppColors.abyss,
    primaryContainer: AppColors.deepRaised,
    onPrimaryContainer: Color(0xFFD8FBF6),
    secondary: Color(0xFFE6F6F3),
    onSecondary: AppColors.abyss,
    secondaryContainer: AppColors.deepRaised,
    onSecondaryContainer: Color(0xFFE6F6F3),
    tertiary: AppColors.turquoise,
    onTertiary: AppColors.abyss,
    error: Color(0xFFFF8F8F),
    onError: Color(0xFF4A0507),
    errorContainer: Color(0xFF5C1518),
    onErrorContainer: Color(0xFFFFDAD9),
    surface: AppColors.abyss,
    onSurface: Color(0xFFE6F6F3),
    onSurfaceVariant: AppColors.mutedFoam,
    surfaceContainerLowest: Color(0xFF021215),
    surfaceContainerLow: Color(0xFF052126),
    surfaceContainer: AppColors.deep,
    surfaceContainerHigh: AppColors.deepRaised,
    surfaceContainerHighest: Color(0xFF124249),
    outline: Color(0xFF3A6A6F),
    outlineVariant: AppColors.hairlineDark,
  );

  static ThemeData lightTheme(BuildContext context) => _build(_light);
  static ThemeData darkTheme(BuildContext context) => _build(_dark);

  static TextTheme _textTheme(ColorScheme scheme) {
    TextStyle display(double size, FontWeight weight, {double height = 1.0}) =>
        TextStyle(
            fontFamily: displayFont,
            fontSize: size,
            fontWeight: weight,
            color: scheme.onSurface,
            height: height);
    TextStyle body(double size, FontWeight weight) => TextStyle(
        fontFamily: bodyFont,
        fontSize: size,
        fontWeight: weight,
        color: scheme.onSurface,
        height: 1.4);
    return TextTheme(
      displayLarge: display(112, FontWeight.w600, height: 0.9),
      displayMedium: display(72, FontWeight.w600, height: 0.95),
      displaySmall: display(52, FontWeight.w600),
      headlineLarge: display(44, FontWeight.w600, height: 1.02),
      headlineMedium: display(36, FontWeight.w600, height: 1.05),
      headlineSmall: display(28, FontWeight.w600, height: 1.1),
      titleLarge: display(24, FontWeight.w600, height: 1.15),
      titleMedium: body(16, FontWeight.w600),
      titleSmall: body(14, FontWeight.w600),
      bodyLarge: body(16, FontWeight.w400),
      bodyMedium: body(14, FontWeight.w400),
      bodySmall: body(12, FontWeight.w400),
      labelLarge: display(16, FontWeight.w600, height: 1.2)
          .copyWith(letterSpacing: 1.2),
      labelMedium: display(14, FontWeight.w600, height: 1.2)
          .copyWith(letterSpacing: 1.4),
      labelSmall: display(12, FontWeight.w600, height: 1.2)
          .copyWith(letterSpacing: 1.6),
    );
  }

  static ThemeData _build(ColorScheme scheme) {
    final text = _textTheme(scheme);
    const radius = BorderRadius.all(Radius.circular(6));
    final underline =
        UnderlineInputBorder(borderSide: BorderSide(color: scheme.outline));
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: bodyFont,
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        isDense: false,
        contentPadding: const EdgeInsets.fromLTRB(0, 14, 0, 12),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        floatingLabelStyle:
            text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        hintStyle: text.bodyLarge?.copyWith(color: scheme.outline),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        suffixStyle: text.titleLarge?.copyWith(color: scheme.onSurfaceVariant),
        border: underline,
        enabledBorder: underline,
        focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: scheme.primary, width: 2)),
        errorBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: scheme.error, width: 1.5)),
        focusedErrorBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: scheme.error, width: 2)),
        errorStyle: text.bodySmall?.copyWith(color: scheme.error),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(58),
          backgroundColor: scheme.secondary,
          foregroundColor: scheme.onSecondary,
          disabledBackgroundColor: scheme.surfaceContainerHighest,
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle: text.labelLarge?.copyWith(fontSize: 18, letterSpacing: 2),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(58),
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.onSurface, width: 1.5),
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle:
              text.labelLarge?.copyWith(fontSize: 16, letterSpacing: 1.6),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: text.labelLarge,
          shape: const RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      cardTheme: CardTheme(
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: radius),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: scheme.secondary,
        labelStyle: text.labelLarge,
        secondaryLabelStyle:
            text.labelLarge?.copyWith(color: scheme.onSecondary),
        side: BorderSide(color: scheme.outline),
        shape: const RoundedRectangleBorder(borderRadius: radius),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
        trackHeight: 4,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? scheme.surface
                : scheme.outline),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.surfaceContainerHighest),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: radius),
        titleTextStyle: text.headlineSmall,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.outline,
        dragHandleSize: const Size(40, 3),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(10))),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.onSurface,
        actionTextColor: AppColors.turquoise,
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.surface),
        shape: const RoundedRectangleBorder(borderRadius: radius),
      ),
      dividerTheme: DividerThemeData(
          color: scheme.outlineVariant, thickness: 1, space: 1),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.primary,
        titleTextStyle: text.bodyLarge,
        subtitleTextStyle:
            text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
      ),
    );
  }
}

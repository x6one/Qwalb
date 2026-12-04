import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

ThemeData buildQawalibTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: dark ? QawalibColors.darkInk : QawalibColors.ink,
    onPrimary: dark ? QawalibColors.darkBg : QawalibColors.ivoryRaised,
    secondary: dark ? QawalibColors.darkCoral : QawalibColors.coral,
    onSecondary: QawalibColors.ink,
    tertiary: dark ? QawalibColors.darkCoral : QawalibColors.clay,
    onTertiary: dark ? QawalibColors.darkBg : QawalibColors.ivoryRaised,
    error: dark ? const Color(0xFFE7B0A0) : QawalibColors.clay,
    onError: dark ? QawalibColors.darkBg : QawalibColors.ivoryRaised,
    surface: dark ? QawalibColors.darkBg : QawalibColors.ivory,
    onSurface: dark ? QawalibColors.darkInk : QawalibColors.ink,
    onSurfaceVariant: dark ? QawalibColors.darkMuted : QawalibColors.inkSoft,
    surfaceContainerLowest: dark
        ? const Color(0xFF16141C)
        : const Color(0xFFEBE6DE),
    surfaceContainerLow: dark
        ? const Color(0xFF221F29)
        : QawalibColors.ivoryRaised,
    surfaceContainer: dark ? QawalibColors.darkRaised : const Color(0xFFF7F4EF),
    surfaceContainerHigh: dark
        ? const Color(0xFF2E2A38)
        : const Color(0xFFFFFCF8),
    surfaceContainerHighest: dark
        ? const Color(0xFF3A3544)
        : QawalibColors.lilac,
    outline: dark ? QawalibColors.darkLine : QawalibColors.line,
    outlineVariant: dark ? const Color(0xFF4A4556) : const Color(0xFFE8E1D8),
    shadow: const Color(0xFF2A2738),
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    fontFamily: QawalibType.body,
    splashFactory: InkSparkle.splashFactory,
  );
  final ink = scheme.onSurface;
  TextStyle display(double size, FontWeight weight, double height) => TextStyle(
    fontFamily: QawalibType.display,
    fontWeight: weight,
    fontSize: size,
    height: height,
    color: ink,
  );
  TextStyle body(
    double size,
    FontWeight weight,
    double height, [
    Color? color,
  ]) => TextStyle(
    fontFamily: QawalibType.body,
    fontWeight: weight,
    fontSize: size,
    height: height,
    color: color ?? ink,
  );
  // Button labels take their color from foregroundColor, not from this style.
  TextStyle face(double size, FontWeight weight, double height) => TextStyle(
    fontFamily: QawalibType.body,
    fontWeight: weight,
    fontSize: size,
    height: height,
  );
  return base.copyWith(
    textTheme: TextTheme(
      displaySmall: display(34, FontWeight.w600, 1.28),
      headlineLarge: display(32, FontWeight.w600, 1.3),
      headlineMedium: display(26, FontWeight.w600, 1.32),
      titleLarge: display(22, FontWeight.w600, 1.35),
      titleMedium: display(18, FontWeight.w500, 1.4),
      titleSmall: body(15, FontWeight.w600, 1.4),
      bodyLarge: body(17, FontWeight.w400, 1.55),
      bodyMedium: body(15, FontWeight.w400, 1.55),
      bodySmall: body(13, FontWeight.w400, 1.45, scheme.onSurfaceVariant),
      labelLarge: body(15, FontWeight.w600, 1.3),
      labelMedium: body(13, FontWeight.w500, 1.35),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      titleTextStyle: display(20, FontWeight.w600, 1.3),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerHigh,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(QawalibRadius.lg),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        textStyle: face(16, FontWeight.w600, 1.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QawalibRadius.md),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(48, 48),
        side: BorderSide(color: scheme.outline),
        textStyle: face(15, FontWeight.w500, 1.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QawalibRadius.md),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(48, 44),
        textStyle: face(15, FontWeight.w600, 1.2),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: ink,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHigh,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: body(14, FontWeight.w500, 1.3, scheme.onSurfaceVariant),
      hintStyle: body(15, FontWeight.w400, 1.4, scheme.onSurfaceVariant),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(QawalibRadius.md),
        borderSide: BorderSide(color: scheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(QawalibRadius.md),
        borderSide: BorderSide(color: scheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(QawalibRadius.md),
        borderSide: BorderSide(color: scheme.primary, width: 1.4),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        foregroundColor: scheme.onSurface,
        selectedForegroundColor: scheme.onPrimary,
        backgroundColor: Colors.transparent,
        selectedBackgroundColor: scheme.primary,
        textStyle: face(15, FontWeight.w600, 1.2),
        side: BorderSide(color: scheme.outline),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: scheme.surfaceContainerHigh,
      selectedColor: scheme.primary,
      labelStyle: body(13, FontWeight.w500, 1.2).copyWith(
        color: WidgetStateColor.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.onSurface;
        }),
      ),
      secondaryLabelStyle: body(13, FontWeight.w600, 1.2, scheme.onPrimary),
      side: BorderSide(color: scheme.outline),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(QawalibRadius.pill),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.secondary.withValues(alpha: dark ? 0.28 : 0.85),
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return body(12, selected ? FontWeight.w600 : FontWeight.w500, 1.2);
      }),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      modalBackgroundColor: scheme.surface,
      showDragHandle: true,
      dragHandleColor: scheme.secondary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(QawalibRadius.xl),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: dark ? QawalibColors.darkRaised : QawalibColors.ink,
      contentTextStyle: body(
        14,
        FontWeight.w500,
        1.4,
        QawalibColors.ivoryRaised,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(QawalibRadius.md),
      ),
    ),
    dividerTheme: DividerThemeData(color: scheme.outline),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}

List<BoxShadow> qawalibShadow(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return [
    BoxShadow(
      color: QawalibColors.ink.withValues(alpha: dark ? 0.28 : 0.06),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ];
}

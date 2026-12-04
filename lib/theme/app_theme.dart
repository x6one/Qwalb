import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

ThemeData buildQawalibTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: QawalibColors.ink,
    onPrimary: QawalibColors.white,
    secondary: QawalibColors.coral,
    onSecondary: QawalibColors.ink,
    tertiary: QawalibColors.clay,
    onTertiary: QawalibColors.white,
    error: QawalibColors.clay,
    onError: QawalibColors.white,
    surface: QawalibColors.ivory,
    onSurface: QawalibColors.ink,
    surfaceContainerHighest: QawalibColors.lilac,
    onSurfaceVariant: QawalibColors.inkSoft,
    outline: QawalibColors.line,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: QawalibColors.ivory,
    fontFamily: QawalibType.body,
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(
          fontFamily: QawalibType.body,
          bodyColor: QawalibColors.ink,
          displayColor: QawalibColors.ink,
        )
        .copyWith(
          headlineLarge: const TextStyle(
            fontFamily: QawalibType.display,
            fontWeight: FontWeight.w700,
            fontSize: 34,
            height: 1.35,
            color: QawalibColors.ink,
          ),
          headlineMedium: const TextStyle(
            fontFamily: QawalibType.display,
            fontWeight: FontWeight.w700,
            fontSize: 26,
            height: 1.4,
            color: QawalibColors.ink,
          ),
          titleLarge: const TextStyle(
            fontFamily: QawalibType.display,
            fontWeight: FontWeight.w700,
            fontSize: 22,
            height: 1.4,
          ),
          titleMedium: const TextStyle(
            fontFamily: QawalibType.display,
            fontWeight: FontWeight.w700,
            fontSize: 18,
            height: 1.4,
          ),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: QawalibColors.ivory,
      foregroundColor: QawalibColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontFamily: QawalibType.display,
        fontWeight: FontWeight.w700,
        fontSize: 28,
        color: QawalibColors.ink,
      ),
    ),
    cardTheme: CardThemeData(
      color: QawalibColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(QawalibRadius.lg),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: QawalibColors.ink,
        foregroundColor: QawalibColors.white,
        minimumSize: const Size(48, 54),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        textStyle: const TextStyle(
          fontFamily: QawalibType.display,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QawalibRadius.md),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: QawalibColors.ink,
        minimumSize: const Size(48, 48),
        side: const BorderSide(color: QawalibColors.line),
        textStyle: const TextStyle(
          fontFamily: QawalibType.body,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QawalibRadius.md),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: QawalibColors.ink,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(
          fontFamily: QawalibType.body,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: QawalibColors.ink,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: QawalibColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: const TextStyle(
        fontFamily: QawalibType.body,
        color: QawalibColors.inkSoft,
      ),
      hintStyle: const TextStyle(color: QawalibColors.inkSoft),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(QawalibRadius.md),
        borderSide: const BorderSide(color: QawalibColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(QawalibRadius.md),
        borderSide: const BorderSide(color: QawalibColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(QawalibRadius.md),
        borderSide: const BorderSide(color: QawalibColors.ink, width: 1.6),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: QawalibColors.white,
      selectedColor: QawalibColors.ink,
      labelStyle: const TextStyle(
        fontFamily: QawalibType.body,
        color: QawalibColors.ink,
      ),
      secondaryLabelStyle: const TextStyle(
        fontFamily: QawalibType.body,
        color: QawalibColors.white,
      ),
      side: const BorderSide(color: QawalibColors.line),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(QawalibRadius.pill),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: QawalibColors.ivory,
      indicatorColor: QawalibColors.coral,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: QawalibType.body,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          fontSize: 13,
          color: QawalibColors.ink,
        );
      }),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: QawalibColors.ivory,
      modalBackgroundColor: QawalibColors.ivory,
      showDragHandle: true,
      dragHandleColor: QawalibColors.coral,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(QawalibRadius.xl),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: QawalibColors.ink,
      contentTextStyle: const TextStyle(
        fontFamily: QawalibType.body,
        color: QawalibColors.white,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(QawalibRadius.md),
      ),
    ),
    dividerTheme: const DividerThemeData(color: QawalibColors.line),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: QawalibColors.ink,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
      },
    ),
  );
}

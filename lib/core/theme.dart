import 'package:flutter/material.dart';

ThemeData scoreboardTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xff25624e),
    brightness: brightness,
    surface: dark ? const Color(0xff111a16) : const Color(0xfff8f7ef),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: colors.onSurface,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}

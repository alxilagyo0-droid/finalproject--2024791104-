
import 'package:flutter/material.dart';

ThemeData buildAppTheme(Brightness brightness) {
  final isLight = brightness == Brightness.light;

  final colorScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF2E7D32),
    brightness: brightness,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,

    scaffoldBackgroundColor: isLight
        ? const Color(0xFFFFFBF2)
        : const Color(0xFF171C17),

    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      backgroundColor: isLight
          ? const Color(0xFFFFFBF2)
          : const Color(0xFF171C17),
      foregroundColor: isLight
          ? const Color(0xFF243526)
          : Colors.white,
    ),

    cardTheme: CardThemeData(
      elevation: 2,
      color: isLight
          ? Colors.white
          : const Color(0xFF252D25),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isLight
          ? const Color(0xFFF2F5EC)
          : const Color(0xFF252D25),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

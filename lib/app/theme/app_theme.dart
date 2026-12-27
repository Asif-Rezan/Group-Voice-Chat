import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFFFB724),
      brightness: Brightness.light,
      primary: const Color(0xFFD99C26),
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: const Color(0xFFFFFAFF),
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: Color(0xFF332B21),
      elevation: 0,
      centerTitle: true,
    ),
    textTheme: const TextTheme(bodyMedium: TextStyle(color: Color(0xFF333333))),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE8D5A6)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide.none,
      backgroundColor: const Color(0xFFF1F1F1),
      labelStyle: const TextStyle(fontSize: 12),
    ),
    dividerColor: const Color(0xFFF2EEE5),
    snackBarTheme: const SnackBarThemeData(backgroundColor: Color(0xFF443821)),
  );
}

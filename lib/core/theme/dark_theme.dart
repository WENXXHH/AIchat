import 'package:flutter/material.dart';

ThemeData get darkTheme {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF202123),
    colorScheme: ColorScheme.dark(
      primary: const Color(0xFF10A37F),
      onPrimary: Colors.white,
      surface: const Color(0xFF343541),
      onSurface: Colors.white70,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF202123),
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: Color(0xFF202123),
    ),
  );
}

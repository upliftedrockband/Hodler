import 'package:flutter/material.dart';

class AppThemes {
  static const _primary = Color(0xFF19DB8A);

  // static const _primary = Color(0xFF06d5cd);

  // Dark Mode Theme
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: _primary,
    // Primary
    colorScheme: const ColorScheme.dark(
      primary: _primary,
      // Primary
      secondary: Color(0xff159283),
      // Secondary
      tertiary: Color(0x1A4CAF50),
      // Tertiary
      surface: Color(0xFF132121),
      // Primary Background
      surfaceTint: Color(0xFF101818),
      // Secondary Background
      onPrimary: Colors.white,
      // Primary Text
      onSecondary: Color(0xFF95a1ac),
      // Secondary Text
      onSurface: Colors.white,
      // Primary Text
      onBackground: Color(0xFF95a1ac),
      // Secondary Text
      error: Color(0xFFc4454d), // Error
    ),
    scaffoldBackgroundColor: const Color(0xFF101818),
    // Secondary Background
    appBarTheme: const AppBarTheme(
      color: Color(0xFF132121), // Primary Background
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white), // Primary Text
      titleTextStyle: TextStyle(
        color: Colors.white, // Primary Text
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      // Primary Text
      bodyMedium: TextStyle(color: Color(0xFF95a1ac)),
      // Secondary Text
      titleLarge: TextStyle(color: Colors.white),
      // Primary Text
      titleMedium: TextStyle(color: Colors.white),
      // Primary Text
      titleSmall: TextStyle(color: Color(0xFF95a1ac)), // Secondary Text
    ),
    iconTheme: const IconThemeData(
      color: Colors.white, // Primary Text
    ),
    cardTheme: CardTheme(
      color: const Color(0xFF132121), // Primary Background
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    buttonTheme: const ButtonThemeData(
      buttonColor: Color(0xFF06d5cd), // Primary
      textTheme: ButtonTextTheme.primary,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF06d5cd), // Primary
    ),
    dividerColor: const Color(0xFF293d3e), // Alternate
  );

  // Light Mode Theme
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: _primary,
    // Primary
    colorScheme: const ColorScheme.light(
      primary: _primary,
      // Primary
      secondary: Color(0xFF18aa99),
      // Secondary
      tertiary: Color(0xb725a2ea),
      // Tertiary
      surface: Color(0xFFf5fbfb),
      // Primary Background
      background: Colors.white,
      // Secondary Background
      onPrimary: Color(0xFF101518),
      // Primary Text
      onSecondary: Color(0xFF4d5155),
      // Secondary Text
      onSurface: Color(0xFF101518),
      // Primary Text
      onBackground: Color(0xFF4d5155),
      // Secondary Text
      error: Color(0xFFc4454d), // Error
    ),
    scaffoldBackgroundColor: Colors.white,
    // Secondary Background
    appBarTheme: const AppBarTheme(
      color: Color(0xFFf5fbfb), // Primary Background
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF101518)), // Primary Text
      titleTextStyle: TextStyle(
        color: Color(0xFF101518), // Primary Text
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFF101518)),
      // Primary Text
      bodyMedium: TextStyle(color: Color(0xFF4d5155)),
      // Secondary Text
      titleLarge: TextStyle(color: Color(0xFF101518)),
      // Primary Text
      titleMedium: TextStyle(color: Color(0xFF101518)),
      // Primary Text
      titleSmall: TextStyle(color: Color(0xFF4d5155)), // Secondary Text
    ),
    iconTheme: const IconThemeData(color: Color(0xFF101518) // Primary Text
        ),
    cardTheme: CardTheme(
      color: const Color(0xFFf5fbfb), // Primary Background
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    buttonTheme: const ButtonThemeData(
      buttonColor: Color(0xFF06d5cd), // Primary
      textTheme: ButtonTextTheme.primary,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF06d5cd), // Primary
    ),
    dividerColor: const Color(0xFFdfedec),
    // Alternate
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      selectedItemColor: _primary, // Green color for selected tab
      unselectedItemColor: Color(0xFF57636C), // Gray color for unselected tabs
      showSelectedLabels: true,
      showUnselectedLabels: true,
    ),
  );
}

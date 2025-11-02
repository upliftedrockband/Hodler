import 'package:flutter/material.dart';
import 'package:identity_demo/core/theme/app_theme_extensions.dart';

class AppThemes {
  static const _primary = Color(0xFF19DB8A);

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
      // Secondary Text
      error: Color(0xFFc4454d), // Error
    ),
    // Register design tokens as ThemeExtensions
    extensions: const <ThemeExtension<dynamic>>[
      AppSpacing.defaults(),
      AppRadii.defaults(),
      AppSizes.defaults(),
    ],
    // Provide Insets derived from spacing
    // Note: we append here using copyWith via ThemeData later if needed; for now,
    // we can construct AppInsets from defaults (values identical across light/dark).
    // There's no direct way to add non-const factory here, so we'll merge below.
    // A small workaround is to use ThemeData.copyWith with extensions combined.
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
    cardTheme: CardThemeData(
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
  ).copyWith(
    // Merge AppInsets derived from the spacing extension
    extensions: <ThemeExtension<dynamic>>[
      const AppSpacing.defaults(),
      const AppRadii.defaults(),
      const AppSizes.defaults(),
      AppInsets.fromSpacing(const AppSpacing.defaults()),
    ],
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
      // Secondary Background
      onPrimary: Color(0xFF101518),
      // Primary Text
      onSecondary: Color(0xFF4d5155),
      // Secondary Text
      onSurface: Color(0xFF101518),
      // Secondary Text
      error: Color(0xFFc4454d), // Error
    ),
    // Register design tokens as ThemeExtensions
    extensions: const <ThemeExtension<dynamic>>[
      AppSpacing.defaults(),
      AppRadii.defaults(),
      AppSizes.defaults(),
    ],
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
    cardTheme: CardThemeData(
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
  ).copyWith(
    // Merge AppInsets derived from the spacing extension
    extensions: <ThemeExtension<dynamic>>[
      const AppSpacing.defaults(),
      const AppRadii.defaults(),
      const AppSizes.defaults(),
      AppInsets.fromSpacing(const AppSpacing.defaults()),
    ],
  );
}

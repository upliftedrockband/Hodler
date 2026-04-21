import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
class AppThemes {
  static const _primary = Color(0xFF19DB8A);
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: _primary,
    colorScheme: const ColorScheme.dark(
      primary: _primary,
      secondary: Color(0xff159283),
      tertiary: Color(0x1A4CAF50),
      surface: Color(0xFF132121),
      surfaceTint: Color(0xFF101818),
      onPrimary: Colors.white,
      onSecondary: Color(0xFF95a1ac),
      onSurface: Colors.white,
      error: Color(0xFFc4454d),
    ),
    extensions: const <ThemeExtension<dynamic>>[
      AppSpacing.defaults(),
      AppRadii.defaults(),
      AppSizes.defaults(),
    ],
    scaffoldBackgroundColor: const Color(0xFF101818),
    appBarTheme: const AppBarTheme(
      color: Color(0xFF132121),
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Color(0xFF95a1ac)),
      titleLarge: TextStyle(color: Colors.white),
      titleMedium: TextStyle(color: Colors.white),
      titleSmall: TextStyle(color: Color(0xFF95a1ac)),
    ),
    iconTheme: const IconThemeData(
      color: Colors.white,
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF132121),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    buttonTheme: const ButtonThemeData(
      buttonColor: Color(0xFF06d5cd),
      textTheme: ButtonTextTheme.primary,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF06d5cd),
    ),
    dividerColor: const Color(0xFF293d3e),
  ).copyWith(
    extensions: <ThemeExtension<dynamic>>[
      const AppSpacing.defaults(),
      const AppRadii.defaults(),
      const AppSizes.defaults(),
      AppInsets.fromSpacing(const AppSpacing.defaults()),
    ],
  );
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: _primary,
    colorScheme: const ColorScheme.light(
      primary: _primary,
      secondary: Color(0xFF18aa99),
      tertiary: Color(0xb725a2ea),
      surface: Color(0xFFf5fbfb),
      onPrimary: Color(0xFF101518),
      onSecondary: Color(0xFF4d5155),
      onSurface: Color(0xFF101518),
      error: Color(0xFFc4454d),
    ),
    extensions: const <ThemeExtension<dynamic>>[
      AppSpacing.defaults(),
      AppRadii.defaults(),
      AppSizes.defaults(),
    ],
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      color: Color(0xFFf5fbfb),
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF101518)),
      titleTextStyle: TextStyle(
        color: Color(0xFF101518),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFF101518)),
      bodyMedium: TextStyle(color: Color(0xFF4d5155)),
      titleLarge: TextStyle(color: Color(0xFF101518)),
      titleMedium: TextStyle(color: Color(0xFF101518)),
      titleSmall: TextStyle(color: Color(0xFF4d5155)),
    ),
    iconTheme: const IconThemeData(color: Color(0xFF101518)
        ),
    cardTheme: CardThemeData(
      color: const Color(0xFFf5fbfb),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    buttonTheme: const ButtonThemeData(
      buttonColor: Color(0xFF06d5cd),
      textTheme: ButtonTextTheme.primary,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF06d5cd),
    ),
    dividerColor: const Color(0xFFdfedec),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      selectedItemColor: _primary,
      unselectedItemColor: Color(0xFF57636C),
      showSelectedLabels: true,
      showUnselectedLabels: true,
    ),
  ).copyWith(
    extensions: <ThemeExtension<dynamic>>[
      const AppSpacing.defaults(),
      const AppRadii.defaults(),
      const AppSizes.defaults(),
      AppInsets.fromSpacing(const AppSpacing.defaults()),
    ],
  );
}
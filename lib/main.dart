import 'package:flutter/material.dart';
import 'package:identity_demo/screens/dashboard.dart';
import 'package:identity_demo/screens/login_screen.dart';
import 'package:identity_demo/utils/dependancy_injection.dart';
import 'package:identity_demo/utils/theme.dart';

void main() {
  registerServices();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      routes: {
        'login': (_) => const LoginScreen(),
        'home': (_) => const AltDashboardWidget(),
      },
      initialRoute: 'login',
      title: 'Flutter Demo',
      theme: AppThemes.lightTheme, // Use Light Theme
      darkTheme: AppThemes.darkTheme, // Use Dark Theme
      themeMode: ThemeMode.dark, // Automatically switch between light and dark mode
      // home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

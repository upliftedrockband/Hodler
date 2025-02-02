import 'package:flutter/material.dart';
import 'package:identity_demo/utils/dependancy_injection.dart';
import 'package:identity_demo/utils/theme.dart';
import 'package:identity_demo/widgets/app_wrapper.dart';

void main() {
  registerServices();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const AppWrapper(),
      title: 'Hodler',
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: ThemeMode.dark,
    );
  }
}

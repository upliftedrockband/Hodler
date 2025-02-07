import 'package:flutter/material.dart';

import 'core/utils/dependency_injection.dart';
import 'core/utils/theme.dart';
import 'core/widgets/app_wrapper.dart';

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

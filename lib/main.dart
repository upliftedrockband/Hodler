import 'package:flutter/material.dart';
import 'package:identity_demo/screens/home_screen.dart';
import 'package:identity_demo/screens/login_screen.dart';
import 'package:identity_demo/utils/dependancy_injection.dart';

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
        'home': (_) => const HomeScreen(title: 'Flutter Demo Home Page'),
      },
      initialRoute: 'login',
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.black,
          primary: Colors.green[900],
          secondary: Colors.black,
        ),
        useMaterial3: true,
      ),
      // home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/utils/dependency_injection.dart';
import 'core/utils/theme.dart';
import 'core/widgets/app_wrapper.dart';
import 'features/auth/application/auth_bloc.dart';
import 'features/auth/application/auth_events.dart';

void main() {
  registerServices();
  runApp(const HodlerApp());
}

class HodlerApp extends StatelessWidget {
  const HodlerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<AuthBloc>()..add(CheckAuthEvent()),
      child: MaterialApp(
        home: AppWrapper(),
        title: 'Hodler',
        theme: AppThemes.lightTheme,
        darkTheme: AppThemes.darkTheme,
        themeMode: ThemeMode.dark,
      ),
    );
  }
}

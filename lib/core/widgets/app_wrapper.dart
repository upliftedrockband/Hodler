import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_state.dart';
import 'package:hodler/features/server_selection/presentation/server_selection_page.dart';

import '../../features/auth/application/auth_bloc.dart';
import '../../features/auth/application/auth_state.dart';
import '../../features/auth/presentation/login.dart';
import '../../features/dashboard/presentation/dashboard.dart';

class AppWrapper extends StatelessWidget {
  const AppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServerBloc, ServerState>(
      builder: (context, serverState) {
        if (serverState is ServerInitial || serverState is ServerLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (serverState is ServerUnconfigured || serverState is ServerError) {
          return ServerSelectionPage();
        }
        return BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthInitial) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (state is AuthAuthenticated) {
              return const DashboardPage();
            }
            if (state is AuthUnauthenticated || state is AuthError) {
              // Pop all routes to prevent back-navigation to authenticated pages
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              });
              return LoginPage();
            }
            return const Scaffold(body: Center(child: LoadingIndicator()));
          },
        );
      },
    );
  }
}

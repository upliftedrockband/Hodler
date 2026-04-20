import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_state.dart';
import 'package:hodler/features/server_selection/presentation/server_selection_page.dart';
import 'package:hodler/l10n/app_localizations.dart';
import '../../features/auth/application/auth_bloc.dart';
import '../../features/auth/application/auth_state.dart';
import '../../features/auth/presentation/login.dart';
import '../../features/dashboard/presentation/dashboard.dart';
import '../../features/settings/presentation/settings.dart';
import '../../features/transactions/presentation/transactions.dart';

class AppWrapper extends StatelessWidget {
  const AppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServerBloc, ServerState>(
      builder: (context, serverState) {
        // Show a loading indicator while determining server configuration.
        if (serverState is ServerInitial || serverState is ServerLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // No server configured – show server selection screen.
        if (serverState is ServerUnconfigured || serverState is ServerError) {
          return ServerSelectionPage();
        }

        // Server is configured – delegate to auth state.
        return BlocListener<AuthBloc, AuthState>(
          listener: (context, authState) {
            // This listener ensures the widget rebuilds when auth state changes
            // particularly when transitioning to AuthUnauthenticated
          },
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              // Show loading only during initial auth check
              if (state is AuthInitial || state is AuthLoading) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (state is AuthAuthenticated) {
                return _AppWrapperContent();
              }

              // For AuthUnauthenticated, AuthError, or any other state, show login
              return LoginPage();
            },
          ),
        );
      },
    );
  }
}

class _AppWrapperContent extends StatefulWidget {
  @override
  State<_AppWrapperContent> createState() => _AppWrapperContentState();
}

class _AppWrapperContentState extends State<_AppWrapperContent> {
  int _selectedIndex = 1;

  final List<Widget> _pages = [
    const TransactionsPage(),
    const DashboardPage(),
    const SettingsPage(),
  ];

  void _onBottomNavigationBarItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBottomNavigationBar() {
    final l10n = AppLocalizations.of(context)!;

    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: _onBottomNavigationBarItemTapped,
      items: <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: const Icon(Icons.currency_exchange_outlined),
          activeIcon: const Icon(Icons.currency_exchange),
          label: l10n.transactions,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.dashboard_outlined),
          activeIcon: const Icon(Icons.dashboard),
          label: l10n.dashboard,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.account_circle_outlined),
          activeIcon: const Icon(Icons.account_circle),
          label: l10n.account,
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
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
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          return _AppWrapperContent();
        }

        return LoginPage();
      },
    );
  }
}

class _AppWrapperContent extends StatefulWidget {
  @override
  State<_AppWrapperContent> createState() => _AppWrapperContentState();
}

class _AppWrapperContentState extends State<_AppWrapperContent> {
  int _selectedIndex = 0;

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

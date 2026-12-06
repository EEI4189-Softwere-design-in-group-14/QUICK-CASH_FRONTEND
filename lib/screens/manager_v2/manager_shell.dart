import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../login_screen.dart';
import 'manager_api.dart';
import 'manager_kit.dart';
import 'manager_dashboard.dart';
import 'manager_borrowers_tab.dart';
import 'manager_loans_tab.dart';
import 'manager_assign_tab.dart';
import 'manager_reports_tab.dart';

/// Unified Manager UI. Five immediately accessible tabs; no separate
/// "Operations Hub", no demo mode, no KYC, and no owner-only staff controls.
class ManagerShell extends StatefulWidget {
  final UserSession session;
  const ManagerShell({super.key, required this.session});
  @override
  State<ManagerShell> createState() => _ManagerShellState();
}

class _ManagerShellState extends State<ManagerShell> {
  int tab = 0;
  late final ManagerApi api;
  late final List<Widget> views;

  @override
  void initState() {
    super.initState();
    api = ManagerApi(widget.session.token);
    views = [
      ManagerDashboard(
        api: api,
        name: widget.session.name,
        goToTab: (next) => setState(() {
          tab = next;
        }),
      ),
      ManagerBorrowersTab(api: api),
      ManagerLoansTab(api: api),
      ManagerAssignTab(api: api),
      ManagerReportsTab(api: api),
    ];
  }

  void signOut() => Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (route) => false,
  );

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      colorScheme: ColorScheme.fromSeed(seedColor: managerGreen),
      scaffoldBackgroundColor: managerCanvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: managerCanvas,
        foregroundColor: managerGreen,
        elevation: 0,
      ),
    ),
    child: Scaffold(
      appBar: AppBar(
        title: const Text(
          'QuickCash Manager',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: signOut,
          ),
        ],
      ),
      body: IndexedStack(index: tab, children: views),
      bottomNavigationBar: NavigationBar(
        height: 78,
        selectedIndex: tab,
        backgroundColor: Colors.white,
        indicatorColor: managerMint,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) => setState(() {
          tab = index;
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Borrowers',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Loans',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_ind_outlined),
            selectedIcon: Icon(Icons.assignment_ind),
            label: 'Assign',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../login_screen.dart';
import 'admin_api.dart';
import 'admin_home_page.dart';
import 'admin_staff_page.dart';
import 'admin_reports_page.dart';
import 'admin_audit_page.dart';
import 'admin_security_page.dart';
import 'admin_widgets.dart';

/// Dedicated owner UI; never reuses the Manager dashboard for OWNER.
class QcAdminShell extends StatefulWidget {
  final UserSession session;
  const QcAdminShell({super.key, required this.session});

  @override
  State<QcAdminShell> createState() => _QcAdminShellState();
}

class _QcAdminShellState extends State<QcAdminShell> {
  int _tab = 0;
  int _version = 0;
  late final AdminApi _api = AdminApi(widget.session.token);

  void _refresh() => setState(() => _version++);

  @override
  Widget build(BuildContext context) {
    if (widget.session.role.toUpperCase() != 'OWNER') {
      return const Scaffold(
        body: Center(child: Text('OWNER access required.')),
      );
    }

    final pages = <Widget>[
      AdminHomePage(
        key: ValueKey('home-$_version'),
        api: _api,
        onOpenStaff: () => setState(() => _tab = 1),
      ),
      AdminStaffPage(key: ValueKey('staff-$_version'), api: _api),
      AdminReportsPage(key: ValueKey('reports-$_version'), api: _api),
      AdminAuditPage(key: ValueKey('audit-$_version'), api: _api),
    ];
    return Scaffold(
      backgroundColor: qcBackground,
      appBar: AppBar(
        backgroundColor: qcBackground,
        title: const Text(
          'QuickCash Admin',
          style: TextStyle(
            color: qcGreen,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_outlined),
          ),
          IconButton(
            tooltip: 'Security center',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  backgroundColor: qcBackground,
                  appBar: AppBar(title: const Text('Admin security')),
                  body: const AdminSecurityPage(),
                ),
              ),
            ),
            icon: const Icon(Icons.shield_outlined),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (_) => false,
            ),
            icon: const Icon(Icons.logout_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.all(
              const TextStyle(
                color: Color(0xFF203F34),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          child: NavigationBar(
            backgroundColor: Colors.white,
            height: 78,
            selectedIndex: _tab,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: (index) => setState(() => _tab = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.manage_accounts_outlined),
                selectedIcon: Icon(Icons.manage_accounts),
                label: 'Staff',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'Reports',
              ),
              NavigationDestination(
                icon: Icon(Icons.fact_check_outlined),
                selectedIcon: Icon(Icons.fact_check),
                label: 'Audit',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

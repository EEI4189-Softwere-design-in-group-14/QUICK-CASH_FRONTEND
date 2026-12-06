import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../login_screen.dart';
import 'borrower_api.dart';
import 'borrower_home_tab.dart';
import 'borrower_loans_tab.dart';
import 'borrower_schedule_tab.dart';
import 'borrower_payments_tab.dart';
import 'borrower_alerts_tab.dart';
import 'borrower_profile_page.dart';
import 'borrower_support_page.dart';
import 'borrower_services_page.dart';
import 'borrower_widgets.dart';

/// BORROWER_ALL_UI_READY_V3. Behind existing BorrowerRedesignScreen(session:) login entrypoint.
class BorrowerV2Shell extends StatefulWidget {
  final UserSession session;
  const BorrowerV2Shell({super.key, required this.session});
  @override
  State<BorrowerV2Shell> createState() => _BorrowerV2ShellState();
}

class _BorrowerV2ShellState extends State<BorrowerV2Shell> {
  int tab = 0;
  int revision = 0;
  late final BorrowerApi api = BorrowerApi(widget.session);

  void select(int value) => setState(() => tab = value);
  void refresh() => setState(() => revision++);

  void signOut() => Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    (route) => false,
  );

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      BorrowerHomeTab(
        key: ValueKey('home-$revision'),
        api: api,
        onNavigate: select,
        onRefresh: refresh,
      ),
      BorrowerLoansTab(
        key: ValueKey('loans-$revision'),
        api: api,
        onRefresh: refresh,
      ),
      BorrowerScheduleTab(key: ValueKey('schedule-$revision'), api: api),
      BorrowerPaymentsTab(key: ValueKey('payments-$revision'), api: api),
      BorrowerAlertsTab(key: ValueKey('alerts-$revision'), api: api),
    ];
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: qcGreen),
        scaffoldBackgroundColor: qcBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: qcBg,
          foregroundColor: qcInk,
          elevation: 0,
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'QuickCash',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: qcGreen,
                  fontSize: 18,
                ),
              ),
              Text(
                'BORROWER V2',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: qcGreen,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'All borrower features',
              icon: const Icon(Icons.apps_outlined),
              onPressed: () =>
                  borrowerOpen(context, BorrowerServicesPage(api: api)),
            ),
            IconButton(
              tooltip: 'Help & complaints',
              icon: const Icon(Icons.support_agent_outlined),
              onPressed: () =>
                  borrowerOpen(context, BorrowerSupportPage(api: api)),
            ),
            IconButton(
              tooltip: 'My profile',
              icon: const Icon(Icons.person_outline),
              onPressed: () => borrowerOpen(
                context,
                BorrowerProfilePage(api: api, onSignOut: signOut),
              ),
            ),
            IconButton(
              tooltip: 'Refresh',
              icon: const Icon(Icons.refresh),
              onPressed: refresh,
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(15, 12, 15, 25),
            children: [screens[tab]],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE2F2EA),
          height: 75,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          selectedIndex: tab,
          onDestinationSelected: select,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet),
              label: 'Loans',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Schedule',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Payments',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_outlined),
              selectedIcon: Icon(Icons.notifications),
              label: 'Alerts',
            ),
          ],
        ),
      ),
    );
  }
}

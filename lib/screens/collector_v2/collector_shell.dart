import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../login_screen.dart';
import 'collector_api.dart';
import 'collector_assigned_tab.dart';
import 'collector_due_tab.dart';
import 'collector_home_tab.dart';
import 'collector_offline_tab.dart';
import 'collector_receipts_page.dart';
import 'collector_search_tab.dart';
import 'collector_widgets.dart';

class CollectorV2Shell extends StatefulWidget {
  final UserSession session;
  const CollectorV2Shell({super.key, required this.session});
  @override
  State<CollectorV2Shell> createState() => _CollectorV2ShellState();
}

class _CollectorV2ShellState extends State<CollectorV2Shell> {
  int _tab = 0;
  int _version = 0;
  late final CollectorApi api;

  @override
  void initState() {
    super.initState();
    api = CollectorApi(widget.session.token);
  }

  void _refresh() => setState(() => _version++);
  void _goto(int index) => setState(() => _tab = index);
  void _openReceipts() => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => CollectorReceiptsPage(api: api)),
  );
  void _logout() => Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    (_) => false,
  );

  @override
  Widget build(BuildContext context) {
    final tabs = <Widget>[
      CollectorHomeTab(
        key: ValueKey('home-$_version'),
        api: api,
        name: widget.session.name,
        onTab: _goto,
        onReceipts: _openReceipts,
      ),
      CollectorAssignedTab(key: ValueKey('assigned-$_version'), api: api),
      CollectorDueTab(key: ValueKey('due-$_version'), api: api),
      CollectorSearchTab(key: ValueKey('search-$_version'), api: api),
      CollectorOfflineTab(
        key: ValueKey('offline-$_version'),
        onReceipts: _openReceipts,
      ),
    ];
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: CollectorStyle.green),
        scaffoldBackgroundColor: CollectorStyle.bg,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'QuickCash Collector',
            style: TextStyle(
              color: CollectorStyle.green,
              fontWeight: FontWeight.w900,
            ),
          ),
          backgroundColor: CollectorStyle.bg,
          actions: [
            IconButton(
              tooltip: 'Receipts',
              icon: const Icon(Icons.receipt_long_outlined),
              onPressed: _openReceipts,
            ),
            IconButton(
              tooltip: 'Refresh',
              icon: const Icon(Icons.refresh),
              onPressed: _refresh,
            ),
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout_outlined),
              onPressed: _logout,
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async => _refresh(),
          child: ListView(
            key: ValueKey('tab-$_tab-$_version'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(15, 14, 15, 26),
            children: [tabs[_tab]],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: _goto,
          backgroundColor: Colors.white,
          indicatorColor: CollectorStyle.pale,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'Assigned',
            ),
            NavigationDestination(
              icon: Icon(Icons.today_outlined),
              selectedIcon: Icon(Icons.today),
              label: 'Due',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_outlined),
              selectedIcon: Icon(Icons.person_search),
              label: 'Search',
            ),
            NavigationDestination(
              icon: Icon(Icons.cloud_outlined),
              selectedIcon: Icon(Icons.cloud_done_outlined),
              label: 'Offline',
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'collector_api.dart';
import 'collector_widgets.dart';

class CollectorHomeTab extends StatefulWidget {
  final CollectorApi api;
  final String name;
  final ValueChanged<int> onTab;
  final VoidCallback onReceipts;
  const CollectorHomeTab({
    super.key,
    required this.api,
    required this.name,
    required this.onTab,
    required this.onReceipts,
  });
  @override
  State<CollectorHomeTab> createState() => _CollectorHomeTabState();
}

class _CollectorHomeTabState extends State<CollectorHomeTab> {
  late Future<Map<String, dynamic>> dashboard;
  late Future<Map<String, dynamic>> dues;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    dashboard = widget.api.dashboard();
    dues = widget.api.dueSummary();
  }

  void _reload() => setState(_load);

  Widget _metric(String title, String value, IconData icon) =>
      CollectorStyle.card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: CollectorStyle.green),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: CollectorStyle.muted)),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: CollectorStyle.ink,
              ),
            ),
          ],
        ),
      );
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CollectorStyle.heading(
        'Hello, ${widget.name}',
        'Your collections and assignments · live backend',
      ),
      const SizedBox(height: 13),
      CollectorFuture<Map<String, dynamic>>(
        future: dashboard,
        retry: _reload,
        builder: (data) => Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: CollectorStyle.deep,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Collected today',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    CollectorStyle.money(data['totalCollectedToday']),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Payments recorded: ${CollectorStyle.value(data['todayPaymentCount'])}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: _metric(
                    'Assigned active loans',
                    CollectorStyle.value(data['assignedActiveLoans']),
                    Icons.assignment_turned_in_outlined,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _metric(
                    'Total outstanding',
                    CollectorStyle.money(data['totalOutstandingBalance']),
                    Icons.account_balance_wallet_outlined,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      CollectorFuture<Map<String, dynamic>>(
        future: dues,
        retry: _reload,
        builder: (data) => Row(
          children: [
            Expanded(
              child: _metric(
                'Due today',
                CollectorStyle.value(data['dueOnDateCount']),
                Icons.today_outlined,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _metric(
                'Overdue',
                CollectorStyle.value(data['overdueCount']),
                Icons.warning_amber_outlined,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      const Text(
        'Today\'s actions',
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 10),
      CollectorStyle.action(
        'Record payment',
        'Choose an assigned loan by borrower name',
        Icons.add_card_outlined,
        () => widget.onTab(1),
      ),
      CollectorStyle.action(
        'Due & overdue worklist',
        'Remaining installments and missed dates',
        Icons.event_note_outlined,
        () => widget.onTab(2),
      ),
      CollectorStyle.action(
        'Find a borrower',
        'Search only your assigned borrowers',
        Icons.person_search_outlined,
        () => widget.onTab(3),
      ),
      CollectorStyle.action(
        'Receipts',
        'Search server-confirmed payments',
        Icons.receipt_long_outlined,
        widget.onReceipts,
      ),
      CollectorStyle.action(
        'Offline / sync status',
        'Local queue status and safety guidance',
        Icons.cloud_outlined,
        () => widget.onTab(4),
      ),
    ],
  );
}

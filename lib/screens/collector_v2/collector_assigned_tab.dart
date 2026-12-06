import 'package:flutter/material.dart';

import 'collector_api.dart';
import 'collector_loan_page.dart';
import 'collector_widgets.dart';

class CollectorAssignedTab extends StatefulWidget {
  final CollectorApi api;
  const CollectorAssignedTab({super.key, required this.api});
  @override
  State<CollectorAssignedTab> createState() => _CollectorAssignedTabState();
}

class _CollectorAssignedTabState extends State<CollectorAssignedTab> {
  late Future<List<Map<String, dynamic>>> future;
  String query = '';
  String filter = 'All';
  @override
  void initState() {
    super.initState();
    future = widget.api.loans();
  }

  void reload() => setState(() => future = widget.api.loans());
  void open(Map<String, dynamic> loan) {
    final id = CollectorStyle.id(loan['loanId']);
    if (id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CollectorLoanPage(api: widget.api, loanId: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CollectorStyle.heading(
        'Assigned loans',
        'Only loans assigned to your Collector account',
      ),
      const SizedBox(height: 13),
      TextField(
        onChanged: (value) =>
            setState(() => query = value.toLowerCase().trim()),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Borrower name or loan code',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 9),
      Wrap(
        spacing: 8,
        children: [
          for (final value in const ['All', 'Active', 'Other'])
            ChoiceChip(
              label: Text(value),
              selected: filter == value,
              onSelected: (_) => setState(() => filter = value),
            ),
        ],
      ),
      const SizedBox(height: 12),
      CollectorFuture<List<Map<String, dynamic>>>(
        future: future,
        retry: reload,
        builder: (loans) {
          final matching = loans.where((loan) {
            final haystack = '${loan['borrowerName']} ${loan['loanCode']}'
                .toLowerCase();
            final state = '${loan['status']}'.toUpperCase();
            return haystack.contains(query) &&
                (filter == 'All' ||
                    (filter == 'Active'
                        ? state == 'ACTIVE'
                        : state != 'ACTIVE'));
          }).toList();
          if (matching.isEmpty) {
            return CollectorStyle.empty('No matching assigned loans.');
          }
          return Column(
            children: [
              for (final loan in matching)
                CollectorStyle.action(
                  CollectorStyle.value(loan['borrowerName'], 'Borrower'),
                  '${CollectorStyle.value(loan['loanCode'])} · '
                  '${CollectorStyle.value(loan['status'])} · '
                  'Outstanding ${CollectorStyle.money(loan['outstandingBalance'])}',
                  Icons.account_balance_wallet_outlined,
                  () => open(loan),
                ),
            ],
          );
        },
      ),
    ],
  );
}

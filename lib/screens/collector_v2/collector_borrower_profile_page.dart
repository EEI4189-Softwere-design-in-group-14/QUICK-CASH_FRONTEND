import 'package:flutter/material.dart';

import 'collector_api.dart';
import 'collector_loan_page.dart';
import 'collector_widgets.dart';

/// Identity details are taken only from the assignment-scoped search API.
class CollectorBorrowerProfilePage extends StatelessWidget {
  final CollectorApi api;
  final Map<String, dynamic> borrower;
  const CollectorBorrowerProfilePage({
    super.key,
    required this.api,
    required this.borrower,
  });

  @override
  Widget build(BuildContext context) {
    final loanId = CollectorStyle.id(borrower['loanId']);
    return Scaffold(
      appBar: AppBar(title: const Text('Assigned borrower')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CollectorStyle.heading(
            CollectorStyle.value(borrower['borrowerName']),
            'Only details for this authorized assignment',
          ),
          const SizedBox(height: 13),
          CollectorStyle.card(
            child: Column(
              children: [
                CollectorStyle.row('Borrower code', borrower['borrowerCode']),
                CollectorStyle.row('Phone', borrower['phone']),
                CollectorStyle.row('Loan code', borrower['loanCode']),
                CollectorStyle.row(
                  'Outstanding',
                  CollectorStyle.money(borrower['outstandingBalance']),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: loanId == null
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          CollectorLoanPage(api: api, loanId: loanId),
                    ),
                  ),
            icon: const Icon(Icons.account_balance_wallet_outlined),
            label: const Text('View loan, due and payments'),
          ),
          const SizedBox(height: 9),
          const Text(
            'Address and additional identity data are not available '
            'through this Collector search endpoint. No private records '
            'from other collectors are requested.',
            style: TextStyle(color: CollectorStyle.muted),
          ),
        ],
      ),
    );
  }
}

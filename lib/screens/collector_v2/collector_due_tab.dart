import 'package:flutter/material.dart';

import 'collector_api.dart';
import 'collector_loan_page.dart';
import 'collector_widgets.dart';

class CollectorDueTab extends StatefulWidget {
  final CollectorApi api;
  const CollectorDueTab({super.key, required this.api});
  @override
  State<CollectorDueTab> createState() => _CollectorDueTabState();
}

class _CollectorDueTabState extends State<CollectorDueTab> {
  late Future<List<Map<String, dynamic>>> future;
  late Future<Map<String, dynamic>> summary;
  String view = 'All';
  @override
  void initState() {
    super.initState();
    reloadData();
  }

  void reloadData() {
    future = widget.api.due();
    summary = widget.api.dueSummary();
  }

  void reload() => setState(reloadData);
  void open(Map<String, dynamic> item) {
    final id = CollectorStyle.id(item['loanId']);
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
        'Today\'s dues',
        'Actual unpaid installments assigned to you',
      ),
      const SizedBox(height: 12),
      CollectorFuture<Map<String, dynamic>>(
        future: summary,
        retry: reload,
        builder: (s) => CollectorStyle.card(
          child: Column(
            children: [
              CollectorStyle.row('Due today', s['dueOnDateCount']),
              CollectorStyle.row('Overdue installments', s['overdueCount']),
              CollectorStyle.row(
                'Total remaining due',
                CollectorStyle.money(s['totalRemainingDue']),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 7,
        children: [
          for (final choice in const ['All', 'Today', 'Overdue'])
            ChoiceChip(
              label: Text(choice),
              selected: view == choice,
              onSelected: (_) => setState(() => view = choice),
            ),
        ],
      ),
      const SizedBox(height: 8),
      CollectorFuture<List<Map<String, dynamic>>>(
        future: future,
        retry: reload,
        builder: (rows) {
          final filtered = rows
              .where(
                (r) =>
                    view == 'All' ||
                    (view == 'Today'
                        ? '${r['dueStatus']}' == 'DUE_ON_DATE'
                        : '${r['dueStatus']}' == 'OVERDUE'),
              )
              .toList();
          if (filtered.isEmpty) {
            return CollectorStyle.empty(
              'No unpaid installments in this category.',
            );
          }
          return Column(
            children: [
              for (final item in filtered)
                CollectorStyle.card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              CollectorStyle.value(item['borrowerName']),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                              ),
                            ),
                          ),
                          Text(
                            CollectorStyle.value(item['dueStatus']),
                            style: const TextStyle(
                              color: CollectorStyle.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      CollectorStyle.row('Loan', item['loanCode']),
                      CollectorStyle.row('Due date', item['dueDate']),
                      CollectorStyle.row(
                        'Original amount',
                        CollectorStyle.money(item['totalDue']),
                      ),
                      CollectorStyle.row(
                        'Already paid',
                        CollectorStyle.money(item['paidAmount']),
                      ),
                      CollectorStyle.row(
                        'Remaining',
                        CollectorStyle.money(item['remainingAmount']),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => open(item),
                          icon: const Icon(Icons.payments_outlined),
                          label: const Text('View / collect'),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

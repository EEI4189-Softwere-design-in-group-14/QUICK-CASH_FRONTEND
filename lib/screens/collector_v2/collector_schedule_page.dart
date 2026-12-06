import 'package:flutter/material.dart';

import 'collector_api.dart';
import 'collector_widgets.dart';

/// The existing Collector due endpoint only exposes installments due by
/// today, not the complete future schedule. Never invent upcoming items.
class CollectorSchedulePage extends StatefulWidget {
  final CollectorApi api;
  final int loanId;
  final String borrowerName;
  const CollectorSchedulePage({
    super.key,
    required this.api,
    required this.loanId,
    required this.borrowerName,
  });
  @override
  State<CollectorSchedulePage> createState() => _CollectorSchedulePageState();
}

class _CollectorSchedulePageState extends State<CollectorSchedulePage> {
  late Future<List<Map<String, dynamic>>> future;
  @override
  void initState() {
    super.initState();
    future = widget.api.due();
  }

  void reload() => setState(() => future = widget.api.due());
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Repayment dues')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CollectorStyle.heading('Due installments', widget.borrowerName),
        const SizedBox(height: 12),
        CollectorStyle.card(
          child: const Text(
            'This list contains only outstanding installments due on or '
            'before today. A complete future installment schedule requires '
            'a Collector-authorized backend endpoint.',
            style: TextStyle(color: CollectorStyle.muted),
          ),
        ),
        const SizedBox(height: 10),
        CollectorFuture<List<Map<String, dynamic>>>(
          future: future,
          retry: reload,
          builder: (all) {
            final items = all
                .where(
                  (row) => CollectorStyle.id(row['loanId']) == widget.loanId,
                )
                .toList();
            if (items.isEmpty) {
              return CollectorStyle.empty('No currently unpaid installments.');
            }
            return Column(
              children: [
                for (final e in items)
                  CollectorStyle.card(
                    child: Column(
                      children: [
                        CollectorStyle.row(
                          'Installment',
                          e['installmentNumber'],
                        ),
                        CollectorStyle.row('Due date', e['dueDate']),
                        CollectorStyle.row('Status', e['dueStatus']),
                        CollectorStyle.row(
                          'Total due',
                          CollectorStyle.money(e['totalDue']),
                        ),
                        CollectorStyle.row(
                          'Already paid',
                          CollectorStyle.money(e['paidAmount']),
                        ),
                        CollectorStyle.row(
                          'Remaining',
                          CollectorStyle.money(e['remainingAmount']),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

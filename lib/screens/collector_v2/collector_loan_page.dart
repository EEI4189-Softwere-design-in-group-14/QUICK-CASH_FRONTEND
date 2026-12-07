import 'package:flutter/material.dart';

import 'collector_api.dart';
import 'collector_followups_page.dart';
import 'collector_payment_page.dart';
import 'collector_receipts_page.dart';
import 'collector_schedule_page.dart';
import 'collector_widgets.dart';

class CollectorLoanPage extends StatefulWidget {
  final CollectorApi api;
  final int loanId;
  const CollectorLoanPage({super.key, required this.api, required this.loanId});
  @override
  State<CollectorLoanPage> createState() => _CollectorLoanPageState();
}

class _CollectorLoanPageState extends State<CollectorLoanPage> {
  late Future<Map<String, dynamic>> loan;
  late Future<Map<String, dynamic>> nextInstallment;
  late Future<List<Map<String, dynamic>>> due;
  late Future<List<Map<String, dynamic>>> payments;
  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    loan = widget.api.loan(widget.loanId);
    nextInstallment = widget.api.nextInstallment(widget.loanId);
    due = widget.api.due();
    payments = widget.api.payments(widget.loanId);
  }

  void refresh() => setState(load);
  Future<void> open(Widget page) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    if (mounted) refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Assigned loan details'),
      actions: [
        IconButton(
          tooltip: 'Refresh',
          onPressed: refresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CollectorFuture<Map<String, dynamic>>(
          future: loan,
          retry: refresh,
          builder: (item) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CollectorStyle.heading(
                CollectorStyle.value(item['borrowerName'], 'Borrower'),
                '${CollectorStyle.value(item['loanCode'])} · '
                '${CollectorStyle.value(item['status'])}',
              ),
              const SizedBox(height: 12),
              CollectorStyle.card(
                child: Column(
                  children: [
                    CollectorStyle.row(
                      'Approved amount',
                      CollectorStyle.money(item['approvedAmount']),
                    ),
                    CollectorStyle.row(
                      'Outstanding balance',
                      CollectorStyle.money(item['outstandingBalance']),
                    ),
                    CollectorStyle.row('Loan status', item['status']),
                  ],
                ),
              ),
              const SizedBox(height: 11),
              CollectorFuture<Map<String, dynamic>>(
                future: nextInstallment,
                retry: refresh,
                builder: (next) => CollectorStyle.card(
                  child: Column(
                    children: [
                      CollectorStyle.row(
                        'Next Installment Amount',
                        next['remainingAmount'] != null
                            ? CollectorStyle.money(next['remainingAmount'])
                            : next['status'] == 'ALL_PAID'
                            ? 'All installments paid'
                            : 'Schedule not available',
                      ),
                      CollectorStyle.row('Next Due Date', next['dueDate']),
                      CollectorStyle.row(
                        'Installment Number',
                        next['installmentNumber'],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 11),
              if ('${item['status']}'.toUpperCase() == 'ACTIVE')
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () =>
                        open(CollectorPaymentPage(api: widget.api, loan: item)),
                    icon: const Icon(Icons.payments_outlined),
                    label: const Text('Record full / partial payment'),
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => open(
                  CollectorSchedulePage(
                    api: widget.api,
                    loanId: widget.loanId,
                    borrowerName: CollectorStyle.value(item['borrowerName']),
                  ),
                ),
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('View due / overdue schedule'),
              ),
              OutlinedButton.icon(
                onPressed: () => open(
                  CollectorFollowupsPage(
                    api: widget.api,
                    loanId: widget.loanId,
                    borrowerName: CollectorStyle.value(item['borrowerName']),
                  ),
                ),
                icon: const Icon(Icons.phone_forwarded_outlined),
                label: const Text('Follow-up history & notes'),
              ),
              OutlinedButton.icon(
                onPressed: () => open(
                  CollectorReceiptsPage(
                    api: widget.api,
                    initialLoanId: widget.loanId,
                  ),
                ),
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Payments & receipts'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Due / overdue installments',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        CollectorFuture<List<Map<String, dynamic>>>(
          future: due,
          retry: refresh,
          builder: (all) {
            final rows = all
                .where((e) => CollectorStyle.id(e['loanId']) == widget.loanId)
                .toList();
            if (rows.isEmpty) {
              return CollectorStyle.empty(
                'No unpaid installments due now. This is not the full repayment schedule.',
              );
            }
            return Column(
              children: [
                for (final e in rows)
                  CollectorStyle.card(
                    child: Column(
                      children: [
                        CollectorStyle.row('Due date', e['dueDate']),
                        CollectorStyle.row(
                          'Installment',
                          e['installmentNumber'],
                        ),
                        CollectorStyle.row('Status', e['dueStatus']),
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
        const SizedBox(height: 14),
        const Text(
          'Recent payments',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        const SizedBox(height: 8),
        CollectorFuture<List<Map<String, dynamic>>>(
          future: payments,
          retry: refresh,
          builder: (rows) => rows.isEmpty
              ? CollectorStyle.empty('No recorded payments yet.')
              : Column(
                  children: [
                    for (final p in rows.take(10))
                      CollectorStyle.card(
                        child: Column(
                          children: [
                            CollectorStyle.row('Reference', p['paymentCode']),
                            CollectorStyle.row('Date', p['paymentDate']),
                            CollectorStyle.row(
                              'Amount',
                              CollectorStyle.money(p['amount']),
                            ),
                            CollectorStyle.row('Status', p['status']),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';

import 'borrower_api.dart';
import 'borrower_application_page.dart';
import 'borrower_services_page.dart';
import 'borrower_loan_detail_page.dart';
import 'borrower_widgets.dart';

class BorrowerHomeTab extends StatefulWidget {
  final BorrowerApi api;
  final ValueChanged<int> onNavigate;
  final VoidCallback onRefresh;
  const BorrowerHomeTab({
    super.key,
    required this.api,
    required this.onNavigate,
    required this.onRefresh,
  });
  @override
  State<BorrowerHomeTab> createState() => _BorrowerHomeTabState();
}

class _BorrowerHomeTabState extends State<BorrowerHomeTab> {
  late final Future<Map<String, dynamic>> dashboard = widget.api.dashboard();
  late final Future<List<Map<String, dynamic>>> loans = widget.api.loans();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      BorrowerSection(
        'Hello, ${widget.api.session.name}',
        subtitle:
            'Borrower V2 · Loan overview, due payments and account services',
      ),
      BorrowerPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.apps_outlined, color: qcGreen),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text(
                    'All borrower features',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
                const BorrowerTag('V2'),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Application, guarantor, final terms, cancellation, installments, PDF receipts, complaints, profile security and notification settings.',
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () =>
                  borrowerOpen(context, BorrowerServicesPage(api: widget.api)),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Open all borrower services'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      BorrowerAsync<Map<String, dynamic>>(
        future: dashboard,
        builder: (data) {
          final cards = data['loans'] is List
              ? (data['loans'] as List)
                    .whereType<Map>()
                    .map((e) => Map<String, dynamic>.from(e))
                    .toList()
              : <Map<String, dynamic>>[];
          final active = cards
              .where((e) => '${e['status']}'.toUpperCase() == 'ACTIVE')
              .toList();
          final next = active.isEmpty ? null : active.first;
          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(21),
                decoration: BoxDecoration(
                  color: qcDeepGreen,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL OUTSTANDING',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      borrowerMoney(data['activeOutstanding']),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 28,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${borrowerLabel(data['activeLoans'], '0')} active loan(s)',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: BorrowerPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Next installment',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            borrowerMoney(next?['nextInstallmentRemaining']),
                            style: const TextStyle(
                              color: qcGreen,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            borrowerDate(next?['nextDueDate']),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: BorrowerPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Paid so far',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            borrowerMoney(data['activePaid']),
                            style: const TextStyle(
                              color: qcGreen,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${data['totalLoans'] ?? 0} total loan(s)',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              BorrowerPanel(
                child: Column(
                  children: [
                    BorrowerDataRow(
                      'Total loan applications',
                      '${data['totalLoans'] ?? '-'}',
                    ),
                    BorrowerDataRow(
                      'Unread notifications',
                      '${data['unreadNotifications'] ?? '-'}',
                    ),
                    const Divider(),
                    if (next != null) ...[
                      BorrowerDataRow(
                        'Next payment date',
                        borrowerDate(next['nextDueDate']),
                      ),
                      BorrowerDataRow(
                        'Current active loan',
                        borrowerLabel(next['loanCode']),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('View loan details'),
                        onPressed: () {
                          final id = borrowerLoanId(next);
                          if (id != null) {
                            borrowerOpen(
                              context,
                              BorrowerLoanDetailPage(
                                api: widget.api,
                                loanId: id,
                              ),
                            );
                          }
                        },
                      ),
                    ] else
                      const Text(
                        'No active loan. You can review your applications under My Loans.',
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      const SizedBox(height: 15),
      const Text(
        'Quick actions',
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
      ),
      const SizedBox(height: 10),
      BorrowerAsync<List<Map<String, dynamic>>>(
        future: loans,
        builder: (rows) {
          final blocked = borrowerHasOpenLoan(rows);
          return BorrowerPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Apply for a loan'),
                  onPressed: blocked
                      ? null
                      : () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  BorrowerApplicationPage(api: widget.api),
                            ),
                          );
                          if (mounted) widget.onRefresh();
                        },
                ),
                if (blocked)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'New application unavailable: an existing PENDING, APPROVED or ACTIVE loan/application must finish first.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF946000)),
                    ),
                  ),
                const SizedBox(height: 7),
                OutlinedButton.icon(
                  onPressed: () => widget.onNavigate(2),
                  icon: const Icon(Icons.event_note),
                  label: const Text('Repayment schedule'),
                ),
                OutlinedButton.icon(
                  onPressed: () => widget.onNavigate(3),
                  icon: const Icon(Icons.receipt_long),
                  label: const Text('My receipts'),
                ),
                OutlinedButton.icon(
                  onPressed: () => widget.onNavigate(4),
                  icon: const Icon(Icons.notifications),
                  label: const Text('Loan notifications'),
                ),
              ],
            ),
          );
        },
      ),
    ],
  );
}

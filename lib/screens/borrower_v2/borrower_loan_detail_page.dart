import 'package:flutter/material.dart';

import 'borrower_api.dart';
import 'borrower_schedule_tab.dart';
import 'borrower_payments_tab.dart';
import 'borrower_terms_page.dart';
import 'borrower_widgets.dart';

class BorrowerLoanDetailPage extends StatefulWidget {
  final BorrowerApi api;
  final int loanId;
  const BorrowerLoanDetailPage({
    super.key,
    required this.api,
    required this.loanId,
  });
  @override
  State<BorrowerLoanDetailPage> createState() => _BorrowerLoanDetailPageState();
}

class _BorrowerLoanDetailPageState extends State<BorrowerLoanDetailPage> {
  late Future<Map<String, dynamic>> detail;
  late Future<Map<String, dynamic>> summary;
  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    detail = widget.api.loanDetails(widget.loanId);
    summary = widget.api.repaymentSummary(widget.loanId);
  }

  void refresh() => setState(reload);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Loan details'),
      actions: [
        IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        BorrowerAsync<Map<String, dynamic>>(
          future: detail,
          builder: (res) {
            final loan = res['loan'] is Map
                ? Map<String, dynamic>.from(res['loan'] as Map)
                : res;
            final status = borrowerLabel(loan['status']);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BorrowerSection(
                  borrowerLabel(loan['loanCode'], 'My loan'),
                  subtitle:
                      'Your loan details are visible only to your account',
                ),
                BorrowerPanel(
                  child: Column(
                    children: [
                      BorrowerTag(status),
                      const SizedBox(height: 10),
                      BorrowerDataRow(
                        'Requested amount',
                        borrowerMoney(loan['requestedAmount']),
                      ),
                      BorrowerDataRow(
                        'Approved amount',
                        borrowerMoney(loan['approvedAmount']),
                      ),
                      BorrowerDataRow(
                        'Outstanding',
                        borrowerMoney(loan['outstandingBalance']),
                      ),
                      BorrowerDataRow(
                        'Purpose',
                        borrowerLabel(loan['purpose']),
                      ),
                      BorrowerDataRow(
                        'Repayment months',
                        borrowerLabel(res['repaymentMonths']),
                      ),
                      BorrowerDataRow(
                        'Interest rate',
                        borrowerLabel(res['interestRate']),
                      ),
                      BorrowerDataRow(
                        'Reviewed',
                        borrowerDate(res['reviewedAt']),
                      ),
                      if (status.toUpperCase() == 'REJECTED')
                        BorrowerDataRow(
                          'Rejection reason',
                          borrowerLabel(loan['rejectionReason']),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (status.toUpperCase() == 'APPROVED')
                  OutlinedButton.icon(
                    onPressed: () => borrowerOpen(
                      context,
                      BorrowerTermsPage(api: widget.api, loan: loan),
                    ),
                    icon: const Icon(Icons.fact_check),
                    label: const Text('Final terms & consent status'),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        BorrowerAsync<Map<String, dynamic>>(
          future: summary,
          builder: (data) => BorrowerPanel(
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Repayment summary',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
                  ),
                ),
                const SizedBox(height: 6),
                BorrowerDataRow(
                  'Total principal',
                  borrowerMoney(data['totalPrincipal']),
                ),
                BorrowerDataRow('Total paid', borrowerMoney(data['totalPaid'])),
                BorrowerDataRow(
                  'Outstanding',
                  borrowerMoney(data['outstandingBalance']),
                ),
                BorrowerDataRow(
                  'Paid installments',
                  '${data['paidInstallments'] ?? '-'} / ${data['totalInstallments'] ?? '-'}',
                ),
                BorrowerDataRow(
                  'Next unpaid date',
                  borrowerDate(data['nextDueDate']),
                ),
                BorrowerDataRow(
                  'Next unpaid',
                  borrowerMoney(data['nextInstallmentRemaining']),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 9),
        FilledButton.icon(
          onPressed: () => borrowerOpen(
            context,
            Scaffold(
              appBar: AppBar(title: const Text('My loan schedule')),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  BorrowerScheduleTab(
                    api: widget.api,
                    selectedLoanId: widget.loanId,
                  ),
                ],
              ),
            ),
          ),
          icon: const Icon(Icons.calendar_month),
          label: const Text('View full installment schedule'),
        ),
        const SizedBox(height: 9),
        OutlinedButton.icon(
          onPressed: () => borrowerOpen(
            context,
            Scaffold(
              appBar: AppBar(title: const Text('Loan payments')),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  BorrowerPaymentsTab(
                    api: widget.api,
                    selectedLoanId: widget.loanId,
                  ),
                ],
              ),
            ),
          ),
          icon: const Icon(Icons.receipt_long),
          label: const Text('Payment history & receipts'),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';

import 'borrower_api.dart';
import 'borrower_application_page.dart';
import 'borrower_loan_detail_page.dart';
import 'borrower_pending_cancel_page.dart';
import 'borrower_terms_page.dart';
import 'borrower_widgets.dart';

class BorrowerLoansTab extends StatefulWidget {
  final BorrowerApi api;
  final VoidCallback onRefresh;
  const BorrowerLoansTab({
    super.key,
    required this.api,
    required this.onRefresh,
  });
  @override
  State<BorrowerLoansTab> createState() => _BorrowerLoansTabState();
}

class _BorrowerLoansTabState extends State<BorrowerLoansTab> {
  late Future<List<Map<String, dynamic>>> future;
  String filter = 'ALL';

  @override
  void initState() {
    super.initState();
    future = widget.api.loans();
  }

  void reload() => setState(() => future = widget.api.loans());

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const BorrowerSection(
        'My loans',
        subtitle: 'Applications, approvals, balances and decisions',
      ),
      BorrowerAsync<List<Map<String, dynamic>>>(
        future: future,
        builder: (loans) {
          final blocked = borrowerHasOpenLoan(loans);
          final visible =
              loans
                  .where(
                    (loan) =>
                        filter == 'ALL' ||
                        '${loan['status']}'.toUpperCase() == filter,
                  )
                  .toList()
                ..sort(
                  (a, b) => '${b['applicationDate'] ?? ''}'.compareTo(
                    '${a['applicationDate'] ?? ''}',
                  ),
                );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BorrowerPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (blocked)
                      const Text(
                        'An existing open application or loan prevents a new loan request.',
                        style: TextStyle(color: Color(0xFF946000)),
                      )
                    else
                      const Text(
                        'You can request a new loan. The server must approve your borrower account first.',
                      ),
                    const SizedBox(height: 9),
                    FilledButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('New loan application'),
                      onPressed: blocked
                          ? null
                          : () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      BorrowerApplicationPage(api: widget.api),
                                ),
                              );
                              reload();
                              widget.onRefresh();
                            },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final value in [
                      'ALL',
                      'PENDING',
                      'APPROVED',
                      'ACTIVE',
                      'COMPLETED',
                      'REJECTED',
                      'CANCELLED',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(borrowerLabel(value)),
                          selected: filter == value,
                          onSelected: (_) => setState(() => filter = value),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (visible.isEmpty)
                const BorrowerPanel(child: Text('No matching loans.')),
              for (final loan in visible)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: BorrowerPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                borrowerLabel(
                                  loan['loanCode'],
                                  'Loan application',
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            BorrowerTag('${loan['status'] ?? 'UNKNOWN'}'),
                          ],
                        ),
                        const SizedBox(height: 9),
                        BorrowerDataRow(
                          'Requested',
                          borrowerMoney(loan['requestedAmount']),
                        ),
                        BorrowerDataRow(
                          'Approved',
                          borrowerMoney(loan['approvedAmount']),
                        ),
                        BorrowerDataRow(
                          'Outstanding',
                          borrowerMoney(loan['outstandingBalance']),
                        ),
                        BorrowerDataRow(
                          'Applied on',
                          borrowerDate(loan['applicationDate']),
                        ),
                        if ('${loan['status']}'.toUpperCase() == 'REJECTED')
                          BorrowerDataRow(
                            'Reason',
                            borrowerLabel(loan['rejectionReason']),
                          ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () {
                            final id = borrowerLoanId(loan);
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
                          icon: const Icon(Icons.visibility_outlined),
                          label: const Text('View loan details'),
                        ),
                        if ('${loan['status']}'.toUpperCase() == 'PENDING') ...[
                          const SizedBox(height: 7),
                          OutlinedButton.icon(
                            onPressed: () => borrowerOpen(
                              context,
                              BorrowerPendingCancelPage(
                                api: widget.api,
                                loan: loan,
                              ),
                            ),
                            icon: const Icon(Icons.cancel_outlined),
                            label: const Text(
                              'Cancel pending request (UI ready)',
                            ),
                          ),
                        ],
                        if ('${loan['status']}'.toUpperCase() ==
                            'APPROVED') ...[
                          const SizedBox(height: 7),
                          FilledButton.icon(
                            onPressed: () => borrowerOpen(
                              context,
                              BorrowerTermsPage(api: widget.api, loan: loan),
                            ),
                            icon: const Icon(Icons.fact_check_outlined),
                            label: const Text('Review final loan terms'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

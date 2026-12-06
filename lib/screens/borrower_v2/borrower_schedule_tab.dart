import 'package:flutter/material.dart';

import 'borrower_api.dart';
import 'borrower_widgets.dart';

class BorrowerScheduleTab extends StatefulWidget {
  final BorrowerApi api;
  final int? selectedLoanId;
  const BorrowerScheduleTab({
    super.key,
    required this.api,
    this.selectedLoanId,
  });
  @override
  State<BorrowerScheduleTab> createState() => _BorrowerScheduleTabState();
}

class _BorrowerScheduleTabState extends State<BorrowerScheduleTab> {
  late final Future<List<Map<String, dynamic>>> loansFuture = widget.api
      .loans();
  int? selectedLoan;
  Future<List<Map<String, dynamic>>>? installmentsFuture;
  Future<Map<String, dynamic>>? summaryFuture;

  @override
  void initState() {
    super.initState();
    if (widget.selectedLoanId != null) setLoan(widget.selectedLoanId!);
  }

  void setLoan(int loanId) {
    selectedLoan = loanId;
    installmentsFuture = widget.api.installments(loanId);
    summaryFuture = widget.api.repaymentSummary(loanId);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const BorrowerSection(
        'Repayment schedule',
        subtitle: 'Real installments, remaining amounts, partial payments and overdue',
      ),
      BorrowerAsync<List<Map<String, dynamic>>>(
        future: loansFuture,
        builder: (loans) {
          if (loans.isEmpty) {
            return const BorrowerPanel(child: Text('No loans available.'));
          }
          final available = loans
              .where((x) => borrowerLoanId(x) != null)
              .toList();
          return Column(
            children: [
              DropdownButtonFormField<int>(
                initialValue:
                    available.any((x) => borrowerLoanId(x) == selectedLoan)
                    ? selectedLoan
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Choose my loan',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: [
                  for (final loan in available)
                    DropdownMenuItem(
                      value: borrowerLoanId(loan),
                      child: Text(
                        '${borrowerLabel(loan['loanCode'])} · ${borrowerLabel(loan['status'])}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (id) {
                  if (id != null) setState(() => setLoan(id));
                },
              ),
              const SizedBox(height: 14),
              if (installmentsFuture == null)
                const BorrowerPanel(
                  child: Text('Select a loan to see the repayment schedule.'),
                )
              else ...[
                BorrowerAsync<Map<String, dynamic>>(
                  future: summaryFuture!,
                  builder: (summary) => BorrowerPanel(
                    child: Column(
                      children: [
                        BorrowerDataRow(
                          'Outstanding',
                          borrowerMoney(summary['outstandingBalance']),
                        ),
                        BorrowerDataRow(
                          'Next unpaid installment',
                          borrowerMoney(summary['nextInstallmentRemaining']),
                        ),
                        BorrowerDataRow(
                          'Next unpaid due',
                          borrowerDate(summary['nextDueDate']),
                        ),
                        BorrowerDataRow(
                          'Remaining installments',
                          '${summary['remainingInstallments'] ?? '-'}',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                BorrowerAsync<List<Map<String, dynamic>>>(
                  future: installmentsFuture!,
                  builder: (rows) {
                    if (rows.isEmpty) {
                      return const BorrowerPanel(
                        child: Text(
                          'No installment schedule issued for this loan yet.',
                        ),
                      );
                    }
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    var overdue = 0.0;
                    var dueToday = 0.0;
                    for (final row in rows) {
                      final d = DateTime.tryParse('${row['dueDate'] ?? ''}');
                      final remaining =
                          num.tryParse('${row['remainingAmount'] ?? '0'}')
                              ?.toDouble() ??
                          0;
                      if (d != null && remaining > 0) {
                        if (d.isBefore(today)) {
                          overdue += remaining;
                        } else if (!d.isAfter(today)) {
                          dueToday += remaining;
                        }
                      }
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: BorrowerPanel(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Overdue',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      borrowerMoney(overdue),
                                      style: const TextStyle(
                                        color: Color(0xFFAB3131),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: BorrowerPanel(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Due today',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      borrowerMoney(dueToday),
                                      style: const TextStyle(
                                        color: qcGreen,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        for (final row in rows)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: BorrowerPanel(
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Installment #${row['installmentNumber'] ?? '-'} · ${borrowerDate(row['dueDate'])}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      BorrowerTag(
                                        '${row['status'] ?? 'UPCOMING'}',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  BorrowerDataRow(
                                    'Total due',
                                    borrowerMoney(row['totalDue']),
                                  ),
                                  BorrowerDataRow(
                                    'Paid',
                                    borrowerMoney(row['paidAmount']),
                                  ),
                                  BorrowerDataRow(
                                    'Unpaid amount',
                                    borrowerMoney(row['remainingAmount']),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    ],
  );
}

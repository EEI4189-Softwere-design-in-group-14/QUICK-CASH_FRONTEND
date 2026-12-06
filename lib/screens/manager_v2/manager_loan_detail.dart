import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';
import 'manager_followups_page.dart';

/// Accurate read-only loan details. Does not invent installment rows when the
/// Manager API exposes only next due + final due summaries.
class ManagerLoanDetail extends StatelessWidget {
  final ManagerApi api;
  final Map<String, dynamic> loan;
  final String? borrowerName;
  const ManagerLoanDetail({
    super.key,
    required this.api,
    required this.loan,
    this.borrowerName,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: managerCanvas,
    appBar: AppBar(title: const Text('Loan details')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        mTitle(
          borrowerName ?? mText(loan, 'loanCode'),
          subtitle: '${mText(loan, 'loanCode')} · ${mText(loan, 'status')}',
        ),
        mCard(
          child: Column(
            children: [
              mPair('Requested amount', mMoney(loan['requestedAmount'])),
              mPair('Approved amount', mMoney(loan['approvedAmount'])),
              mPair('Outstanding', mMoney(loan['outstandingBalance'])),
              mPair('Interest rate', loan['interestRate']),
              mPair('Interest amount', mMoney(loan['interestAmount'])),
              mPair('Total repayment', mMoney(loan['totalRepaymentAmount'])),
              mPair('Repayment type', mText(loan, 'repaymentPlanType')),
              mPair('Repayment months', loan['repaymentMonths']),
              mPair('Repayment days', loan['repaymentDays']),
              mPair('Purpose', mText(loan, 'purpose')),
              mPair(
                'Assigned collector',
                mText(loan, 'assignedCollectorName', 'Unassigned'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        mCard(
          child: Column(
            children: [
              mPair('Next unpaid', mMoney(loan['nextDueAmount'])),
              mPair('Next unpaid date', mDate(loan['nextDueDate'])),
              mPair('Final due date', mDate(loan['finalDueDate'])),
              mPair(
                'Overdue installment count',
                loan['overdueInstallmentCount'],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        mCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Full installment schedule',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 7),
              const Text(
                'This Manager API currently supplies next unpaid, overdue count, '
                'and final due date, but not every installment row. '
                'A secured Manager schedule endpoint is required for a full schedule.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => mOpen(
            context,
            ManagerFollowUpsPage(
              api: api,
              loanId: loan['loanId'],
              loanCode: mText(loan, 'loanCode'),
            ),
          ),
          icon: const Icon(Icons.history),
          label: const Text('Collector follow-up history'),
        ),
      ],
    ),
  );
}

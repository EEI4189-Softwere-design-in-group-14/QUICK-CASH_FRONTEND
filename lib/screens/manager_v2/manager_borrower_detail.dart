import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';
import 'manager_loan_detail.dart';
import 'manager_payment_detail.dart';

class ManagerBorrowerDetail extends StatefulWidget {
  final ManagerApi api;
  final Object? borrowerId;
  const ManagerBorrowerDetail({
    super.key,
    required this.api,
    required this.borrowerId,
  });
  @override
  State<ManagerBorrowerDetail> createState() => _ManagerBorrowerDetailState();
}

class _ManagerBorrowerDetailState extends State<ManagerBorrowerDetail> {
  late Future<Map<String, dynamic>> profile;
  late Future<List<Map<String, dynamic>>> loans;
  late Future<List<Map<String, dynamic>>> payments;
  String get id => '${widget.borrowerId}';

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    profile = widget.api.map('/manager/borrowers/$id');
    loans = widget.api.list('/manager/borrowers/$id/loans');
    payments = widget.api.list('/manager/borrowers/$id/payments');
  }

  void reload() => setState(load);

  Widget _loans() => FutureBuilder<List<Map<String, dynamic>>>(
    future: loans,
    builder: (context, snap) {
      if (!snap.hasData && !snap.hasError) return mWait();
      if (snap.hasError) return mFailure(snap.error!, reload);
      if (snap.data!.isEmpty) {
        return mEmpty('No loans recorded for this borrower.');
      }
      return Column(
        children: snap.data!
            .map(
              (loan) => mCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${mText(loan, 'loanCode')} · ${mText(loan, 'status')}',
                  ),
                  subtitle: Text(
                    'Outstanding ${mMoney(loan['outstandingBalance'])}\n'
                    'Next unpaid ${mMoney(loan['nextDueAmount'])} (${mDate(loan['nextDueDate'])})\n'
                    'Final due: ${mDate(loan['finalDueDate'])}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => mOpen(
                    context,
                    ManagerLoanDetail(
                      api: widget.api,
                      loan: loan,
                      borrowerName: null,
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      );
    },
  );

  Widget _payments() => FutureBuilder<List<Map<String, dynamic>>>(
    future: payments,
    builder: (context, snap) {
      if (!snap.hasData && !snap.hasError) return mWait();
      if (snap.hasError) return mFailure(snap.error!, reload);
      if (snap.data!.isEmpty) return mEmpty('No payment history.');
      return Column(
        children: snap.data!
            .map(
              (p) => mCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${mMoney(p['amount'])} · ${mText(p, 'collector')}',
                  ),
                  subtitle: Text(
                    '${mDate(p['paymentDate'])} · ${mText(p, 'paymentCode')}',
                  ),
                  trailing: const Icon(Icons.receipt_long),
                  onTap: () => mOpen(
                    context,
                    ManagerPaymentDetail(api: widget.api, payment: p),
                  ),
                ),
              ),
            )
            .toList(),
      );
    },
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: managerCanvas,
    appBar: AppBar(
      title: const Text('Borrower profile'),
      actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: reload)],
    ),
    body: FutureBuilder<Map<String, dynamic>>(
      future: profile,
      builder: (context, snap) {
        if (!snap.hasData && !snap.hasError) return mWait();
        if (snap.hasError) return Center(child: mFailure(snap.error!, reload));
        final p = snap.data!;
        return ListView(
          padding: const EdgeInsets.all(15),
          children: [
            mTitle(
              mText(p, 'fullName'),
              subtitle: 'Borrower ${mText(p, 'borrowerCode')}',
            ),
            mCard(
              child: Column(
                children: [
                  mPair('Status', mText(p, 'status')),
                  mPair('Phone', mText(p, 'phone')),
                  mPair('NIC', mMask('${p['nic'] ?? ''}')),
                  mPair('Email', mText(p, 'email')),
                  mPair('Address', mText(p, 'address')),
                  mPair(
                    'Collector',
                    mText(p, 'assignedCollectorName', 'Unassigned'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            mCard(
              child: Column(
                children: [
                  mPair('Outstanding total', mMoney(p['outstandingBalance'])),
                  mPair('Next unpaid amount', mMoney(p['nextDueAmount'])),
                  mPair('Next due date', mDate(p['nextDueDate'])),
                  mPair('Missed installments', p['overdueInstallmentCount']),
                ],
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Next unpaid is NOT the same as total overdue or total due.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 15),
            mTitle('Loans & repayment terms'),
            _loans(),
            const SizedBox(height: 13),
            mTitle('Payment history & receipts'),
            _payments(),
          ],
        );
      },
    ),
  );
}

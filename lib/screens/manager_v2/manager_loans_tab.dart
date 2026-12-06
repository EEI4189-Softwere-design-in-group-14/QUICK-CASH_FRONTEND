import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';
import 'manager_loan_review.dart';
import 'manager_loan_detail.dart';
import 'manager_ready_disburse_page.dart';

class ManagerLoansTab extends StatefulWidget {
  final ManagerApi api;
  const ManagerLoansTab({super.key, required this.api});
  @override
  State<ManagerLoansTab> createState() => _ManagerLoansTabState();
}

class _ManagerLoansTabState extends State<ManagerLoansTab> {
  final search = TextEditingController();
  String status = 'PENDING';
  late Future<List<Map<String, dynamic>>> pending;
  late Future<List<Map<String, dynamic>>> approved;
  late Future<List<Map<String, dynamic>>> active;
  late Future<List<Map<String, dynamic>>> borrowers;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void load() {
    pending = widget.api.list('/manager/loans/pending');
    approved = widget.api.list('/manager/loans/approved');
    active = widget.api.list('/manager/reports/active-loans');
    borrowers = widget.api.list('/manager/borrowers');
  }

  void refresh() => setState(load);

  @override
  Widget build(BuildContext context) {
    final selected = switch (status) {
      'PENDING' => pending,
      'APPROVED' => approved,
      _ => active,
    };
    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        mTitle('Loans', subtitle: 'Select a borrower and loan — no manual IDs'),
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Name, phone, NIC, loan code',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final s in ['PENDING', 'APPROVED', 'ACTIVE'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: ChoiceChip(
                    label: Text(s, style: const TextStyle(fontSize: 10)),
                    selected: s == status,
                    onSelected: (_) => setState(() {
                      status = s;
                    }),
                  ),
                ),
              ),
          ],
        ),
        if (status == 'APPROVED')
          OutlinedButton.icon(
            icon: const Icon(Icons.lock_outline),
            label: const Text('OTP disbursement queue'),
            onPressed: () =>
                mOpen(context, ManagerReadyDisbursePage(api: widget.api)),
          ),
        const SizedBox(height: 9),
        FutureBuilder<List<dynamic>>(
          future: Future.wait<dynamic>([selected, borrowers]),
          builder: (context, snapshot) {
            if (!snapshot.hasData && !snapshot.hasError) return mWait();
            if (snapshot.hasError) return mFailure(snapshot.error!, refresh);
            final loans = snapshot.data![0] as List<Map<String, dynamic>>;
            final people = snapshot.data![1] as List<Map<String, dynamic>>;
            Map<String, dynamic>? personFor(Map<String, dynamic> loan) {
              for (final p in people) {
                if ('${p['borrowerId']}' == '${loan['borrowerId']}' ||
                    '${p['borrowerCode']}' == '${loan['borrowerCode']}') {
                  return p;
                }
              }
              return null;
            }

            final query = search.text.trim().toLowerCase();
            final filtered = loans.where((loan) {
              if (query.isEmpty) return true;
              final p = personFor(loan);
              final hay =
                  '${loan['loanCode']} ${loan['borrowerCode']} '
                          '${p?['fullName']} ${p?['phone']} ${p?['nic']}'
                      .toLowerCase();
              return hay.contains(query);
            }).toList();
            if (filtered.isEmpty) return mEmpty('No matching $status loans.');
            return Column(
              children: filtered.map((loan) {
                final p = personFor(loan);
                final name =
                    p?['fullName']?.toString() ?? mText(loan, 'borrowerCode');
                return mCard(
                  child: InkWell(
                    onTap: () async {
                      if (status == 'PENDING') {
                        await mOpen(
                          context,
                          ManagerLoanReview(
                            api: widget.api,
                            loan: loan,
                            borrowerName: name,
                          ),
                        );
                      } else if (status == 'APPROVED') {
                        await mOpen(
                          context,
                          ManagerReadyDisbursePage(api: widget.api),
                        );
                      } else {
                        await mOpen(
                          context,
                          ManagerLoanDetail(
                            api: widget.api,
                            loan: loan,
                            borrowerName: name,
                          ),
                        );
                      }
                      if (mounted) refresh();
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            mStatus(status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${mText(loan, 'loanCode')} · ${mText(loan, 'purpose', 'Loan application')}',
                        ),
                        if (p != null)
                          Text(
                            'NIC ${mMask('${p['nic'] ?? ''}')} · '
                            'Phone ${mMask('${p['phone'] ?? ''}')}',
                          ),
                        const SizedBox(height: 6),
                        mPair(
                          'Amount',
                          mMoney(
                            loan['approvedAmount'] ?? loan['requestedAmount'],
                          ),
                        ),
                        if (status == 'ACTIVE') ...[
                          mPair(
                            'Outstanding',
                            mMoney(loan['outstandingBalance']),
                          ),
                        ],
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            status == 'PENDING'
                                ? 'Review terms'
                                : status == 'APPROVED'
                                ? 'Disburse with OTP'
                                : 'View details',
                            style: const TextStyle(
                              color: managerGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

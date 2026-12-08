import 'package:flutter/material.dart';

import '../loan_disbursement_screen.dart';
import 'manager_api.dart';
import 'manager_kit.dart';

class ManagerReadyDisbursePage extends StatefulWidget {
  final ManagerApi api;
  const ManagerReadyDisbursePage({super.key, required this.api});
  @override
  State<ManagerReadyDisbursePage> createState() =>
      _ManagerReadyDisbursePageState();
}

class _ManagerReadyDisbursePageState extends State<ManagerReadyDisbursePage> {
  late Future<List<Map<String, dynamic>>> loans;
  late Future<List<Map<String, dynamic>>> borrowers;
  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    loans = widget.api.list('/manager/loans/approved');
    borrowers = widget.api.list('/manager/borrowers');
  }

  void refresh() => setState(load);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: managerCanvas,
    appBar: AppBar(
      title: const Text('Ready to disburse'),
      actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: refresh),
      ],
    ),
    body: FutureBuilder<List<dynamic>>(
      future: Future.wait<dynamic>([loans, borrowers]),
      builder: (context, snapshot) {
        if (!snapshot.hasData && !snapshot.hasError) return mWait();
        if (snapshot.hasError) {
          return Center(child: mFailure(snapshot.error!, refresh));
        }
        final records = snapshot.data![0] as List<Map<String, dynamic>>;
        final people = snapshot.data![1] as List<Map<String, dynamic>>;
        if (records.isEmpty) return mEmpty('No approved loans ready for OTP.');
        return ListView(
          padding: const EdgeInsets.all(15),
          children: [
            mTitle(
              'Approved applications',
              subtitle: 'Select the correct borrower, then OTP',
            ),
            ...records.map((loan) {
              Map<String, dynamic>? borrower;
              for (final p in people) {
                if ('${p['borrowerCode']}' == '${loan['borrowerCode']}') {
                  borrower = p;
                  break;
                }
              }
              final id = int.tryParse('${loan['loanId']}');
              final code = mText(loan, 'loanCode', '');
              return mCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      borrower?['fullName']?.toString() ??
                          mText(loan, 'borrowerCode'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    Text('$code · NIC ${mMask('${borrower?['nic'] ?? ''}')}'),
                    mPair('Approved amount', mMoney(loan['approvedAmount'])),
                    FilledButton.icon(
                      icon: const Icon(Icons.lock_outline),
                      label: const Text('Continue to OTP disbursement'),
                      onPressed: id == null || code.isEmpty
                          ? null
                          : () async {
                              await mOpen(
                                context,
                                LoanDisbursementScreen(
                                  token: widget.api.token,
                                  loanId: id,
                                  loanCode: code,
                                  borrowerName:
                                      borrower?['fullName']?.toString() ??
                                      mText(loan, 'borrowerCode'),
                                  approvedAmount:
                                      '${loan['approvedAmount'] ?? ''}',
                                ),
                              );
                              if (mounted) refresh();
                            },
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    ),
  );
}

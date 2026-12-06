import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';

class ManagerOverduePage extends StatefulWidget {
  final ManagerApi api;
  const ManagerOverduePage({super.key, required this.api});
  @override
  State<ManagerOverduePage> createState() => _ManagerOverduePageState();
}

class _ManagerOverduePageState extends State<ManagerOverduePage> {
  late Future<Map<String, dynamic>> summary;
  late Future<List<Map<String, dynamic>>> installments;
  final search = TextEditingController();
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
    summary = widget.api.map('/manager/overdue/summary');
    installments = widget.api.list('/manager/overdue/installments');
  }

  void refresh() => setState(load);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: managerCanvas,
    appBar: AppBar(
      title: const Text('Overdue collections'),
      actions: [
        IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(15),
      children: [
        mTitle(
          'Overdue & aging',
          subtitle: 'Late installment records from Manager API',
        ),
        FutureBuilder<Map<String, dynamic>>(
          future: summary,
          builder: (context, snap) {
            if (!snap.hasData && !snap.hasError) return mWait();
            if (snap.hasError) return mFailure(snap.error!, refresh);
            final d = snap.data!;
            return mCard(
              child: Column(
                children: [
                  mPair('Overdue amount', mMoney(d['totalOverdueAmount'])),
                  mPair('Overdue loans', d['overdueLoanCount']),
                  mPair('Overdue installments', d['overdueInstallmentCount']),
                  mPair(
                    '1–7 days',
                    '${d['days1To7Count']} · ${mMoney(d['days1To7Amount'])}',
                  ),
                  mPair(
                    '8–30 days',
                    '${d['days8To30Count']} · ${mMoney(d['days8To30Amount'])}',
                  ),
                  mPair(
                    '31+ days',
                    '${d['days31PlusCount']} · ${mMoney(d['days31PlusAmount'])}',
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Borrower / phone / collector / loan code',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: installments,
          builder: (context, snap) {
            if (!snap.hasData && !snap.hasError) return mWait();
            if (snap.hasError) return mFailure(snap.error!, refresh);
            final q = search.text.trim().toLowerCase();
            final results = snap.data!
                .where(
                  (row) =>
                      '${row['borrowerName']} ${row['borrowerPhone']} '
                              '${row['collectorName']} ${row['loanCode']}'
                          .toLowerCase()
                          .contains(q),
                )
                .toList();
            if (results.isEmpty) {
              return mEmpty('No overdue installments match.');
            }
            return Column(
              children: results
                  .map(
                    (row) => mCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mText(row, 'borrowerName'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '${mText(row, 'loanCode')} · Collector ${mText(row, 'collectorName', 'Unassigned')}',
                          ),
                          mPair('Due date', mDate(row['dueDate'])),
                          mPair('Days late', row['daysOverdue']),
                          mPair('Aging', mText(row, 'agingBucket')),
                          mPair(
                            'Remaining overdue',
                            mMoney(row['remainingAmount']),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    ),
  );
}

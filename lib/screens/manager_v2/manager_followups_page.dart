import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';

class ManagerFollowUpsPage extends StatefulWidget {
  final ManagerApi api;
  final Object? loanId;
  final String loanCode;
  const ManagerFollowUpsPage({
    super.key,
    required this.api,
    required this.loanId,
    required this.loanCode,
  });
  @override
  State<ManagerFollowUpsPage> createState() => _ManagerFollowUpsPageState();
}

class _ManagerFollowUpsPageState extends State<ManagerFollowUpsPage> {
  late Future<List<Map<String, dynamic>>> rows;
  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    rows = widget.api.list('/manager/loans/${widget.loanId}/follow-ups');
  }

  void refresh() => setState(load);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: managerCanvas,
    appBar: AppBar(
      title: const Text('Loan follow-ups'),
      actions: [
        IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(15),
      children: [
        mTitle(
          widget.loanCode,
          subtitle: 'Collector visit and call follow-up history',
        ),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: rows,
          builder: (context, snap) {
            if (!snap.hasData && !snap.hasError) return mWait();
            if (snap.hasError) return mFailure(snap.error!, refresh);
            if (snap.data!.isEmpty) return mEmpty('No follow-up history.');
            return Column(
              children: snap.data!
                  .map(
                    (r) => mCard(
                      child: Column(
                        children: [
                          mPair('Collector', mText(r, 'collectorName')),
                          mPair('Outcome', mText(r, 'outcome')),
                          mPair('Note', mText(r, 'note')),
                          mPair('Next follow-up', mDate(r['nextFollowUpDate'])),
                          mPair('Recorded', mDate(r['createdAt'])),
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

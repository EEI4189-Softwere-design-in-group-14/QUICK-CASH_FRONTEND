import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';

class ManagerSmsPage extends StatefulWidget {
  final ManagerApi api;
  const ManagerSmsPage({super.key, required this.api});
  @override
  State<ManagerSmsPage> createState() => _ManagerSmsPageState();
}

class _ManagerSmsPageState extends State<ManagerSmsPage> {
  String status = 'ALL';
  int page = 0;
  late Future<Map<String, dynamic>> data;

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    final filter = status == 'ALL' ? '' : '&status=$status';
    data = widget.api.map(
      '/manager/sms-notifications?page=$page&size=20$filter',
    );
  }

  void refresh() => setState(load);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: managerCanvas,
    appBar: AppBar(
      title: const Text('SMS notification monitor'),
      actions: [
        IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(15),
      children: [
        mTitle(
          'Payment messages',
          subtitle: 'Read-only dispatch and delivery history',
        ),
        Wrap(
          spacing: 6,
          children: [
            for (final s in ['ALL', 'PENDING', 'PROCESSING', 'SENT', 'FAILED'])
              ChoiceChip(
                label: Text(s),
                selected: status == s,
                onSelected: (_) => setState(() {
                  status = s;
                  page = 0;
                  load();
                }),
              ),
          ],
        ),
        const SizedBox(height: 10),
        FutureBuilder<Map<String, dynamic>>(
          future: data,
          builder: (context, snap) {
            if (!snap.hasData && !snap.hasError) return mWait();
            if (snap.hasError) return mFailure(snap.error!, refresh);
            final result = snap.data!;
            final content = result['content'];
            final records = content is List
                ? content
                      .whereType<Map>()
                      .map((e) => Map<String, dynamic>.from(e))
                      .toList()
                : <Map<String, dynamic>>[];
            final totalPages = int.tryParse('${result['totalPages']}') ?? 1;
            return Column(
              children: [
                if (records.isEmpty)
                  mEmpty('No SMS notifications for this filter.'),
                ...records.map(
                  (s) => mCard(
                    child: Column(
                      children: [
                        mPair('Status', mText(s, 'status')),
                        mPair('Payment', mText(s, 'paymentCode')),
                        mPair('Loan', mText(s, 'loanCode')),
                        mPair('Payment amount', mMoney(s['paymentAmount'])),
                        mPair('Attempts', s['attemptCount']),
                        mPair('Created', mDate(s['createdAt'])),
                        mPair('Last error', mText(s, 'lastError', 'None')),
                      ],
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: page == 0
                          ? null
                          : () => setState(() {
                              page--;
                              load();
                            }),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text('Page ${page + 1} / $totalPages'),
                    IconButton(
                      onPressed: page + 1 >= totalPages
                          ? null
                          : () => setState(() {
                              page++;
                              load();
                            }),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

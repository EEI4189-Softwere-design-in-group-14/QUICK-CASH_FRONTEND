import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';

class ManagerCollectorsPage extends StatefulWidget {
  final ManagerApi api;
  const ManagerCollectorsPage({super.key, required this.api});
  @override
  State<ManagerCollectorsPage> createState() => _ManagerCollectorsPageState();
}

class _ManagerCollectorsPageState extends State<ManagerCollectorsPage> {
  late Future<List<Map<String, dynamic>>> available;
  late Future<List<Map<String, dynamic>>> performance;
  DateTime date = DateTime.now();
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
    available = widget.api.list('/manager/collectors/available');
    performance = widget.api.list(
      '/manager/collectors/performance?date=${mDate(date.toIso8601String())}',
    );
  }

  void reload() => setState(load);

  Future<void> chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      setState(() {
        date = picked;
        load();
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: managerCanvas,
    appBar: AppBar(
      title: const Text('Collector performance'),
      actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: reload)],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        mTitle(
          'Field collectors',
          subtitle: 'Workload and collections — read only',
        ),
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            labelText: 'Search collector name or staff code',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: chooseDate,
          icon: const Icon(Icons.date_range),
          label: Text('Performance date: ${mDate(date.toIso8601String())}'),
        ),
        const SizedBox(height: 8),
        FutureBuilder<List<dynamic>>(
          future: Future.wait<dynamic>([available, performance]),
          builder: (context, snap) {
            if (!snap.hasData && !snap.hasError) return mWait();
            if (snap.hasError) return mFailure(snap.error!, reload);
            final staff = snap.data![0] as List<Map<String, dynamic>>;
            final results = snap.data![1] as List<Map<String, dynamic>>;
            // Performance includes collectors not currently available for new work.
            final byId = <String, Map<String, dynamic>>{};
            for (final record in results) {
              byId['${record['collectorUserId']}'] = record;
            }
            for (final collector in staff) {
              final id = '${collector['userId']}';
              byId.putIfAbsent(
                id,
                () => {
                  'collectorUserId': collector['userId'],
                  'collectorName': collector['fullName'],
                  'collectorStatus': collector['status'],
                },
              );
            }
            final q = search.text.trim().toLowerCase();
            final visible = byId.values
                .where(
                  (c) => '${c['collectorName']} ${c['collectorUserId']}'
                      .toLowerCase()
                      .contains(q),
                )
                .toList();
            if (visible.isEmpty) return mEmpty('No collector results.');
            return Column(
              children: visible
                  .map(
                    (c) => mCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  mText(c, 'collectorName'),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              mStatus(mText(c, 'collectorStatus')),
                            ],
                          ),
                          const SizedBox(height: 7),
                          mPair(
                            'Assigned active loans',
                            c['assignedActiveLoans'],
                          ),
                          mPair('Payments recorded', c['paymentCount']),
                          mPair('Online payments', c['onlinePaymentCount']),
                          mPair('Offline payments', c['offlinePaymentCount']),
                          mPair('Total collected', mMoney(c['totalCollected'])),
                          mPair(
                            'Online collected',
                            mMoney(c['onlineCollected']),
                          ),
                          mPair(
                            'Offline collected',
                            mMoney(c['offlineCollected']),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 12),
        const Text(
          'Only OWNER/Admin can create, suspend or reset staff accounts.',
          style: TextStyle(color: Colors.black54),
        ),
      ],
    ),
  );
}

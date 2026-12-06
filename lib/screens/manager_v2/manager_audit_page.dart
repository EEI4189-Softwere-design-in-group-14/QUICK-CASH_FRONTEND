import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';

class ManagerAuditPage extends StatefulWidget {
  final ManagerApi api;
  const ManagerAuditPage({super.key, required this.api});
  @override
  State<ManagerAuditPage> createState() => _ManagerAuditPageState();
}

class _ManagerAuditPageState extends State<ManagerAuditPage> {
  late Future<List<Map<String, dynamic>>> records;
  final search = TextEditingController();
  @override
  void initState() {
    super.initState();
    records = widget.api.list('/manager/audit-logs');
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void reload() => setState(() {
    records = widget.api.list('/manager/audit-logs');
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: managerCanvas,
    appBar: AppBar(
      title: const Text('Security audit'),
      actions: [IconButton(onPressed: reload, icon: const Icon(Icons.refresh))],
    ),
    body: ListView(
      padding: const EdgeInsets.all(15),
      children: [
        mTitle('Audit history', subtitle: 'Who changed which records and when'),
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Actor, action, entity',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: records,
          builder: (context, snap) {
            if (!snap.hasData && !snap.hasError) return mWait();
            if (snap.hasError) return mFailure(snap.error!, reload);
            final q = search.text.trim().toLowerCase();
            final data = snap.data!
                .where((r) => '$r'.toLowerCase().contains(q))
                .toList();
            if (data.isEmpty) return mEmpty('No matching audit activity.');
            return Column(
              children: data
                  .map(
                    (r) => mCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mText(
                              r,
                              'action',
                              mText(r, 'actionType', 'Activity'),
                            ),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          for (final e in r.entries)
                            if (e.key != 'action' && e.key != 'actionType')
                              mPair(e.key, e.value),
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

import 'package:flutter/material.dart';

import 'admin_api.dart';
import 'admin_widgets.dart';

class AdminAuditPage extends StatefulWidget {
  final AdminApi api;
  const AdminAuditPage({super.key, required this.api});
  @override
  State<AdminAuditPage> createState() => _AdminAuditPageState();
}

class _AdminAuditPageState extends State<AdminAuditPage> {
  late Future<List<Map<String, dynamic>>> _events = widget.api.list(
    '/manager/audit-logs',
  );
  String _query = '';
  String _type = 'ALL';

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      qcPageTitle(
        'Security audit',
        'Who made changes, when, and to which record',
      ),
      TextField(
        onChanged: (value) => setState(() => _query = value),
        decoration: const InputDecoration(
          labelText: 'Search actor, action or reference',
          prefixIcon: Icon(Icons.search),
        ),
      ),
      const SizedBox(height: 11),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final kind in const ['ALL', 'USER', 'LOAN', 'PAYMENT'])
              Padding(
                padding: const EdgeInsets.only(right: 7),
                child: ChoiceChip(
                  label: Text(kind),
                  selected: _type == kind,
                  onSelected: (_) => setState(() => _type = kind),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      qcLoad(
        _events,
        (events) {
          final visible =
              events.where((event) {
                final haystack = [
                  event['action'],
                  event['actorEmail'],
                  event['referenceCode'],
                  event['description'],
                ].join(' ').toLowerCase();
                final matches =
                    _query.trim().isEmpty ||
                    haystack.contains(_query.toLowerCase().trim());
                final matchesType =
                    _type == 'ALL' ||
                    '${event['entityType']}'.toUpperCase() == _type;
                return matches && matchesType;
              }).toList()..sort(
                (a, b) => '${b['createdAt']}'.compareTo('${a['createdAt']}'),
              );
          if (visible.isEmpty) return qcEmpty('No matching audit events.');
          return Column(
            children: visible
                .map(
                  (event) => qcCard(
                    InkWell(
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(qcText(event['action'])),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              qcDataRow('Actor', event['actorEmail']),
                              qcDataRow('Role', event['actorRole']),
                              qcDataRow('Time', event['createdAt']),
                              qcDataRow('Entity', event['entityType']),
                              qcDataRow('Reference', event['referenceCode']),
                              qcDataRow('Detail', event['description']),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.fact_check_outlined, color: qcGreen),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  qcText(event['action']).replaceAll('_', ' '),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  qcText(event['actorEmail']),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: qcMuted,
                                  ),
                                ),
                                Text(
                                  qcDate(event['createdAt']),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: qcMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          );
        },
        retry: () =>
            setState(() => _events = widget.api.list('/manager/audit-logs')),
      ),
    ],
  );
}

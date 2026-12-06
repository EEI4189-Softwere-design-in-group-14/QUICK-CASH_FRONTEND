import 'package:flutter/material.dart';

import 'admin_api.dart';
import 'admin_widgets.dart';

/// Shows genuine audit records filtered to one known staff email.
class AdminStaffActivityPage extends StatefulWidget {
  final AdminApi api;
  final String staffName;
  final String email;

  const AdminStaffActivityPage({
    super.key,
    required this.api,
    required this.staffName,
    required this.email,
  });

  @override
  State<AdminStaffActivityPage> createState() => _AdminStaffActivityPageState();
}

class _AdminStaffActivityPageState extends State<AdminStaffActivityPage> {
  late Future<List<Map<String, dynamic>>> _events = widget.api.list(
    '/manager/audit-logs',
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: qcBackground,
    appBar: AppBar(title: const Text('Staff activity')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        qcPageTitle(widget.staffName, 'Recorded actions by ${widget.email}'),
        qcLoad(
          _events,
          (records) {
            final matches =
                records
                    .where(
                      (record) =>
                          qcText(
                            record['actorEmail'],
                            fallback: '',
                          ).toLowerCase() ==
                          widget.email.toLowerCase(),
                    )
                    .toList()
                  ..sort(
                    (a, b) =>
                        '${b['createdAt']}'.compareTo('${a['createdAt']}'),
                  );
            if (matches.isEmpty) {
              return qcEmpty('No matching recorded actions.');
            }
            return Column(
              children: matches
                  .map(
                    (event) => qcCard(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            qcText(event['action']).replaceAll('_', ' '),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          qcDataRow('When', qcDate(event['createdAt'])),
                          qcDataRow('Reference', event['referenceCode']),
                          qcDataRow('Result/details', event['description']),
                        ],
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
    ),
  );
}

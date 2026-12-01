import 'package:flutter/material.dart';

import '../core/api_client.dart';

class OwnerAuditLogsScreen extends StatefulWidget {
  final String token;

  const OwnerAuditLogsScreen({super.key, required this.token});

  @override
  State<OwnerAuditLogsScreen> createState() => _OwnerAuditLogsScreenState();
}

class _OwnerAuditLogsScreenState extends State<OwnerAuditLogsScreen> {
  final ApiClient _api = ApiClient();

  late Future<dynamic> _logs;

  @override
  void initState() {
    super.initState();
    _logs = _loadLogs();
  }

  Future<dynamic> _loadLogs() {
    return _api.request('GET', '/manager/audit-logs', token: widget.token);
  }

  void _refresh() {
    setState(() {
      _logs = _loadLogs();
    });
  }

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit Logs'),
        actions: [
          IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
        ],
      ),

      body: FutureBuilder<dynamic>(
        future: _logs,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _refresh,
                child: Text(
                  '${snapshot.error}\nTap to retry',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final data = snapshot.data;

          if (data is! List) {
            return const Center(child: Text('Invalid audit log response.'));
          }

          final logs = data.whereType<Map>().toList();

          if (logs.isEmpty) {
            return const Center(child: Text('No audit logs found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${log['action'] ?? '-'}'.replaceAll('_', ' '),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF087F5B),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text('User: ${log['actorEmail'] ?? '-'}'),
                      Text('Role: ${log['actorRole'] ?? '-'}'),
                      Text('Entity: ${log['entityType'] ?? '-'}'),
                      Text('Date: ${log['createdAt'] ?? '-'}'),

                      const SizedBox(height: 8),

                      Text('${log['description'] ?? '-'}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

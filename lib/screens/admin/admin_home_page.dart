import 'package:flutter/material.dart';

import 'admin_api.dart';
import 'admin_widgets.dart';

class AdminHomePage extends StatefulWidget {
  final AdminApi api;
  final VoidCallback onOpenStaff;
  const AdminHomePage({
    super.key,
    required this.api,
    required this.onOpenStaff,
  });

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  late final Future<_Overview> _overview = _load();

  Future<_Overview> _load() async {
    final values = await Future.wait<dynamic>([
      widget.api.map('/manager/dashboard'),
      widget.api.list('/owner/managers'),
      widget.api.list('/manager/collectors/available'),
    ]);
    return _Overview(
      values[0] as Map<String, dynamic>,
      values[1] as List<Map<String, dynamic>>,
      values[2] as List<Map<String, dynamic>>,
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      qcPageTitle(
        'System overview',
        'OWNER · Staff management and read-only loan summary',
      ),
      qcLoad(_overview, (data) {
        final active = data.managers
            .where((m) => '${m['status']}'.toUpperCase() == 'ACTIVE')
            .length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            qcCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Outstanding Portfolio',
                    style: TextStyle(color: qcMuted),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    qcMoney(data.dashboard['totalOutstanding']),
                    style: const TextStyle(
                      color: qcGreen,
                      fontWeight: FontWeight.w800,
                      fontSize: 26,
                    ),
                  ),
                  const SizedBox(height: 12),
                  qcDataRow(
                    'Total collected',
                    qcMoney(data.dashboard['totalCollected']),
                  ),
                  qcDataRow(
                    'Total disbursed',
                    qcMoney(data.dashboard['totalDisbursed']),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: qcStat(
                    'Managers',
                    '${data.managers.length}',
                    Icons.supervisor_account_outlined,
                  ),
                ),
                Expanded(
                  child: qcStat(
                    'Active managers',
                    '$active',
                    Icons.verified_user_outlined,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: qcStat(
                    'Active collectors',
                    '${data.collectors.length}',
                    Icons.local_shipping_outlined,
                  ),
                ),
                Expanded(
                  child: qcStat(
                    'Borrowers',
                    '${data.dashboard['totalBorrowers'] ?? '-'}',
                    Icons.groups_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            qcCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Quick actions',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: widget.onOpenStaff,
                    icon: const Icon(Icons.manage_accounts),
                    label: const Text('Manage staff accounts'),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    ],
  );
}

class _Overview {
  final Map<String, dynamic> dashboard;
  final List<Map<String, dynamic>> managers;
  final List<Map<String, dynamic>> collectors;
  const _Overview(this.dashboard, this.managers, this.collectors);
}

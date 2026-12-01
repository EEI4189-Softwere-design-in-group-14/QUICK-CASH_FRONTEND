import 'package:flutter/material.dart';

import 'manager_reports_screen.dart';
import 'owner_manager_management_screen.dart';
import 'owner_audit_logs_screen.dart';

class OwnerDashboardSection extends StatelessWidget {
  final String token;
  final Map<String, dynamic> data;
  final VoidCallback onRefresh;

  const OwnerDashboardSection({
    super.key,
    required this.token,
    required this.data,
    required this.onRefresh,
  });

  static const Color primaryGreen = Color(0xFF087F5B);

  String _money(dynamic value) {
    final amount = num.tryParse('$value');

    return amount == null ? 'LKR -' : 'LKR ${amount.toStringAsFixed(2)}';
  }

  Widget _metric(String title, String value, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: primaryGreen),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: primaryGreen,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Admin Dashboard',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'QuickCash System Administration',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        const Text(
          'System Overview',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: primaryGreen,
          ),
        ),

        _metric(
          'Total Borrowers',
          '${data['totalBorrowers'] ?? '-'}',
          Icons.people_outline,
        ),

        _metric(
          'Total Loans',
          '${data['totalLoans'] ?? '-'}',
          Icons.assignment_outlined,
        ),

        _metric(
          'Active Loans',
          '${data['activeLoans'] ?? '-'}',
          Icons.account_balance,
        ),

        _metric(
          'Completed Loans',
          '${data['completedLoans'] ?? '-'}',
          Icons.check_circle_outline,
        ),

        _metric(
          'Total Disbursed',
          _money(data['totalDisbursed']),
          Icons.payments_outlined,
        ),

        _metric(
          'Total Collected',
          _money(data['totalCollected']),
          Icons.receipt_long,
        ),

        _metric(
          'Outstanding Balance',
          _money(data['totalOutstanding']),
          Icons.account_balance_wallet_outlined,
        ),

        const SizedBox(height: 20),

        const Text(
          'Administration',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: primaryGreen,
          ),
        ),

        const SizedBox(height: 12),

        ElevatedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => OwnerManagerManagementScreen(token: token),
              ),
            );
          },
          icon: const Icon(Icons.manage_accounts),
          label: const Text('Manage Manager Accounts'),
        ),

        const SizedBox(height: 10),

        ElevatedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ManagerReportsScreen(token: token),
              ),
            );
          },
          icon: const Icon(Icons.bar_chart),
          label: const Text('System Reports'),
        ),

        const SizedBox(height: 10),

        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => OwnerAuditLogsScreen(token: token),
              ),
            );
          },
          icon: const Icon(Icons.history),
          label: const Text('View Audit Logs'),
        ),
      ],
    );
  }
}

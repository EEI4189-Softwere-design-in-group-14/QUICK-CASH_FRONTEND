import 'package:flutter/material.dart';

import '../manager_reconciliation_screen.dart';
import 'manager_api.dart';
import 'manager_kit.dart';
import 'manager_payments_page.dart';
import 'manager_overdue_page.dart';
import 'manager_collectors_page.dart';
import 'manager_sms_page.dart';
import 'manager_audit_page.dart';

class ManagerReportsTab extends StatelessWidget {
  final ManagerApi api;
  const ManagerReportsTab({super.key, required this.api});

  Widget link(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Widget page,
  ) => mCard(
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: managerMint,
        child: Icon(icon, color: managerGreen),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => mOpen(context, page),
    ),
  );

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(15),
    children: [
      mTitle(
        'Reports & monitoring',
        subtitle: 'Find records by borrower, collector and payment date',
      ),
      link(
        context,
        'Payments & receipts',
        'Borrower name, collector, amount, date, receipt',
        Icons.receipt_long_outlined,
        ManagerPaymentsPage(api: api),
      ),
      link(
        context,
        'Overdue and aging',
        'Late installments, days overdue, total outstanding',
        Icons.warning_amber_outlined,
        ManagerOverduePage(api: api),
      ),
      link(
        context,
        'Collector performance',
        'Online / offline collections and assignments',
        Icons.people_outline,
        ManagerCollectorsPage(api: api),
      ),
      link(
        context,
        'Bank reconciliation',
        'System collections vs bank deposits',
        Icons.account_balance_outlined,
        ManagerReconciliationScreen(token: api.token),
      ),
      link(
        context,
        'SMS notification monitor',
        'Pending, sent and failed payment notifications',
        Icons.sms_outlined,
        ManagerSmsPage(api: api),
      ),
      link(
        context,
        'Audit history',
        'Review recorded actions (read only)',
        Icons.fact_check_outlined,
        ManagerAuditPage(api: api),
      ),
      const SizedBox(height: 9),
      mCard(
        child: const Text(
          'Staff account creation, suspension, password reset, '
          'penalty editing, loan cancellation and KYC administration are not '
          'Manager functions in this UI.',
        ),
      ),
    ],
  );
}

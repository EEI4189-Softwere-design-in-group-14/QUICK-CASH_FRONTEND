import 'package:flutter/material.dart';

import 'admin_widgets.dart';
import 'admin_staff_password_reset_page.dart';

class AdminCollectorDetailPage extends StatelessWidget {
  final Map<String, dynamic> collector;
  const AdminCollectorDetailPage({super.key, required this.collector});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Collector profile')),
    backgroundColor: qcBackground,
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        qcCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                qcText(collector['fullName']),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              qcDataRow('Role', 'COLLECTOR'),
              qcDataRow('Status', collector['status']),
              qcDataRow('Contact', 'Not included in current Collector API'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AdminStaffPasswordResetPage(
                staffName: qcText(collector['fullName']),
                role: 'COLLECTOR',
                email: qcText(
                  collector['email'],
                  fallback: 'Not supplied by current API',
                ),
              ),
            ),
          ),
          icon: const Icon(Icons.lock_reset_outlined),
          label: const Text('Password reset options'),
        ),
        const SizedBox(height: 12),
        qcUnavailable(
          'Suspend / Reactivate',
          'Admin-only Collector account status API is required. No change is submitted.',
          Icons.person_off_outlined,
        ),
        qcUnavailable(
          'Complaints and investigation',
          'Complaint records and case decisions will require a protected API.',
          Icons.report_problem_outlined,
        ),
        qcUnavailable(
          'Reassign active borrowers',
          'After staff suspension, Manager must review and reassign affected loans.',
          Icons.swap_horiz_outlined,
        ),
      ],
    ),
  );
}

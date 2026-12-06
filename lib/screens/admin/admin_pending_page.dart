import 'package:flutter/material.dart';

import 'admin_widgets.dart';
import 'admin_staff_request_review_page.dart';

/// Only real server-created staff requests may ever appear in this screen.
class AdminPendingPage extends StatefulWidget {
  const AdminPendingPage({super.key});
  @override
  State<AdminPendingPage> createState() => _AdminPendingPageState();
}

class _AdminPendingPageState extends State<AdminPendingPage> {
  String _status = 'PENDING';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      qcPageTitle(
        'Staff account requests',
        'Admin approval for Manager and Collector roles',
      ),
      Wrap(
        spacing: 7,
        children: ['PENDING', 'APPROVED', 'REJECTED']
            .map(
              (value) => ChoiceChip(
                label: Text(value),
                selected: _status == value,
                onSelected: (_) => setState(() => _status = value),
              ),
            )
            .toList(),
      ),
      const SizedBox(height: 12),
      qcEmpty(
        'No verified $_status requests can be loaded yet.',
        icon: Icons.pending_actions_outlined,
      ),
      qcUnavailable(
        'Staff registration API required',
        'A public request must never create a MANAGER or COLLECTOR account directly. '
            'Only OWNER can approve, reject, and activate authorized staff on the server.',
        Icons.shield_outlined,
      ),
      OutlinedButton.icon(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const AdminStaffRequestReviewPage(),
          ),
        ),
        icon: const Icon(Icons.fact_check_outlined),
        label: const Text('View approval workflow layout'),
      ),
      const SizedBox(height: 10),
      qcUnavailable(
        'Approval details',
        'Future approval record: name, email, phone, requested role, submitted date, '
            'verified identity, review reason and audit trail.',
        Icons.fact_check_outlined,
      ),
    ],
  );
}

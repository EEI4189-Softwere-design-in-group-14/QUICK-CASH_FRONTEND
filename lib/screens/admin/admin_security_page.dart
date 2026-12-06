import 'package:flutter/material.dart';

import 'admin_widgets.dart';

class AdminSecurityPage extends StatelessWidget {
  const AdminSecurityPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      qcPageTitle(
        'Security center',
        'OWNER-only access and account protection',
      ),
      qcCard(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Role permissions',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 11),
            qcDataRow('OWNER', 'Staff and security administration'),
            qcDataRow('MANAGER', 'Loan decisions and assignments'),
            qcDataRow('COLLECTOR', 'Assigned collections only'),
            qcDataRow('BORROWER', 'Own loans and receipts only'),
          ],
        ),
      ),
      const SizedBox(height: 12),
      qcUnavailable(
        'Reset staff passwords',
        'Open a Manager or Collector profile, then select Password reset options. '
            'Reset invitations require a protected OWNER API and session invalidation.',
        Icons.lock_reset_outlined,
      ),
      qcUnavailable(
        'Suspended account tokens',
        'The Backend must reject old JWTs from suspended users, not just hide UI.',
        Icons.block_outlined,
      ),
      qcUnavailable(
        'NIC and phone privacy',
        'Use the internal user ID for linking data. Show masked personal details in lists.',
        Icons.privacy_tip_outlined,
      ),
      qcUnavailable(
        'Admin multifactor authentication',
        'Recommended for OWNER access. Backend and delivery configuration required.',
        Icons.phonelink_lock_outlined,
      ),
    ],
  );
}

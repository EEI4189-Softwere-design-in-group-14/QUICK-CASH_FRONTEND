import 'package:flutter/material.dart';

import 'admin_widgets.dart';

/// A protected password-reset UX scaffold. No password is exposed or changed.
class AdminStaffPasswordResetPage extends StatelessWidget {
  final String staffName;
  final String role;
  final String email;

  const AdminStaffPasswordResetPage({
    super.key,
    required this.staffName,
    required this.role,
    required this.email,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: qcBackground,
    appBar: AppBar(title: const Text('Password reset')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        qcPageTitle(
          'Reset staff access',
          'Secure recovery for an authorized staff account',
        ),
        qcCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              qcDataRow('Staff member', staffName),
              qcDataRow('Role', role),
              qcDataRow('Email', email),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: null,
                icon: Icon(Icons.lock_reset_outlined),
                label: Text('Send reset invitation — API required'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        qcUnavailable(
          'Admin cannot view passwords',
          'The server must create a single-use, expiring reset token and invalidate previous sessions. '
              'Never ask an Admin to read or store the staff member’s existing password.',
          Icons.security_outlined,
        ),
      ],
    ),
  );
}

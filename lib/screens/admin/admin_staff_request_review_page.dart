import 'package:flutter/material.dart';

import 'admin_widgets.dart';

/// Layout for a future verified staff request, not a fabricated request.
class AdminStaffRequestReviewPage extends StatelessWidget {
  const AdminStaffRequestReviewPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: qcBackground,
    appBar: AppBar(title: const Text('Review staff request')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        qcPageTitle(
          'Staff approval',
          'Verified requests will appear here after API integration',
        ),
        qcCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Applicant information',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              qcDataRow('Full name', 'Not loaded'),
              qcDataRow('Requested role', 'MANAGER / COLLECTOR'),
              qcDataRow('Email', 'Not loaded'),
              qcDataRow('Phone', 'Not loaded'),
              qcDataRow('NIC', 'Masked until authorized verification'),
              qcDataRow('Submitted', 'Not loaded'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        qcCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Security checks',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                '• Confirm identity and the legitimate staff role.\n'
                '• Check duplicate identity and existing accounts.\n'
                '• Record approver, reason and decision timestamp.\n'
                '• Never activate a role from a client-supplied value.',
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: null,
                      child: const Text('Reject — API required'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: null,
                      child: const Text('Approve — API required'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        qcUnavailable(
          'No request selected',
          'The server has not yet implemented staff registration requests or approval. '
              'The buttons will remain disabled until role validation and audit logging are available.',
          Icons.lock_outline,
        ),
      ],
    ),
  );
}

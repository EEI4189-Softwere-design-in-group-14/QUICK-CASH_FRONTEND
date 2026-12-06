import 'package:flutter/material.dart';

import 'admin_widgets.dart';

/// Investigation workflow scaffold; no fake case records or status writes.
class AdminComplaintReviewPage extends StatelessWidget {
  const AdminComplaintReviewPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: qcBackground,
    appBar: AppBar(title: const Text('Review complaint')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        qcPageTitle(
          'Complaint investigation',
          'OWNER review • Evidence and decisions must be audited',
        ),
        qcCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Case information',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              qcDataRow('Complainant', 'Not loaded'),
              qcDataRow('Staff member', 'Not loaded'),
              qcDataRow('Category', 'Not loaded'),
              qcDataRow('Received date', 'Not loaded'),
              qcDataRow('Evidence', 'Restricted access'),
              qcDataRow('Status', 'Not loaded'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        qcCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Admin action',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Review evidence before a decision. Suspension must preserve '
                'payment records, loan assignments, and the audit trail.',
              ),
              const SizedBox(height: 14),
              const FilledButton(
                onPressed: null,
                child: Text('Start investigation — API required'),
              ),
              const SizedBox(height: 6),
              const OutlinedButton(
                onPressed: null,
                child: Text('Resolve / Dismiss — API required'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        qcUnavailable(
          'No complaint record loaded',
          'The complaints API is still needed. No account or complaint status can be changed here yet.',
          Icons.shield_outlined,
        ),
      ],
    ),
  );
}

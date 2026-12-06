import 'package:flutter/material.dart';

import 'borrower_api.dart';
import 'borrower_support_page.dart';
import 'borrower_widgets.dart';

/// Complaint history layout only, deliberately no fabricated cases.
class BorrowerComplaintCasesPage extends StatelessWidget {
  final BorrowerApi api;
  const BorrowerComplaintCasesPage({super.key, required this.api});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My complaint cases')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BorrowerSection(
          'My complaints',
          subtitle: 'Case status, responses, evidence and resolution',
        ),
        const BorrowerPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.inbox_outlined, color: qcGreen, size: 30),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No case data available yet',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 11),
              Text(
                'When the secure complaints API is connected, your own Open, Investigating, Resolved and Closed cases will appear here, with owner responses and evidence history.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const BorrowerFeaturePending(
          heading: 'Complaint tracking requires backend',
          why: 'No complaint data is fabricated, and your form entries are not treated as submitted cases. A secured borrower-owned complaint-history endpoint is required.',
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          icon: const Icon(Icons.add_comment_outlined),
          label: const Text('Open complaint form'),
          onPressed: () => borrowerOpen(context, BorrowerSupportPage(api: api)),
        ),
      ],
    ),
  );
}

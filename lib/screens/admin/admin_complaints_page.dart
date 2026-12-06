import 'package:flutter/material.dart';

import 'admin_widgets.dart';
import 'admin_complaint_draft_page.dart';
import 'admin_complaint_review_page.dart';

class AdminComplaintsPage extends StatefulWidget {
  const AdminComplaintsPage({super.key});
  @override
  State<AdminComplaintsPage> createState() => _AdminComplaintsPageState();
}

class _AdminComplaintsPageState extends State<AdminComplaintsPage> {
  String _status = 'OPEN';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      qcPageTitle('Staff complaints', 'Investigations and account protection'),
      OutlinedButton.icon(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AdminComplaintDraftPage()),
        ),
        icon: const Icon(Icons.note_add_outlined),
        label: const Text('Open complaint form preview'),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 7,
        children: ['OPEN', 'INVESTIGATING', 'RESOLVED']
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
        'No verified $_status complaints can be loaded yet.',
        icon: Icons.report_outlined,
      ),
      qcUnavailable(
        'Complaint API required',
        'Cases need complainant, implicated staff account, category, date, evidence, '
            'review notes and protected status updates.',
        Icons.message_outlined,
      ),
      OutlinedButton.icon(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AdminComplaintReviewPage()),
        ),
        icon: const Icon(Icons.rate_review_outlined),
        label: const Text('View investigation workflow layout'),
      ),
      const SizedBox(height: 10),
      qcUnavailable(
        'Admin investigation workflow',
        'Open → Investigating → Resolved / Dismissed. An Admin can suspend staff '
            'when justified; Manager handles reassignment and all decisions are audited.',
        Icons.fact_check_outlined,
      ),
    ],
  );
}

import 'package:flutter/material.dart';

import 'borrower_api.dart';
import 'borrower_complaint_cases_page.dart';
import 'borrower_widgets.dart';

/// Complaint and evidence-design UI. Nothing is sent or persisted.
class BorrowerSupportPage extends StatefulWidget {
  final BorrowerApi api;
  const BorrowerSupportPage({super.key, required this.api});
  @override
  State<BorrowerSupportPage> createState() => _BorrowerSupportPageState();
}

class _BorrowerSupportPageState extends State<BorrowerSupportPage> {
  final description = TextEditingController();
  final reference = TextEditingController();
  final evidenceNote = TextEditingController();
  String category = 'Incorrect payment';
  bool consent = false;

  @override
  void dispose() {
    description.dispose();
    reference.dispose();
    evidenceNote.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Complaints & support')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(17),
        children: [
          const BorrowerSection(
            'Report an issue',
            subtitle: 'Your privacy, payment records and staff conduct',
          ),
          const BorrowerPanel(
            child: Row(
              children: [
                Icon(Icons.shield_outlined, color: qcGreen, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Only your own payment and loan information should be shared. The Admin/OWNER reviews complaints and audit evidence.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(
              labelText: 'Complaint type',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Incorrect payment',
                child: Text('Incorrect payment'),
              ),
              DropdownMenuItem(
                value: 'Staff conduct',
                child: Text('Staff conduct'),
              ),
              DropdownMenuItem(
                value: 'Loan information',
                child: Text('Loan information'),
              ),
              DropdownMenuItem(
                value: 'Privacy concern',
                child: Text('Privacy concern'),
              ),
              DropdownMenuItem(value: 'Other', child: Text('Other issue')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => category = v);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: reference,
            decoration: const InputDecoration(
              labelText: 'My loan or payment code (optional)',
              prefixIcon: Icon(Icons.receipt_long_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: description,
            maxLines: 5,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Describe what happened',
              hintText: 'Explain the amount, date, staff interaction or issue',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          BorrowerPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [
                    Icon(Icons.attach_file, color: qcGreen),
                    SizedBox(width: 7),
                    Text(
                      'Evidence (optional)',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Receipt or screenshot attachment will be supported when secure evidence upload is implemented.',
                ),
                const SizedBox(height: 9),
                TextField(
                  controller: evidenceNote,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Evidence description / receipt details',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 9),
                OutlinedButton.icon(
                  onPressed: null,
                  icon: Icon(Icons.upload_file_outlined),
                  label: Text('Attach receipt or image — API required'),
                ),
              ],
            ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: consent,
            onChanged: (v) => setState(() => consent = v ?? false),
            title: const Text(
              'I confirm this concern relates to my account and the information is accurate.',
            ),
          ),
          const BorrowerFeaturePending(
            heading: 'Submission is not connected',
            why: 'Complaint creation, secure attachments and case status APIs are not available. No complaint is submitted, saved locally or shown as resolved.',
          ),
          const SizedBox(height: 9),
          FilledButton.icon(
            onPressed: null,
            icon: Icon(Icons.send_outlined),
            label: Text('Submit complaint — API required'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => borrowerOpen(
              context,
              BorrowerComplaintCasesPage(api: widget.api),
            ),
            icon: const Icon(Icons.list_alt_outlined),
            label: const Text('My complaint cases'),
          ),
        ],
      ),
    ),
  );
}

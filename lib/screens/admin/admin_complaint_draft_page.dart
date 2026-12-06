import 'package:flutter/material.dart';

import 'admin_widgets.dart';

/// Complaint form shell, deliberately cannot submit before a protected API exists.
class AdminComplaintDraftPage extends StatefulWidget {
  const AdminComplaintDraftPage({super.key});
  @override
  State<AdminComplaintDraftPage> createState() =>
      _AdminComplaintDraftPageState();
}

class _AdminComplaintDraftPageState extends State<AdminComplaintDraftPage> {
  final _staff = TextEditingController();
  final _description = TextEditingController();
  String _category = 'Payment handling';

  @override
  void dispose() {
    _staff.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: qcBackground,
    appBar: AppBar(title: const Text('Record complaint')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        qcPageTitle('New complaint', 'Investigation record — frontend preview'),
        qcCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _staff,
                decoration: const InputDecoration(
                  labelText: 'Staff name or contact (to resolve)',
                  prefixIcon: Icon(Icons.person_search_outlined),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Complaint category',
                ),
                items:
                    const [
                          'Payment handling',
                          'Misconduct',
                          'Loan administration',
                          'Privacy concern',
                          'Other',
                        ]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _description,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Complaint summary',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: null,
                icon: Icon(Icons.save_outlined),
                label: Text('Submit complaint — API required'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        qcUnavailable(
          'This form does not store any data',
          'A complaint API must verify the complainant, staff record, evidence and authorized reviewer. '
              'Investigation decisions and account suspension must be audited.',
          Icons.privacy_tip_outlined,
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';

import 'borrower_api.dart';
import 'borrower_widgets.dart';

/// Planned API only. No request is sent and no loan state is mutated.
class BorrowerPendingCancelPage extends StatefulWidget {
  final BorrowerApi api;
  final Map<String, dynamic> loan;
  const BorrowerPendingCancelPage({
    super.key,
    required this.api,
    required this.loan,
  });
  @override
  State<BorrowerPendingCancelPage> createState() =>
      _BorrowerPendingCancelPageState();
}

class _BorrowerPendingCancelPageState extends State<BorrowerPendingCancelPage> {
  final reason = TextEditingController();
  bool confirmCancellation = false;
  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cancel pending request')),
    body: ListView(
      padding: const EdgeInsets.all(17),
      children: [
        const BorrowerSection(
          'Pending request cancellation',
          subtitle: 'Review a pending application before a Manager decides',
        ),
        BorrowerPanel(
          child: Column(
            children: [
              BorrowerDataRow(
                'Loan code',
                borrowerLabel(widget.loan['loanCode']),
              ),
              BorrowerDataRow('Status', borrowerLabel(widget.loan['status'])),
              BorrowerDataRow(
                'Requested amount',
                borrowerMoney(widget.loan['requestedAmount']),
              ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        TextField(
          controller: reason,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Reason for cancellation',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        CheckboxListTile(
          value: confirmCancellation,
          contentPadding: EdgeInsets.zero,
          onChanged: (v) => setState(() => confirmCancellation = v ?? false),
          title: const Text(
            'I understand this would cancel only a pending request once supported.',
          ),
        ),
        const SizedBox(height: 10),
        const BorrowerFeaturePending(
          heading: 'Cancellation is not active',
          why: 'The backend has no borrower-owned secure pending-loan cancellation endpoint yet. Filling this form does not cancel an application.',
        ),
        const SizedBox(height: 10),
        const FilledButton(
          onPressed: null,
          child: Text('Submit cancellation (API required)'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Return to my loans'),
        ),
      ],
    ),
  );
}

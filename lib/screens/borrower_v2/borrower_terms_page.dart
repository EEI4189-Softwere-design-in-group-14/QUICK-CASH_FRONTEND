import 'package:flutter/material.dart';

import 'borrower_api.dart';
import 'borrower_widgets.dart';

/// The current backend does not expose a borrower acceptance/decline API.
/// We show real approved amounts and issued installment data only.
class BorrowerTermsPage extends StatefulWidget {
  final BorrowerApi api;
  final Map<String, dynamic> loan;
  const BorrowerTermsPage({super.key, required this.api, required this.loan});
  @override
  State<BorrowerTermsPage> createState() => _BorrowerTermsPageState();
}

class _BorrowerTermsPageState extends State<BorrowerTermsPage> {
  bool reviewed = false;
  final declineReason = TextEditingController();
  @override
  void dispose() {
    declineReason.dispose();
    super.dispose();
  }

  late final int? loanId = borrowerLoanId(widget.loan);
  late final Future<List<Map<String, dynamic>>>? installments = loanId == null
      ? null
      : widget.api.installments(loanId!);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Approved terms & consent')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BorrowerSection(
          'Final terms review',
          subtitle: 'Only Manager-approved financial terms are valid',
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
              BorrowerDataRow(
                'Approved amount',
                borrowerMoney(widget.loan['approvedAmount']),
              ),
              BorrowerDataRow(
                'Interest rate, if supplied',
                borrowerLabel(widget.loan['interestRate']),
              ),
              BorrowerDataRow(
                'Repayment months',
                borrowerLabel(widget.loan['repaymentMonths']),
              ),
              const Divider(),
              const Text(
                'The current loan list response does not provide the final repayment plan type or total repayment amount. Do not infer or accept missing terms.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (installments != null)
          BorrowerAsync<List<Map<String, dynamic>>>(
            future: installments!,
            builder: (rows) {
              final total = rows.fold<double>(
                0,
                (a, x) =>
                    a +
                    (num.tryParse('${x['totalDue'] ?? 0}')?.toDouble() ?? 0),
              );
              return BorrowerPanel(
                child: Column(
                  children: [
                    BorrowerDataRow(
                      'Issued installment count',
                      '${rows.length}',
                    ),
                    BorrowerDataRow(
                      'Installment sum, if issued',
                      rows.isEmpty ? 'Not issued yet' : borrowerMoney(total),
                    ),
                    if (rows.isNotEmpty)
                      BorrowerDataRow(
                        'First installment',
                        '${borrowerDate(rows.first['dueDate'])} · ${borrowerMoney(rows.first['totalDue'])}',
                      ),
                  ],
                ),
              );
            },
          ),
        CheckboxListTile(
          value: reviewed,
          onChanged: (v) => setState(() => reviewed = v ?? false),
          title: const Text(
            'I have read the available terms (local review only).',
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: declineReason,
          maxLines: 3,
          maxLength: 500,
          decoration: const InputDecoration(
            labelText: 'Reason to decline or request a review (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        const BorrowerFeaturePending(
          heading: 'Acceptance/decline API required',
          why: 'Your review checkbox is not saved to the server. A secure final-terms endpoint with complete plan, rate, total and schedule disclosure must be implemented before acceptance or decline can be recorded.',
        ),
        const SizedBox(height: 9),
        const FilledButton(
          onPressed: null,
          child: Text('Accept final loan terms — API required'),
        ),
        const SizedBox(height: 8),
        const OutlinedButton(
          onPressed: null,
          child: Text('Decline and request review — API required'),
        ),
      ],
    ),
  );
}

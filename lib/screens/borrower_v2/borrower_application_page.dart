import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import 'borrower_api.dart';
import 'borrower_widgets.dart';

/// Three-stage application: request -> guarantor -> explicit review.
/// The currently published backend request accepts repaymentMonths, not daily
/// preference or borrower consent. Daily preference cannot be persisted yet.
class BorrowerApplicationPage extends StatefulWidget {
  final BorrowerApi api;
  const BorrowerApplicationPage({super.key, required this.api});
  @override
  State<BorrowerApplicationPage> createState() =>
      _BorrowerApplicationPageState();
}

class _BorrowerApplicationPageState extends State<BorrowerApplicationPage> {
  final form = GlobalKey<FormState>();
  final amount = TextEditingController();
  final purpose = TextEditingController();
  final months = TextEditingController(text: '6');
  final days = TextEditingController(text: '100');
  final guarantorName = TextEditingController();
  final guarantorNic = TextEditingController();
  final guarantorPhone = TextEditingController();
  final guarantorAddress = TextEditingController();
  final guarantorOccupation = TextEditingController();
  int step = 0;
  String preferredPlan = 'MONTHLY_PRINCIPAL_ONLY';
  bool guarantorConsent = false;
  bool applicationConsent = false;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    for (final c in [
      amount,
      purpose,
      months,
      days,
      guarantorName,
      guarantorNic,
      guarantorPhone,
      guarantorAddress,
      guarantorOccupation,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget field(
    String label,
    TextEditingController controller, {
    bool required = true,
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        enabled: !busy,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
        validator:
            validator ??
            (required
                ? (value) =>
                      (value ?? '').trim().isEmpty ? '$label is required' : null
                : null),
      ),
    );
  }

  void nextFromFirst() {
    if (!form.currentState!.validate()) return;
    setState(() => step = 1);
  }

  void nextFromGuarantor() {
    if (!form.currentState!.validate()) return;
    if (!guarantorConsent) {
      borrowerMessage(
        context,
        'Confirm the guarantor has agreed to share these details.',
      );
      return;
    }
    setState(() => step = 2);
  }

  Future<void> submit() async {
    if (busy ||
        !applicationConsent ||
        preferredPlan != 'MONTHLY_PRINCIPAL_ONLY') {
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      // A second server-side check prevents UI-only assumptions after navigating.
      final existing = await widget.api.loans();
      if (borrowerHasOpenLoan(existing)) {
        throw const ApiException(
          'You already have a PENDING, APPROVED or ACTIVE loan/application.',
        );
      }
      await widget.api.submitLoan({
        'requestedAmount': double.parse(amount.text.trim()),
        'purpose': purpose.text.trim(),
        'repaymentMonths': int.parse(months.text.trim()),
        'guarantorFullName': guarantorName.text.trim(),
        'guarantorNic': guarantorNic.text.trim().toUpperCase(),
        'guarantorPhone': guarantorPhone.text.trim(),
        'guarantorAddress': guarantorAddress.text.trim(),
        'guarantorOccupation': guarantorOccupation.text.trim(),
      });
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Request submitted'),
          content: const Text(
            'Your loan request has been sent for Manager review. It is not an approval, a disbursement or an accepted repayment plan.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('New loan request')),
    body: SafeArea(
      child: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(17),
          children: [
            BorrowerSection(
              step == 0
                  ? 'Loan details'
                  : step == 1
                  ? 'Guarantor details'
                  : 'Review application',
              subtitle: 'Step ${step + 1} of 3 · Manager approval required',
            ),
            if (step == 0) ...[
              field(
                'Requested amount (LKR)',
                amount,
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  final v = double.tryParse((value ?? '').trim());
                  return v != null &&
                          v.isFinite &&
                          v >= 1 &&
                          v <= 9999999999.99 &&
                          RegExp(r'^\d+(\.\d{1,2})?$')
                              .hasMatch((value ?? '').trim())
                      ? null
                      : 'Enter a valid amount (up to 2 decimals)';
                },
              ),
              const Text(
                'Preferred repayment plan',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'MONTHLY_PRINCIPAL_ONLY',
                    label: Text('Monthly'),
                  ),
                  ButtonSegment(
                    value: 'DAILY_FIXED_TOTAL',
                    label: Text('Daily fixed'),
                  ),
                ],
                selected: {preferredPlan},
                onSelectionChanged: busy
                    ? null
                    : (values) => setState(() => preferredPlan = values.first),
              ),
              const SizedBox(height: 14),
              if (preferredPlan == 'MONTHLY_PRINCIPAL_ONLY')
                field(
                  'Preferred duration (months)',
                  months,
                  keyboard: TextInputType.number,
                  validator: (v) => (int.tryParse((v ?? '').trim()) ?? 0) >= 1
                      ? null
                      : 'Enter months greater than zero',
                )
              else ...[
                field(
                  'Preferred duration (days)',
                  days,
                  keyboard: TextInputType.number,
                  validator: (v) => (int.tryParse((v ?? '').trim()) ?? 0) >= 1
                      ? null
                      : 'Enter a positive number of days',
                ),
                const BorrowerFeaturePending(
                  heading: 'Daily preference is UI-only for now',
                  why: 'The current Borrower Loan Application API has no field to store the daily/monthly preference. Daily requests cannot be submitted safely until backend support is added. No illustrative interest rate is treated as an offer.',
                ),
              ],
              field('Purpose of loan', purpose),
              BorrowerPanel(
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Loan request — terms preview',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 9),
                    BorrowerDataRow(
                      'Repayment style',
                      preferredPlan == 'DAILY_FIXED_TOTAL'
                          ? 'Daily fixed (preference only)'
                          : 'Monthly (preference only)',
                    ),
                    BorrowerDataRow(
                      'Proposed period',
                      preferredPlan == 'DAILY_FIXED_TOTAL'
                          ? '${days.text.trim()} days'
                          : '${months.text.trim()} months',
                    ),
                    const BorrowerDataRow(
                      'Interest / total repayment',
                      'Awaiting Manager approval',
                    ),
                    const BorrowerDataRow(
                      'Expected installment',
                      'Not determined yet',
                    ),
                  ],
                ),
              ),
              const BorrowerPanel(
                child: Text(
                  'Any rate, total repayment, installments and duration shown later must come from the Manager-approved loan terms. Submission does not approve or disburse funds.',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: nextFromFirst,
                child: const Text('Continue to guarantor'),
              ),
            ] else if (step == 1) ...[
              field('Guarantor full name', guarantorName),
              field(
                'Guarantor NIC',
                guarantorNic,
                validator: (v) =>
                    RegExp(r'^(\d{12}|\d{9}[VvXx])$').hasMatch((v ?? '').trim())
                    ? null
                    : 'Use a valid Sri Lankan NIC',
              ),
              field(
                'Guarantor mobile',
                guarantorPhone,
                keyboard: TextInputType.phone,
                validator: (v) =>
                    RegExp(r'^(?:\+94|0)\d{9}$').hasMatch((v ?? '').trim())
                    ? null
                    : 'Use +94 or 0 followed by 9 digits',
              ),
              field('Guarantor home address', guarantorAddress),
              field(
                'Guarantor occupation (optional)',
                guarantorOccupation,
                required: false,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: guarantorConsent,
                onChanged: (v) => setState(() => guarantorConsent = v ?? false),
                title: const Text('Guarantor agreed to share these details.'),
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () => setState(() => step = 0),
                    child: const Text('Back'),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: nextFromGuarantor,
                      child: const Text('Review application'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              BorrowerPanel(
                child: Column(
                  children: [
                    BorrowerDataRow(
                      'Requested amount',
                      borrowerMoney(amount.text.trim()),
                    ),
                    BorrowerDataRow(
                      'Preferred plan',
                      preferredPlan == 'DAILY_FIXED_TOTAL'
                          ? 'Daily fixed (UI only)'
                          : 'Monthly (final plan chosen by Manager)',
                    ),
                    BorrowerDataRow(
                      'Preferred duration',
                      preferredPlan == 'DAILY_FIXED_TOTAL'
                          ? '${days.text.trim()} days'
                          : '${months.text.trim()} months',
                    ),
                    BorrowerDataRow('Purpose', purpose.text.trim()),
                    const Divider(),
                    BorrowerDataRow('Guarantor', guarantorName.text.trim()),
                    BorrowerDataRow(
                      'Guarantor phone',
                      guarantorPhone.text.trim(),
                    ),
                    BorrowerDataRow(
                      'Guarantor consent',
                      guarantorConsent ? 'Confirmed' : 'Not confirmed',
                    ),
                    const Divider(),
                    const Text(
                      'Final interest, repayment amount and installment schedule are not approved yet. These require separate borrower acceptance in a future secured backend workflow.',
                    ),
                    if (preferredPlan == 'DAILY_FIXED_TOTAL')
                      const Padding(
                        padding: EdgeInsets.only(top: 9),
                        child: Text(
                          'Daily plan preference cannot be saved by the current Borrower API. Submission is disabled until an API field is available.',
                          style: TextStyle(color: Color(0xFF946000)),
                        ),
                      ),
                  ],
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: applicationConsent,
                onChanged: busy
                    ? null
                    : (v) => setState(() => applicationConsent = v ?? false),
                title: const Text(
                  'I reviewed this application and agree to submit it for Manager review.',
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              Row(
                children: [
                  TextButton(
                    onPressed: busy ? null : () => setState(() => step = 1),
                    child: const Text('Back'),
                  ),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed:
                          busy ||
                              !applicationConsent ||
                              preferredPlan == 'DAILY_FIXED_TOTAL'
                          ? null
                          : submit,
                      icon: const Icon(Icons.send_outlined),
                      label: Text(
                        busy ? 'Submitting...' : 'Submit for Manager review',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

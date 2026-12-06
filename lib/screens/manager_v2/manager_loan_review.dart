import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';

class ManagerLoanReview extends StatefulWidget {
  final ManagerApi api;
  final Map<String, dynamic> loan;
  final String borrowerName;
  const ManagerLoanReview({
    super.key,
    required this.api,
    required this.loan,
    required this.borrowerName,
  });
  @override
  State<ManagerLoanReview> createState() => _ManagerLoanReviewState();
}

class _ManagerLoanReviewState extends State<ManagerLoanReview> {
  final form = GlobalKey<FormState>();
  final amount = TextEditingController();
  final rate = TextEditingController();
  final total = TextEditingController();
  final days = TextEditingController();
  final reason = TextEditingController();
  String? plan;
  bool acknowledged = false;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    amount.text = '${widget.loan['requestedAmount'] ?? ''}';
  }

  @override
  void dispose() {
    amount.dispose();
    rate.dispose();
    total.dispose();
    days.dispose();
    reason.dispose();
    super.dispose();
  }

  Future<void> approve() async {
    if (busy || !form.currentState!.validate() || !acknowledged) return;
    final approved = double.parse(amount.text.trim());
    final interest = double.parse(rate.text.trim());
    final body = <String, dynamic>{
      'approvedAmount': approved,
      'interestRate': interest,
      'repaymentPlanType': plan!,
    };
    if (plan == 'DAILY_FIXED_TOTAL') {
      body['totalRepaymentAmount'] = double.parse(total.text.trim());
      body['repaymentDays'] = int.parse(days.text.trim());
    }
    if (!await mConfirm(
      context,
      'Approve loan?',
      'Borrower: ${widget.borrowerName}\n'
          'Amount: ${mMoney(approved)}\n'
          'Plan: ${plan == 'DAILY_FIXED_TOTAL' ? 'Daily fixed total' : 'Monthly principal only'}\n'
          '${plan == 'DAILY_FIXED_TOTAL' ? 'Total: ${mMoney(body['totalRepaymentAmount'])}; Days: ${body['repaymentDays']}\n' : ''}'
          'You must disclose final terms and obtain borrower acceptance. '
          'This approval alone is NOT evidence of borrower consent.',
    )) {
      return;
    }
    if (!mounted) return;
    setState(() {
      busy = true;
    });
    try {
      await widget.api.put(
        '/manager/loans/${widget.loan['loanId']}/approve',
        body,
      );
      if (!mounted) return;
      mToast(
        context,
        'Loan approved. Final terms still require borrower acceptance.',
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) mToast(context, 'Approval failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  Future<void> reject() async {
    if (busy) return;
    final explanation = reason.text.trim();
    if (explanation.isEmpty) {
      mToast(context, 'Enter a rejection reason first.');
      return;
    }
    if (!await mConfirm(
      context,
      'Reject loan?',
      'Reject application for ${widget.borrowerName}?',
    )) {
      return;
    }
    if (!mounted) return;
    setState(() {
      busy = true;
    });
    try {
      await widget.api.put('/manager/loans/${widget.loan['loanId']}/reject', {
        'reason': explanation,
      });
      if (!mounted) return;
      mToast(context, 'Loan rejected.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) mToast(context, 'Rejection failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: managerCanvas,
    appBar: AppBar(title: const Text('Review loan application')),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          mTitle(widget.borrowerName, subtitle: mText(widget.loan, 'loanCode')),
          mCard(
            child: Column(
              children: [
                mPair(
                  'Requested amount',
                  mMoney(widget.loan['requestedAmount']),
                ),
                mPair('Purpose', mText(widget.loan, 'purpose')),
                mPair(
                  'Guarantor',
                  mText(
                    widget.loan,
                    'guarantorFullName',
                    'Details not supplied',
                  ),
                ),
                mPair('Requested months', widget.loan['repaymentMonths']),
              ],
            ),
          ),
          const SizedBox(height: 12),
          mTitle(
            'Final terms',
            subtitle:
                'Select the plan explicitly; verify borrower preference first',
          ),
          const Text(
            'The pending-loan response may not include the borrower preferred plan. Do not assume monthly or daily.',
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: plan,
            decoration: const InputDecoration(
              labelText: 'Repayment plan',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'MONTHLY_PRINCIPAL_ONLY',
                child: Text('Monthly principal only'),
              ),
              DropdownMenuItem(
                value: 'DAILY_FIXED_TOTAL',
                child: Text('Daily fixed total'),
              ),
            ],
            validator: (value) =>
                value == null ? 'Select a repayment plan' : null,
            onChanged: busy
                ? null
                : (value) {
                    if (value != null) {
                      setState(() {
                        plan = value;
                      });
                    }
                  },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Approved amount (LKR)',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              final n = double.tryParse(v?.trim() ?? '');
              return n != null && n >= 1 && n.isFinite
                  ? null
                  : 'Enter valid amount';
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: rate,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Interest rate (%)',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              final n = double.tryParse(v?.trim() ?? '');
              return n != null && n >= 0 && n <= 999 && n.isFinite
                  ? null
                  : 'Enter valid rate';
            },
          ),
          if (plan == 'DAILY_FIXED_TOTAL') ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: total,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Total repayment (LKR)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final n = double.tryParse(v?.trim() ?? '');
                final a = double.tryParse(amount.text.trim());
                return n != null && n > 0 && n.isFinite && a != null && n >= a
                    ? null
                    : 'Total must be at least the approved amount';
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: days,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Repayment days',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final n = int.tryParse(v?.trim() ?? '');
                return n != null && n > 0
                    ? null
                    : 'Enter days greater than zero';
              },
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: days,
              builder: (context, _, child) =>
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: total,
                    builder: (context, _, child) {
                      final n = double.tryParse(total.text);
                      final d = int.tryParse(days.text);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Estimated daily installment: '
                          '${n != null && d != null && d > 0 ? mMoney(n / d) : '—'}',
                        ),
                      );
                    },
                  ),
            ),
          ],
          const SizedBox(height: 12),
          mCard(
            child: const Text(
              'Borrower must accept disclosed final terms. '
              'The current approval API does not record borrower acceptance. '
              'Do not claim consent from the approval action alone.',
            ),
          ),
          OutlinedButton.icon(
            onPressed: null,
            icon: Icon(Icons.send_outlined),
            label: Text(
              'Send final terms for borrower acceptance (API pending)',
            ),
          ),
          CheckboxListTile(
            value: acknowledged,
            onChanged: busy
                ? null
                : (v) => setState(() {
                    acknowledged = v ?? false;
                  }),
            title: const Text(
              'I reviewed the final terms and understand borrower acceptance is separate',
            ),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          FilledButton.icon(
            onPressed: busy || !acknowledged ? null : approve,
            icon: const Icon(Icons.check),
            label: const Text('Approve loan'),
          ),
          const SizedBox(height: 15),
          mTitle('Reject application'),
          TextField(
            controller: reason,
            maxLines: 2,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Rejection reason',
              border: OutlineInputBorder(),
            ),
          ),
          OutlinedButton.icon(
            onPressed: busy ? null : reject,
            icon: const Icon(Icons.close),
            label: const Text('Reject loan'),
          ),
        ],
      ),
    ),
  );
}
